const http = require("http");
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".json": "application/json",
  ".ico": "image/x-icon"
};

function serveStatic(filePath, res) {
  try {
    const ext = path.extname(filePath);
    const content = fs.readFileSync(filePath);
    res.writeHead(200, { "Content-Type": MIME[ext] || "text/plain; charset=utf-8", "Content-Length": content.length });
    res.end(content);
    return true;
  } catch(e) { return false; }
}

const server = http.createServer((req, res) => {
  console.log(req.method, req.url);
  const publicDir = path.join(__dirname, "public");
  
  // 静态文件
  if (req.method === "GET" && req.url !== "/" && !req.url.startsWith("/api")) {
    if (serveStatic(path.join(publicDir, req.url), res)) return;
  }
  
  // 首页
  if (req.method === "GET" && req.url === "/") {
    if (serveStatic(path.join(publicDir, "index.html"), res)) return;
    res.writeHead(404); res.end("home not found"); return;
  }

  // API路由
  if (req.method === "POST" && req.url === "/api/login") return handleLogin(req, res);
  
  // 404
  res.writeHead(404); res.end("Not Found");
});

const mysql = require("mysql2/promise");
const pool = mysql.createPool({ host:"localhost",user:"root",password:"159753",database:"subscription_db",charset:"utf8" });

const SECRET = "sub2026";
const jwt = require("jsonwebtoken");

function sha256(t) { return crypto.createHash("sha256").update(t).digest("hex"); }

async function handleLogin(req, res) {
  let body = "";
  req.on("data", c => body += c);
  req.on("end", async () => {
    try {
      const { username, password } = JSON.parse(body);
      const [rows] = await pool.query("SELECT * FROM operator WHERE op_name=? AND status=1", [username]);
      if (rows.length === 0) return res.end(JSON.stringify({ error: "用户名或密码错误" }));
      const op = rows[0];
      if (op.password !== sha256(password)) return res.end(JSON.stringify({ error: "用户名或密码错误" }));
      const token = jwt.sign({ id: op.op_id, name: op.op_name, role: op.role }, SECRET, { expiresIn: "8h" });
      res.writeHead(200, { "Content-Type": "application/json" });
      res.end(JSON.stringify({ token, user: { id: op.op_id, name: op.op_name, role: op.role } }));
    } catch(e) { res.end(JSON.stringify({ error: e.message })); }
  });
}

server.listen(3000, () => {
  console.log("Server ready: http://localhost:3000");
  console.log("Public dir:", path.resolve("public"));
  console.log("Index exists:", fs.existsSync(path.join(__dirname, "public", "index.html")));
});
