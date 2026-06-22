const express = require("express");
const mysql = require("mysql2/promise");
const cors = require("cors");
const jwt = require("jsonwebtoken");
const crypto = require("crypto");
const path = require("path");
const fs = require("fs");

const app = express();
const PORT = process.env.PORT || 3000;
const SECRET = process.env.SECRET || "subscription_secret_2026";

// 全局未捕获异常处理 - 防止进程崩溃
process.on("uncaughtException", (err) => {
  console.error("[致命错误] 未捕获异常:", err.message);
});
process.on("unhandledRejection", (reason) => {
  console.error("[致命错误] 未处理的Promise拒绝:", reason);
});

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, "public")));

// 用户端页面
app.get("/user", (req, res) => {
  res.sendFile(path.join(__dirname, "public", "user.html"));
});

// MySQL 连接池 - 支持环境变量配置
const pool = mysql.createPool({
  host: process.env.DB_HOST || process.env.MYSQL_HOST || "localhost",
  user: process.env.DB_USER || process.env.MYSQL_USER || "root",
  password: process.env.DB_PASSWORD || process.env.MYSQL_PASSWORD || "159753",
  database: process.env.DB_NAME || process.env.MYSQL_DATABASE || "subscription_db",
  charset: "utf8mb4",
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  ssl: process.env.DB_SSL === "true" ? { rejectUnauthorized: false } : false
});

// 连接建立时设置字符集 - 解决MySQL默认GBK导致的中文乱码问题
pool.on('connection', function(conn) {
  conn.query("SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci");
  conn.query("SET CHARACTER_SET_CLIENT = utf8mb4");
  conn.query("SET CHARACTER_SET_RESULTS = utf8mb4");
  conn.query("SET CHARACTER_SET_CONNECTION = utf8mb4");
});

// SHA-256 加密
function sha256(text) {
  return crypto.createHash("sha256").update(text).digest("hex");
}

// JWT 认证中间件
function auth(req, res, next) {
  const token = req.headers.authorization?.split(" ")[1];
  if (!token) return res.status(401).json({ error: "未登录" });
  try {
    req.user = jwt.verify(token, SECRET);
    next();
  } catch (e) {
    return res.status(401).json({ error: "Token无效" });
  }
}

// 管理员权限中间件
function adminOnly(req, res, next) {
  if (req.user.role !== "admin" && req.user.role !== "super_admin") return res.status(403).json({ error: "需要管理员权限" });
  next();
}

// ==================== 登录 ====================
app.post("/api/login", async (req, res) => {
  const { username, password } = req.body;
  try {
    const [rows] = await pool.query("SELECT * FROM operator WHERE op_name = ? AND status = 1", [username]);
    if (rows.length === 0) return res.status(401).json({ error: "用户名或密码错误" });
    const op = rows[0];
    if (op.password !== sha256(password)) {
      await pool.query("UPDATE operator SET login_attempts = login_attempts + 1 WHERE op_id = ?", [op.op_id]);
      return res.status(401).json({ error: "用户名或密码错误" });
    }
    await pool.query("UPDATE operator SET login_attempts = 0, last_login = NOW() WHERE op_id = ?", [op.op_id]);
    await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
      [op.op_id, "登录", "系统", "用户登录"]);
    const token = jwt.sign({ id: op.op_id, name: op.op_name, role: op.role }, SECRET, { expiresIn: "8h" });
    res.json({ token, user: { id: op.op_id, name: op.op_name, role: op.role } });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// ==================== 部门 ====================
app.get("/api/departments", auth, async (req, res) => {
  const [rows] = await pool.query("SELECT * FROM department ORDER BY dept_id");
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.post("/api/departments", auth, async (req, res) => {
  const { dept_name, dept_phone } = req.body;
  const [r] = await pool.query("INSERT INTO department (dept_name, dept_phone) VALUES (?,?)", [dept_name, dept_phone]);
  res.json({ id: r.insertId });
});

app.put("/api/departments/:id", auth, async (req, res) => {
  await pool.query("UPDATE department SET dept_name=?, dept_phone=? WHERE dept_id=?", [req.body.dept_name, req.body.dept_phone, req.params.id]);
  res.json({ success: true });
});

app.delete("/api/departments/:id", auth, async (req, res) => {
  try {
    await pool.query("DELETE FROM department WHERE dept_id=?", [req.params.id]);
    res.json({ success: true });
  } catch(e) {
    res.status(400).json({ error: "删除失败：该部门下有订阅人员关联，请先移除关联" });
  }
});

// ==================== 订阅人员 ====================
app.get("/api/subscribers", auth, async (req, res) => {
  const { name } = req.query;
  let sql = "SELECT s.*, d.dept_name FROM subscriber s LEFT JOIN department d ON s.dept_id = d.dept_id";
  if (name) sql += " WHERE s.sub_name LIKE ?";
  sql += " ORDER BY s.sub_id";
  const [rows] = name ? await pool.query(sql, [`%${name}%`]) : await pool.query(sql);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.post("/api/subscribers", auth, async (req, res) => {
  const { sub_name, gender, phone, email, dept_id } = req.body;
  const [r] = await pool.query("INSERT INTO subscriber (sub_name, gender, phone, email, dept_id) VALUES (?,?,?,?,?)",
    [sub_name, gender || "男", phone || "", email || "", dept_id || null]);
  await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
    [req.user.id, "新增人员", "人员管理", `新增人员: ${sub_name}`]);
  res.json({ id: r.insertId });
});

app.put("/api/subscribers/:id", auth, async (req, res) => {
  const { sub_name, gender, phone, email, dept_id, status } = req.body;
  await pool.query("UPDATE subscriber SET sub_name=?, gender=?, phone=?, email=?, dept_id=?, status=? WHERE sub_id=?",
    [sub_name, gender, phone, email, dept_id || null, status || 1, req.params.id]);
  res.json({ success: true });
});

app.delete("/api/subscribers/:id", auth, async (req, res) => {
  try {
    const subId = req.params.id;
    // 级联删除：先删关联数据，再删人员
    await pool.query("DELETE FROM notification WHERE user_id IN (SELECT user_id FROM user_account WHERE sub_id=?)", [subId]);
    await pool.query("DELETE FROM user_account WHERE sub_id=?", [subId]);
    await pool.query("DELETE FROM after_sale WHERE sub_id IN (SELECT sub_id FROM subscription WHERE subscriber_id=?)", [subId]);
    await pool.query("DELETE FROM delivery_task WHERE sub_id IN (SELECT sub_id FROM subscription WHERE subscriber_id=?)", [subId]);
    await pool.query("DELETE FROM payment_record WHERE sub_id IN (SELECT sub_id FROM subscription WHERE subscriber_id=?)", [subId]);
    await pool.query("DELETE FROM subscription WHERE subscriber_id=?", [subId]);
    const [r] = await pool.query("DELETE FROM subscriber WHERE sub_id=?", [subId]);
    if (r.affectedRows === 0) return res.status(404).json({ error: "人员不存在" });
    await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
      [req.user.id, "删除人员", "人员管理", "级联删除人员 #"+subId+" 及所有关联数据"]);
    res.json({ success: true, deleted: true });
  } catch(e) {
    res.status(400).json({ error: "删除失败："+e.message });
  }
});

// ==================== 报刊 ====================
app.get("/api/newspapers", auth, async (req, res) => {
  const { name } = req.query;
  let sql = "SELECT * FROM newspaper";
  if (name) sql += " WHERE paper_name LIKE ?";
  sql += " ORDER BY paper_id";
  const [rows] = name ? await pool.query(sql, [`%${name}%`]) : await pool.query(sql);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.post("/api/newspapers", auth, async (req, res) => {
  const { paper_name, category, publisher, price, period, description, cover_url } = req.body;
  const [r] = await pool.query(
    "INSERT INTO newspaper (paper_name, category, publisher, price, period, description, cover_url) VALUES (?,?,?,?,?,?,?)",
    [paper_name, category, publisher, price, period, description || "", cover_url || ""]);
  await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
    [req.user.id, "新增报刊", "报刊管理", `新增报刊: ${paper_name}`]);
  res.json({ id: r.insertId });
});

app.put("/api/newspapers/:id", auth, async (req, res) => {
  const { paper_name, category, publisher, price, period, description, status, cover_url } = req.body;
  await pool.query(
    "UPDATE newspaper SET paper_name=?, category=?, publisher=?, price=?, period=?, description=?, status=?, cover_url=? WHERE paper_id=?",
    [paper_name, category, publisher, price, period, description, status || 1, cover_url || "", req.params.id]);
  res.json({ success: true });
});

app.delete("/api/newspapers/:id", auth, async (req, res) => {
  try {
    const paperId = req.params.id;
    await pool.query("DELETE FROM after_sale WHERE sub_id IN (SELECT sub_id FROM subscription WHERE paper_id=?)", [paperId]);
    await pool.query("DELETE FROM delivery_task WHERE sub_id IN (SELECT sub_id FROM subscription WHERE paper_id=?)", [paperId]);
    await pool.query("DELETE FROM payment_record WHERE sub_id IN (SELECT sub_id FROM subscription WHERE paper_id=?)", [paperId]);
    await pool.query("DELETE FROM subscription WHERE paper_id=?", [paperId]);
    await pool.query("DELETE FROM cart WHERE paper_id=?", [paperId]);
    const [r] = await pool.query("DELETE FROM newspaper WHERE paper_id=?", [paperId]);
    if (r.affectedRows === 0) return res.status(404).json({ error: "报刊不存在" });
    await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
      [req.user.id, "删除报刊", "报刊管理", "级联删除报刊 #"+paperId+" 及所有关联数据"]);
    res.json({ success: true, deleted: true });
  } catch(e) {
    res.status(400).json({ error: "删除失败："+e.message });
  }
});



// 提供上传文件访问

app.use("/uploads", express.static(path.join(__dirname, "uploads")));


// ==================== 订阅 ====================
app.get("/api/subscriptions", auth, async (req, res) => {
  const { subscriber_id, paper_id, dept_id } = req.query;
  let sql = `SELECT sub.*, s.sub_name, n.paper_name, n.category, n.price as current_price, 
             o.op_name FROM subscription sub
             LEFT JOIN subscriber s ON sub.subscriber_id = s.sub_id
             LEFT JOIN newspaper n ON sub.paper_id = n.paper_id
             LEFT JOIN operator o ON sub.operator_id = o.op_id WHERE 1=1`;
  const params = [];
  if (subscriber_id) { sql += " AND sub.subscriber_id = ?"; params.push(subscriber_id); }
  if (paper_id) { sql += " AND sub.paper_id = ?"; params.push(paper_id); }
  if (dept_id) { sql += " AND s.dept_id = ?"; params.push(dept_id); }
  sql += " ORDER BY sub.sub_time DESC";
  const [rows] = await pool.query(sql, params);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.post("/api/subscriptions", auth, async (req, res) => {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const { subscriber_id, paper_id, quantity, start_date, end_date, months, unit_price, total_amount, notes } = req.body;
    const [r] = await conn.query(
      `INSERT INTO subscription (subscriber_id, paper_id, quantity, start_date, end_date, months, 
       unit_price, total_amount, operator_id, status, notes) VALUES (?,?,?,?,?,?,?,?,?,'active',?)`,
      [subscriber_id, paper_id, quantity, start_date, end_date, months, unit_price, total_amount, req.user.id, notes || ""]);
    await conn.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
      [req.user.id, "订阅", "订阅管理", `新增订阅 #${r.insertId}`]);
    await conn.commit();
    res.json({ id: r.insertId });
  } catch (e) {
    await conn.rollback();
    res.status(500).json({ error: e.message });
  } finally { conn.release(); }
});

app.put("/api/subscriptions/:id/cancel", auth, async (req, res) => {
  await pool.query("UPDATE subscription SET status='cancelled' WHERE sub_id=? AND status='active'", [req.params.id]);
  await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
    [req.user.id, "取消订阅", "订阅管理", `取消订阅 #${req.params.id}`]);
  res.json({ success: true });
});

// 生成配送任务
async function generateDeliveryTasks(subId) {
  const [sub] = await pool.query(
    "SELECT sub.*, n.period, n.category FROM subscription sub JOIN newspaper n ON sub.paper_id=n.paper_id WHERE sub.sub_id=?",
    [subId]);
  if (sub.length === 0) return;
  const s = sub[0];
  // 计算需要配送的期数
  const start = new Date(s.start_date);
  const end = new Date(s.end_date);
  let intervalDays = 30; // 默认月刊
  if (s.category === "日报") intervalDays = 1;
  else if (s.category === "周刊") intervalDays = 7;
  else if (s.category === "双月刊") intervalDays = 60;
  else if (s.category === "季刊") intervalDays = 90;
  
  let tasks = [];
  let current = new Date(start);
  let periodNo = 1;
  while (current <= end) {
    tasks.push([subId, null, periodNo, current.toISOString().slice(0,10), 'pending']);
    current.setDate(current.getDate() + intervalDays);
    periodNo++;
    if (periodNo > 365) break; // 防止死循环
  }
  if (tasks.length > 0) {
    const placeholders = tasks.map(() => "(?,?,?,?,?)").join(",");
    const params = tasks.flat();
    await pool.query(
      "INSERT INTO delivery_task (sub_id, dp_id, period_no, deliver_date, status) VALUES " + placeholders,
      params);
  }
}

app.put("/api/subscriptions/:id/pay", auth, async (req, res) => {
  await pool.query("UPDATE subscription SET status='active', pay_time=NOW() WHERE sub_id=? AND status='pending_pay'", [req.params.id]);
  await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
    [req.user.id, "标记支付", "订阅管理", `标记订单 #${req.params.id} 为已支付`]);
  // 生成配送任务
  try { await generateDeliveryTasks(req.params.id); } catch(e) { console.error("生成配送任务失败:", e.message); }
  res.json({ success: true });
});

// ==================== 搜索订阅 ====================
app.get("/api/subscriptions/search", auth, async (req, res) => {
  const { keyword } = req.query;
  if (!keyword) return res.json([]);
  const [rows] = await pool.query(
    `SELECT sub.*, s.sub_name, n.paper_name, o.op_name FROM subscription sub
     LEFT JOIN subscriber s ON sub.subscriber_id = s.sub_id
     LEFT JOIN newspaper n ON sub.paper_id = n.paper_id
     LEFT JOIN operator o ON sub.operator_id = o.op_id
     WHERE s.sub_name LIKE ? OR n.paper_name LIKE ? OR sub.order_no LIKE ?
     ORDER BY sub.sub_time DESC LIMIT 50`,
    [`%${keyword}%`, `%${keyword}%`, `%${keyword}%`]);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

// ==================== 统计 ====================
app.get("/api/stats/newspapers", auth, async (req, res) => {
  const [rows] = await pool.query(
    `SELECT n.paper_id, n.paper_name, n.category, COUNT(sub.sub_id) as sub_count, 
     COALESCE(SUM(sub.quantity),0) as total_qty, COALESCE(SUM(sub.total_amount),0) as total_amount
     FROM newspaper n LEFT JOIN subscription sub ON n.paper_id = sub.paper_id AND sub.status='active'
     GROUP BY n.paper_id ORDER BY total_amount DESC`);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.get("/api/stats/subscribers", auth, async (req, res) => {
  const [rows] = await pool.query(
    `SELECT s.sub_id, s.sub_name, d.dept_name, COUNT(sub.sub_id) as paper_count, 
     COALESCE(SUM(sub.total_amount),0) as total_amount
     FROM subscriber s LEFT JOIN department d ON s.dept_id = d.dept_id
     LEFT JOIN subscription sub ON s.sub_id = sub.subscriber_id AND sub.status='active'
     GROUP BY s.sub_id ORDER BY total_amount DESC`);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.get("/api/stats/departments", auth, async (req, res) => {
  const [rows] = await pool.query(
    `SELECT d.dept_id, d.dept_name, COUNT(DISTINCT s.sub_id) as sub_count, 
     COUNT(sub.sub_id) as sub_times, COALESCE(SUM(sub.total_amount),0) as total_amount
     FROM department d LEFT JOIN subscriber s ON d.dept_id = s.dept_id
     LEFT JOIN subscription sub ON s.sub_id = sub.subscriber_id AND sub.status='active'
     GROUP BY d.dept_id ORDER BY total_amount DESC`);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

// ==================== 统计概览 ====================
app.get("/api/dashboard", auth, async (req, res) => {
  const [[{ subCount }]] = await pool.query("SELECT COUNT(*) as subCount FROM subscriber WHERE status=1");
  const [[{ paperCount }]] = await pool.query("SELECT COUNT(*) as paperCount FROM newspaper WHERE status='selling'");
  const [[{ activeSub }]] = await pool.query("SELECT COUNT(*) as activeSub FROM subscription WHERE status='active'");
  const [[{ totalAmount }]] = await pool.query("SELECT COALESCE(SUM(total_amount),0) as totalAmount FROM subscription WHERE status='active'");
  res.json({ 
    subCount, 
    paperCount, 
    activeSub, 
    totalAmount: Number(totalAmount) 
  });
});

// ==================== 操作员管理 ====================
app.get("/api/operators", auth, adminOnly, async (req, res) => {
  const [rows] = await pool.query("SELECT op_id, op_name, role, phone, status, last_login, create_time FROM operator ORDER BY op_id");
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.post("/api/operators", auth, adminOnly, async (req, res) => {
  const { op_name, password, role, phone } = req.body;
  const [r] = await pool.query("INSERT INTO operator (op_name, password, role, phone) VALUES (?,?,?,?)",
    [op_name, sha256(password), role || "operator", phone || ""]);
  res.json({ id: r.insertId });
});

app.put("/api/operators/:id/reset-password", auth, adminOnly, async (req, res) => {
  await pool.query("UPDATE operator SET password=? WHERE op_id=?", [sha256(req.body.password || "123456"), req.params.id]);
  res.json({ success: true });
});

app.put("/api/operators/:id/toggle-status", auth, adminOnly, async (req, res) => {
  await pool.query("UPDATE operator SET status = CASE WHEN status=1 THEN 0 ELSE 1 END WHERE op_id=?", [req.params.id]);
  res.json({ success: true });
});

// ==================== 操作日志 ====================
app.get("/api/logs", auth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT l.*, o.op_name FROM operation_log l LEFT JOIN operator o ON l.operator_id = o.op_id ORDER BY l.log_time DESC LIMIT 200");
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

// ==================== 备份 ====================
app.post("/api/backup", auth, adminOnly, async (req, res) => {
  const { execSync } = require("child_process");
  const fs = require("fs");
  const path = require("path");
  const backupDir = path.join(__dirname, "backup");
  if (!fs.existsSync(backupDir)) fs.mkdirSync(backupDir, { recursive: true });
  const timestamp = new Date().toISOString().replace(/[:.]/g, "-");
  const filename = `subscription_db_backup_${timestamp}.sql`;
  const filepath = path.join(backupDir, filename);
  try {
    execSync(`"D:\\MySQL\\MySQL Server 8.0\\bin\\mysqldump.exe" -u root -p159753 subscription_db -r "${filepath}"`, { timeout: 30000 });
    await pool.query("INSERT INTO backup_log (file_name, file_path, backup_type, operator_id) VALUES (?,?,'手动',?)",
      [filename, filepath, req.user.id]);
    res.json({ success: true, filename });
  } catch (e) {
    res.status(500).json({ error: "备份失败: " + e.message });
  }
});

app.get("/api/backups", auth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT l.*, o.op_name FROM backup_log l LEFT JOIN operator o ON l.operator_id = o.op_id ORDER BY l.backup_time DESC");
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

// ==================== 数据库信息 ====================
app.get("/api/db-info", auth, async (req, res) => {
  const fs = require("fs");
  const path = require("path");
  // MySQL 数据目录
  const [datadirRows] = await pool.query("SHOW VARIABLES LIKE 'datadir'");
  const datadir = datadirRows[0] ? datadirRows[0].Value : "未知";
  // 备份目录
  const backupDir = path.join(__dirname, "backup");
  const backupExists = fs.existsSync(backupDir);
  let backupFiles = [];
  if (backupExists) {
    backupFiles = fs.readdirSync(backupDir).filter(f => f.endsWith(".sql"));
  }
  // 数据库大小
  const [[{ dbSize }]] = await pool.query(
    "SELECT COALESCE(ROUND(SUM(data_length+index_length)/1024/1024,2),0) as dbSize FROM information_schema.tables WHERE table_schema='subscription_db'");
  // 表数量
  const [[{ tableCount }]] = await pool.query(
    "SELECT COUNT(*) as tableCount FROM information_schema.tables WHERE table_schema='subscription_db'");
  
  res.json({
    dataDir: datadir,
    database: "subscription_db",
    dbSizeMB: dbSize,
    tableCount: tableCount,
    backupDir: backupDir,
    backupExists: backupExists,
    backupFileCount: backupFiles.length,
    backupFiles: backupFiles
  });
});

// ==================== 数据导出 ====================
const exportableTables = {
  subscriber: { sql: "SELECT s.*, d.dept_name FROM subscriber s LEFT JOIN department d ON s.dept_id = d.dept_id", name: "订阅人员" },
  newspaper: { sql: "SELECT * FROM newspaper", name: "报刊信息" },
  subscription: { sql: "SELECT sub.*, s.sub_name, n.paper_name, o.op_name FROM subscription sub LEFT JOIN subscriber s ON sub.subscriber_id = s.sub_id LEFT JOIN newspaper n ON sub.paper_id = n.paper_id LEFT JOIN operator o ON sub.operator_id = o.op_id", name: "订阅记录" },
  department: { sql: "SELECT * FROM department", name: "部门" },
  operator: { sql: "SELECT op_id, op_name, role, phone, status, last_login, create_time FROM operator", name: "操作员" }
};

app.get("/api/export/:table", auth, async (req, res) => {
  const table = req.params.table;
  if (!exportableTables[table]) return res.status(400).json({ error: "不支持的表" });
  try {
    const [rows] = await pool.query(exportableTables[table].sql);
    res.json(rows);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// ==================== 数据恢复（上传SQL文件）====================
const multer = require("multer");
const upload = multer({ dest: path.join(__dirname, "uploads") });
if (!fs.existsSync(path.join(__dirname, "uploads"))) fs.mkdirSync(path.join(__dirname, "uploads"), { recursive: true });


// 报刊封面上传

app.post("/api/upload/cover", auth, upload.single("cover"), async (req, res) => {

  if (!req.file) return res.status(400).json({ error: "请选择图片" });

  const url = "/uploads/" + req.file.filename;

  res.json({ url, filename: req.file.filename });

});



// 提供上传文件访问




app.post("/api/restore", auth, upload.single("backup"), async (req, res) => {
  if (!req.file) return res.status(400).json({ error: "请选择备份文件" });
  const filePath = req.file.path;
  try {
    const { execSync } = require("child_process");
    execSync(`"D:\\MySQL\\MySQL Server 8.0\\bin\\mysql.exe" -u root -p159753 subscription_db < "${filePath}"`, { timeout: 60000 });
    // 记录恢复日志
    await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
      [req.user.id, "恢复数据", "数据库", "通过文件上传恢复: " + req.file.originalname]);
    res.json({ success: true });
  } catch (e) {
    res.status(500).json({ error: "恢复失败: " + e.message });
  } finally {
    try { fs.unlinkSync(filePath); } catch(e) {}
  }
});

// ==================== 下载备份 ====================
app.get("/api/backup-download/:id", auth, async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT file_path FROM backup_log WHERE backup_id=?", [req.params.id]);
    if (rows.length === 0) return res.status(404).json({ error: "备份记录不存在" });
    const filePath = rows[0].file_path;
    if (!fs.existsSync(filePath)) return res.status(404).json({ error: "备份文件不存在" });
    res.download(filePath);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// ==================== 配送管理 ====================
app.get("/api/delivery/tasks", auth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT t.*, d.dp_name, n.paper_name, s.sub_name as subscriber_name FROM delivery_task t " +
    "LEFT JOIN delivery_personnel d ON t.dp_id = d.dp_id " +
    "LEFT JOIN subscription sub ON t.sub_id = sub.sub_id " +
    "LEFT JOIN newspaper n ON sub.paper_id = n.paper_id " +
    "LEFT JOIN subscriber s ON sub.subscriber_id = s.sub_id " +
    "ORDER BY t.deliver_date DESC LIMIT 200");
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

// ==================== 配送人员列表 ====================
app.get("/api/delivery/personnel", auth, async (req, res) => {
  const [rows] = await pool.query("SELECT * FROM delivery_personnel WHERE status='active' ORDER BY dp_id");
  res.json(rows);
});

// 批量分配配送员
app.put("/api/delivery/assign", auth, async (req, res) => {
  const { taskIds, dpId } = req.body;
  if (!taskIds || taskIds.length === 0) return res.status(400).json({ error: "请选择任务" });
  const placeholders = taskIds.map(() => "?").join(",");
  await pool.query(`UPDATE delivery_task SET dp_id=? WHERE task_id IN (${placeholders})`, [dpId, ...taskIds]);
  await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
    [req.user.id, "分配配送员", "配送管理", `分配${taskIds.length}个任务给配送员#${dpId}`]);
  res.json({ success: true });
});

app.put("/api/delivery/batch-status", auth, async (req, res) => {
  const { ids, status } = req.body;
  if (!ids || ids.length === 0) return res.status(400).json({ error: "请选择任务" });
  const placeholders = ids.map(() => "?").join(",");
  await pool.query(`UPDATE delivery_task SET status=? WHERE task_id IN (${placeholders})`, [status, ...ids]);
  await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
    [req.user.id, "批量更新配送", "配送管理", `更新${ids.length}个配送任务为${status}`]);
  res.json({ success: true });
});

// ==================== 售后管理 ====================
app.get("/api/aftersale", auth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT a.*, o.op_name as handler_name FROM after_sale a LEFT JOIN operator o ON a.handler_id = o.op_id ORDER BY a.create_time DESC");
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);if(r.refund_amount)r.refund_amount=Number(r.refund_amount);return r}));
});

app.put("/api/aftersale/:id", auth, async (req, res) => {
  const { status, note } = req.body;
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    await conn.query("UPDATE after_sale SET status=?, handler_id=?, handle_note=?, handle_time=NOW() WHERE as_id=?",
      [status, req.user.id, note || "", req.params.id]);
    if (status === "completed") {
      const [asRows] = await conn.query("SELECT sub_id FROM after_sale WHERE as_id=?", [req.params.id]);
      if (asRows.length > 0) {
        await conn.query("UPDATE subscription SET status='refunded', notes=CONCAT(notes,'; 售后通过已退款') WHERE sub_id=?",
          [asRows[0].sub_id]);
      }
    } else if (status === "rejected") {
      const [asRows] = await conn.query("SELECT sub_id, handle_note FROM after_sale WHERE as_id=?", [req.params.id]);
      if (asRows.length > 0) {
        const rejectNote = note || "管理员驳回了退订申请";
        await conn.query("UPDATE subscription SET status='active', notes=CONCAT(notes,'; 退订被驳回: ',?) WHERE sub_id=?",
          [rejectNote, asRows[0].sub_id]);
      }
    }
    await conn.commit();
    res.json({ success: true });
  } catch (e) {
    await conn.rollback();
    res.status(500).json({ error: e.message });
  } finally { conn.release(); }
});

// ==================== 公告管理 ====================
app.get("/api/announcements", auth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT a.*, o.op_name as publisher_name FROM announcement a LEFT JOIN operator o ON a.publisher = o.op_id ORDER BY a.is_top DESC, a.publish_time DESC");
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);return r}));
});

app.post("/api/announcements", auth, async (req, res) => {
  const { title, content, ann_type, priority } = req.body;
  const [r] = await pool.query(
    "INSERT INTO announcement (title, content, ann_type, priority, status, publisher, publish_time) VALUES (?,?,?,?,'published',?,NOW())",
    [title, content || "", ann_type || "other", priority || "normal", req.user.id]);
  await pool.query("INSERT INTO operation_log (operator_id, action, target, details) VALUES (?,?,?,?)",
    [req.user.id, "发布公告", "公告管理", `发布: ${title}`]);
  res.json({ id: r.insertId });
});

app.delete("/api/announcements/:id", auth, async (req, res) => {
  try {
    await pool.query("DELETE FROM announcement WHERE ann_id=?", [req.params.id]);
    res.json({ success: true });
  } catch(e) {
    res.status(500).json({ error: e.message });
  }
});

// ==================== 启动 ====================
// 全局错误处理中间件
app.use((err, req, res, next) => {
  console.error("请求错误:", err.message);
  res.status(500).json({ error: "服务器内部错误" });
});

// ==================== 用户端 API ====================
// 用户注册
app.post("/api/user/register", async (req, res) => {
  const { phone, password, username } = req.body;
  if (!phone || !password) return res.status(400).json({ error: "手机号和密码必填" });
  try {
    const [exists] = await pool.query("SELECT user_id FROM user_account WHERE phone=?", [phone]);
    if (exists.length > 0) return res.status(400).json({ error: "该手机号已注册" });
    const name = username || "用户" + phone.slice(-4);
    const [r] = await pool.query(
      "INSERT INTO user_account (username, password, phone, status, real_name_status) VALUES (?,?,?,'normal','unverified')",
      [name, crypto.createHash("sha256").update(password).digest("hex"), phone]);
    res.json({ id: r.insertId, message: "注册成功" });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// 用户登录（手机号/用户名）
app.post("/api/user/login", async (req, res) => {
  const { account, password } = req.body;
  if (!account || !password) return res.status(400).json({ error: "账号和密码必填" });
  try {
    const [rows] = await pool.query(
      "SELECT * FROM user_account WHERE (phone=? OR username=?) AND status='normal'", [account, account]);
    if (rows.length === 0) return res.status(401).json({ error: "账号不存在或被冻结" });
    const user = rows[0];
    if (user.password !== crypto.createHash("sha256").update(password).digest("hex"))
      return res.status(401).json({ error: "密码错误" });
    const token = jwt.sign({ id: user.user_id, type: "user", name: user.username }, SECRET, { expiresIn: "30d" });
    res.json({ token, user: { id: user.user_id, username: user.username, phone: user.phone } });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// 用户端认证中间件
function userAuth(req, res, next) {
  const token = req.headers.authorization?.split(" ")[1];
  if (!token) return res.status(401).json({ error: "未登录" });
  try {
    const decoded = jwt.verify(token, SECRET);
    if (decoded.type !== "user") return res.status(403).json({ error: "非用户令牌" });
    req.userId = decoded.id;
    req.userName = decoded.name;
    next();
  } catch (e) { return res.status(401).json({ error: "登录已过期" }); }
}

// 用户资料
app.get("/api/user/profile", userAuth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT u.*, s.sub_name, s.address FROM user_account u LEFT JOIN subscriber s ON u.sub_id = s.sub_id WHERE u.user_id=?", [req.userId]);
  if (rows.length === 0) return res.status(404).json({ error: "用户不存在" });
  const u = rows[0];
  res.json({ id: u.user_id, username: u.username, phone: u.phone, email: u.email,
    subName: u.sub_name, address: u.address, avatar: u.avatar,
    status: u.status, realNameStatus: u.real_name_status, createTime: u.create_time });
});

app.put("/api/user/profile", userAuth, async (req, res) => {
  const { username, email } = req.body;
  try {
    await pool.query("UPDATE user_account SET username=COALESCE(?,username), email=COALESCE(?,email) WHERE user_id=?",
      [username || null, email || null, req.userId]);
    res.json({ success: true });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// 修改密码
app.put("/api/user/password", userAuth, async (req, res) => {
  const { oldPwd, newPwd } = req.body;
  try {
    const [rows] = await pool.query("SELECT password FROM user_account WHERE user_id=?", [req.userId]);
    if (rows[0].password !== crypto.createHash("sha256").update(oldPwd).digest("hex"))
      return res.status(400).json({ error: "原密码错误" });
    await pool.query("UPDATE user_account SET password=? WHERE user_id=?",
      [crypto.createHash("sha256").update(newPwd).digest("hex"), req.userId]);
    res.json({ success: true });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// 用户端可订阅报刊列表
app.get("/api/user/newspapers", async (req, res) => {
  const { category, period, sort, keyword } = req.query;
  let sql = "SELECT * FROM newspaper WHERE status IN ('selling','presale')";
  const params = [];
  if (keyword) { sql += " AND (paper_name LIKE ? OR publisher LIKE ?)"; params.push(`%${keyword}%`, `%${keyword}%`); }
  if (category) { sql += " AND category=?"; params.push(category); }
  if (period) { sql += " AND period=?"; params.push(period); }
  if (sort === "price_asc") sql += " ORDER BY price ASC";
  else if (sort === "price_desc") sql += " ORDER BY price DESC";
  else sql += " ORDER BY is_recommend DESC, sort_order ASC, paper_id";
  const [rows] = await pool.query(sql, params);
  res.json(rows);
});

// 报刊详情
app.get("/api/user/newspapers/:id", async (req, res) => {
  const [rows] = await pool.query("SELECT * FROM newspaper WHERE paper_id=?", [req.params.id]);
  if (rows.length === 0) return res.status(404).json({ error: "报刊不存在" });
  res.json(rows[0]);
});

// ===== 购物车 =====
app.get("/api/user/cart", userAuth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT c.*, n.paper_name, n.price, n.category, n.cover_url FROM cart c JOIN newspaper n ON c.paper_id=n.paper_id WHERE c.user_id=?", [req.userId]);
  res.json(rows);
});

app.post("/api/user/cart", userAuth, async (req, res) => {
  const { paper_id, quantity, months } = req.body;
  try {
    const [paper] = await pool.query("SELECT * FROM newspaper WHERE paper_id=?", [paper_id]);
    if (paper.length === 0) return res.status(404).json({ error: "报刊不存在" });
    const p = paper[0];
    const total = p.price * months * (quantity || 1);
    // 如果已存在则更新数量
    const [existing] = await pool.query("SELECT * FROM cart WHERE user_id=? AND paper_id=?", [req.userId, paper_id]);
    if (existing.length > 0) {
      await pool.query("UPDATE cart SET quantity=quantity+?, months=? WHERE user_id=? AND paper_id=?",
        [quantity || 1, months || 12, req.userId, paper_id]);
    } else {
      await pool.query(
        "INSERT INTO cart (user_id, paper_id, quantity, months, unit_price, total_amount) VALUES (?,?,?,?,?,?)",
        [req.userId, paper_id, quantity || 1, months || 12, p.price, total]);
    }
    res.json({ success: true });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.put("/api/user/cart/:id", userAuth, async (req, res) => {
  const { quantity, months } = req.body;
  try {
    await pool.query("UPDATE cart SET quantity=COALESCE(?,quantity), months=COALESCE(?,months) WHERE cart_id=? AND user_id=?",
      [quantity || null, months || null, req.params.id, req.userId]);
    res.json({ success: true });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.delete("/api/user/cart/:id", userAuth, async (req, res) => {
  await pool.query("DELETE FROM cart WHERE cart_id=? AND user_id=?", [req.params.id, req.userId]);
  res.json({ success: true });
});

app.delete("/api/user/cart", userAuth, async (req, res) => {
  await pool.query("DELETE FROM cart WHERE user_id=?", [req.userId]);
  res.json({ success: true });
});

// ===== 订单 =====
app.post("/api/user/orders", userAuth, async (req, res) => {
  const { items, address } = req.body;  // items: [{paper_id, quantity, months}]
  if (!items || items.length === 0) return res.status(400).json({ error: "请选择报刊" });
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    let totalAmount = 0;
    const orderNo = "U" + Date.now();
    // 获取或创建 subscriber 记录
    let subId = null;
    const [userRows] = await conn.query("SELECT * FROM user_account WHERE user_id=?", [req.userId]);
    if (userRows[0].sub_id) {
      subId = userRows[0].sub_id;
    } else {
      // 创建订阅人员
      const [r] = await conn.query("INSERT INTO subscriber (sub_name, phone, address, status) VALUES (?,?,?,1)",
        [userRows[0].username, userRows[0].phone, address || ""]);
      subId = r.insertId;
      await conn.query("UPDATE user_account SET sub_id=? WHERE user_id=?", [subId, req.userId]);
    }
    for (const item of items) {
      const [paper] = await conn.query("SELECT * FROM newspaper WHERE paper_id=?", [item.paper_id]);
      const p = paper[0];
      const qty = item.quantity || 1;
      const months = item.months || 12;
      const startDate = new Date();
      const endDate = new Date(); endDate.setMonth(endDate.getMonth() + months);
      const amount = p.price * qty * months;
      totalAmount += amount;
      await conn.query(
        "INSERT INTO subscription (subscriber_id, user_id, paper_id, quantity, start_date, end_date, months, unit_price, total_amount, actual_amount, order_no, status) VALUES (?,?,?,?,?,?,?,?,?,?,?,'pending_pay')",
        [subId, req.userId, item.paper_id, qty,
         startDate.toISOString().slice(0,10), endDate.toISOString().slice(0,10),
         months, p.price, amount, amount, orderNo]);
    }
    // 清除购物车中已下单的项
    const paperIds = items.map(i => i.paper_id);
    if (paperIds.length > 0) {
      await conn.query("DELETE FROM cart WHERE user_id=? AND paper_id IN (?)", [req.userId, paperIds]);
    }
    await conn.commit();
    res.json({ orderNo, totalAmount, success: true });
  } catch (e) {
    await conn.rollback();
    res.status(500).json({ error: e.message });
  } finally { conn.release(); }
});

app.get("/api/user/orders", userAuth, async (req, res) => {
  const [rows] = await pool.query(
    `SELECT sub.*, n.paper_name, n.category FROM subscription sub
     JOIN newspaper n ON sub.paper_id=n.paper_id
     WHERE sub.user_id=? ORDER BY sub.sub_time DESC`, [req.userId]);
  res.json(rows);
});

app.put("/api/user/orders/:id/cancel", userAuth, async (req, res) => {
  const [r] = await pool.query(
    "UPDATE subscription SET status='cancelled' WHERE sub_id=? AND user_id=? AND status='pending_pay'",
    [req.params.id, req.userId]);
  if (r.affectedRows === 0) return res.status(400).json({ error: "只能取消待支付订单" });
  res.json({ success: true });
});

app.put("/api/user/orders/:id/pay", userAuth, async (req, res) => {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const [sub] = await conn.query("SELECT * FROM subscription WHERE sub_id=? AND user_id=?", [req.params.id, req.userId]);
    if (sub.length === 0) { await conn.rollback(); return res.status(404).json({ error: "订单不存在" }); }
    await conn.query("UPDATE subscription SET status='active', pay_time=NOW() WHERE sub_id=?", [req.params.id]);
    await conn.query("INSERT INTO payment_record (order_no, sub_id, user_id, amount, pay_method, pay_status, pay_time) VALUES (?,?,?,?,?,'success',NOW())",
      [sub[0].order_no, req.params.id, req.userId, sub[0].total_amount, 'wechat']);
    await conn.commit();
    // 生成配送任务
    try { await generateDeliveryTasks(req.params.id); } catch(e) { console.error("生成配送任务失败:", e.message); }
    res.json({ success: true });
  } catch (e) {
    await conn.rollback();
    res.status(500).json({ error: e.message });
  } finally { conn.release(); }
});

// 配送进度
app.get("/api/user/delivery/:subId", userAuth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT t.*, d.dp_name, n.paper_name FROM delivery_task t LEFT JOIN delivery_personnel d ON t.dp_id=d.dp_id LEFT JOIN subscription sub ON t.sub_id=sub.sub_id LEFT JOIN newspaper n ON sub.paper_id=n.paper_id WHERE t.sub_id=? ORDER BY t.deliver_date",
    [req.params.subId]);
  res.json(rows);
});

// 分类列表
app.get("/api/user/categories", async (req, res) => {
  const [rows] = await pool.query("SELECT * FROM news_category WHERE status=1 ORDER BY sort_order");
  res.json(rows);
});

// 用户申请退订（创建售后记录）
app.post("/api/user/unsubscribe", userAuth, async (req, res) => {
  const { subId, reason } = req.body;
  try {
    const [sub] = await pool.query("SELECT * FROM subscription WHERE sub_id=? AND user_id=? AND status IN (\"active\",\"paid\")", [subId, req.userId]);
    if (sub.length === 0) return res.status(400).json({ error: "只能退订有效订阅" });
    const s = sub[0];
    const start = new Date(s.start_date);
    const totalMonths = s.months || 12;
    const usedMonths = Math.max(0, Math.floor((Date.now() - start.getTime()) / (30*24*60*60*1000)));
    const refundRatio = Math.max(0, (totalMonths - usedMonths) / totalMonths);
    const refundAmount = parseFloat((s.total_amount * refundRatio).toFixed(2));
    await pool.query("UPDATE subscription SET status=\"refunding\" WHERE sub_id=?", [subId]);
    await pool.query("INSERT INTO after_sale (sub_id, user_id, as_type, reason, refund_amount, status) VALUES (?,?,?,?,?,\"pending\")", [subId, req.userId, "unsubscribe", reason || "用户主动退订", refundAmount]);
    res.json({ success: true, refundAmount });
  } catch (e) { res.status(500).json({ error: e.message }); }
});
// 获取用户的售后记录
app.get("/api/user/aftersales", userAuth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT * FROM after_sale WHERE user_id=? ORDER BY create_time DESC", [req.userId]);
  res.json(rows.map(function(r){if(r.total_amount)r.total_amount=Number(r.total_amount);if(r.refund_amount)r.refund_amount=Number(r.refund_amount);return r}));
});


// 用户端获取已发布公告

app.get("/api/user/announcements", async (req, res) => {

  try {

    const [rows] = await pool.query(

      "SELECT * FROM announcement WHERE status=? ORDER BY is_top DESC, publish_time DESC", ["published"]);

    res.json(rows);

  } catch (e) { res.status(500).json({ error: e.message }); }

});



app.listen(PORT, () => {
  console.log(`========================================`);
  console.log(`  报刊订阅管理系统 - Web版`);
  console.log(`  http://localhost:${PORT}`);
  console.log(`========================================`);
  console.log(`  默认账号: 超级管理员 / admin123`);
  console.log(`  系统管理员  / admin123`);
  console.log(`  操作员01   / admin123`);
  console.log(`  审核员01   / admin123`);
  console.log(`========================================`);
});
