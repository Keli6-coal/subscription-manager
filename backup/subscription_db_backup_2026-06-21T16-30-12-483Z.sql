-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: localhost    Database: subscription_db
-- ------------------------------------------------------
-- Server version	8.0.45

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `after_sale`
--

DROP TABLE IF EXISTS `after_sale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `after_sale` (
  `as_id` int NOT NULL AUTO_INCREMENT COMMENT '售后编号',
  `sub_id` int NOT NULL COMMENT '订阅编号',
  `user_id` int DEFAULT NULL COMMENT '用户编号',
  `as_type` enum('unsubscribe','miss_delivery','wrong_delivery','damage','not_received') DEFAULT 'unsubscribe' COMMENT '类型: unsubscribe退订, miss_delivery漏送, wrong_delivery错送, damage破损, not_received未收到',
  `reason` varchar(500) DEFAULT NULL COMMENT '申请原因',
  `refund_amount` decimal(10,2) DEFAULT NULL COMMENT '退费金额',
  `status` enum('pending','processing','completed','rejected') DEFAULT 'pending' COMMENT '状态: pending待审核, processing处理中, completed已完成, rejected已驳回',
  `handler_id` int DEFAULT NULL COMMENT '处理人(操作员编号)',
  `handle_note` varchar(500) DEFAULT NULL COMMENT '处理意见',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `handle_time` datetime DEFAULT NULL COMMENT '处理时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`as_id`),
  KEY `user_id` (`user_id`),
  KEY `handler_id` (`handler_id`),
  KEY `idx_sub` (`sub_id`),
  KEY `idx_status` (`status`),
  KEY `idx_type` (`as_type`),
  CONSTRAINT `after_sale_ibfk_1` FOREIGN KEY (`sub_id`) REFERENCES `subscription` (`sub_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `after_sale_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `after_sale_ibfk_3` FOREIGN KEY (`handler_id`) REFERENCES `operator` (`op_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='售后申请表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `after_sale`
--

LOCK TABLES `after_sale` WRITE;
/*!40000 ALTER TABLE `after_sale` DISABLE KEYS */;
INSERT INTO `after_sale` VALUES (1,17,NULL,'unsubscribe','工作调动，不再需要订阅',45.00,'completed',1,'审核通过，已退款','2026-08-10 09:00:00','2026-08-11 09:00:00','2026-06-22 00:08:33'),(2,5,NULL,'miss_delivery','第2期报刊未收到',0.00,'pending',NULL,NULL,'2026-09-15 10:30:00',NULL,'2026-06-22 00:08:33'),(3,12,NULL,'damage','收到的报刊有破损',0.00,'pending',NULL,NULL,'2026-09-20 14:00:00',NULL,'2026-06-22 00:08:33');
/*!40000 ALTER TABLE `after_sale` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `announcement`
--

DROP TABLE IF EXISTS `announcement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `announcement` (
  `ann_id` int NOT NULL AUTO_INCREMENT COMMENT '公告编号',
  `title` varchar(200) NOT NULL COMMENT '公告标题',
  `content` text COMMENT '公告内容',
  `ann_type` enum('price_change','stop','change','holiday','other') DEFAULT 'other' COMMENT '类型: price_change调价, stop停刊, change改刊, holiday休刊, other其他',
  `priority` enum('low','normal','high','urgent') DEFAULT 'normal' COMMENT '优先级',
  `is_top` tinyint DEFAULT '0' COMMENT '是否置顶: 0否 1是',
  `status` enum('draft','published','archived') DEFAULT 'published' COMMENT '状态: draft草稿, published已发布, archived已归档',
  `publisher` int DEFAULT NULL COMMENT '发布人(操作员编号)',
  `publish_time` datetime DEFAULT NULL COMMENT '发布时间',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ann_id`),
  KEY `publisher` (`publisher`),
  KEY `idx_type` (`ann_type`),
  KEY `idx_status` (`status`),
  KEY `idx_top` (`is_top`,`publish_time`),
  CONSTRAINT `announcement_ibfk_1` FOREIGN KEY (`publisher`) REFERENCES `operator` (`op_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='系统公告表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `announcement`
--

LOCK TABLES `announcement` WRITE;
/*!40000 ALTER TABLE `announcement` DISABLE KEYS */;
INSERT INTO `announcement` VALUES (1,'欢迎使用报刊订阅管理系统','本系统支持在线订阅、配送跟踪、数据统计等功能。如有问题请联系管理员。','other','normal',1,'published',1,'2026-06-21 23:51:46','2026-06-21 23:51:46','2026-06-21 23:51:46'),(2,'2026年报刊调价通知','部分报刊将于2026年3月起调整订阅价格，详情请查看报刊列表。','price_change','high',1,'published',1,'2026-06-21 23:51:46','2026-06-21 23:51:46','2026-06-21 23:51:46'),(3,'关于2026年国庆节休刊通知','尊敬的订阅用户：国庆节期间部分报刊将暂停出版，休刊期间的报刊将在节后安排补发。','holiday','high',1,'published',1,'2026-09-25 10:00:00','2026-06-22 00:08:33','2026-06-22 00:08:33'),(4,'《读者》杂志2027年调价通知','自2027年1月起，《读者》杂志单价调整为10元/期，全年定价120元。','price_change','normal',0,'published',1,'2026-10-01 08:00:00','2026-06-22 00:08:33','2026-06-22 00:08:33'),(5,'《电脑报》停刊通知','感谢广大读者多年来的支持与厚爱，《电脑报》将于2026年12月31日正式停刊。','stop','urgent',1,'published',1,'2026-10-15 09:00:00','2026-06-22 00:08:33','2026-06-22 00:08:33');
/*!40000 ALTER TABLE `announcement` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `backup_log`
--

DROP TABLE IF EXISTS `backup_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `backup_log` (
  `backup_id` int NOT NULL AUTO_INCREMENT COMMENT '备份编号',
  `file_name` varchar(200) NOT NULL COMMENT '备份文件名',
  `file_path` varchar(500) DEFAULT NULL COMMENT '文件路径',
  `file_size` bigint DEFAULT NULL COMMENT '文件大小(字节)',
  `backup_type` enum('手动','自动') DEFAULT '手动' COMMENT '备份类型',
  `operator_id` int DEFAULT NULL COMMENT '操作员编号',
  `backup_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '备份时间',
  `restore_time` datetime DEFAULT NULL COMMENT '恢复时间',
  `status` tinyint DEFAULT '1' COMMENT '状态: 1成功 0失败',
  PRIMARY KEY (`backup_id`),
  KEY `operator_id` (`operator_id`),
  KEY `idx_backup_time` (`backup_time`),
  CONSTRAINT `backup_log_ibfk_1` FOREIGN KEY (`operator_id`) REFERENCES `operator` (`op_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='备份日志表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `backup_log`
--

LOCK TABLES `backup_log` WRITE;
/*!40000 ALTER TABLE `backup_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `backup_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `banner`
--

DROP TABLE IF EXISTS `banner`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `banner` (
  `banner_id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(100) DEFAULT NULL COMMENT '标题',
  `image_url` varchar(200) NOT NULL COMMENT '图片URL',
  `link_url` varchar(200) DEFAULT NULL COMMENT '链接URL',
  `sort_order` int DEFAULT '0' COMMENT '排序',
  `status` tinyint DEFAULT '1' COMMENT '状态: 1启用 0禁用',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`banner_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='轮播图表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `banner`
--

LOCK TABLES `banner` WRITE;
/*!40000 ALTER TABLE `banner` DISABLE KEYS */;
INSERT INTO `banner` VALUES (1,'热门报刊推荐','/images/banner1.jpg','/newspaper/list',1,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(2,'新刊上架','/images/banner2.jpg','/newspaper/new',2,1,'2026-06-21 23:51:46','2026-06-21 23:51:46');
/*!40000 ALTER TABLE `banner` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart`
--

DROP TABLE IF EXISTS `cart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart` (
  `cart_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL COMMENT '用户编号',
  `paper_id` int NOT NULL COMMENT '报刊编号',
  `quantity` int NOT NULL DEFAULT '1' COMMENT '份数',
  `months` int NOT NULL DEFAULT '12' COMMENT '订阅月数',
  `start_date` date DEFAULT NULL COMMENT '起始月份',
  `unit_price` decimal(10,2) DEFAULT NULL COMMENT '加入时单价',
  `total_amount` decimal(10,2) DEFAULT NULL COMMENT '小计金额',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`cart_id`),
  UNIQUE KEY `idx_user_paper` (`user_id`,`paper_id`),
  KEY `paper_id` (`paper_id`),
  CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `cart_ibfk_2` FOREIGN KEY (`paper_id`) REFERENCES `newspaper` (`paper_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='购物车表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart`
--

LOCK TABLES `cart` WRITE;
/*!40000 ALTER TABLE `cart` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `delivery_personnel`
--

DROP TABLE IF EXISTS `delivery_personnel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `delivery_personnel` (
  `dp_id` int NOT NULL AUTO_INCREMENT COMMENT '配送人员编号',
  `dp_name` varchar(30) NOT NULL COMMENT '姓名',
  `phone` varchar(20) NOT NULL COMMENT '联系电话',
  `area` varchar(100) DEFAULT NULL COMMENT '负责区域',
  `status` enum('active','idle','off') DEFAULT 'active' COMMENT '状态: active在岗, idle休息, off离职',
  `work_count` int DEFAULT '0' COMMENT '配送次数',
  `performance` decimal(10,2) DEFAULT '0.00' COMMENT '绩效评分',
  `hire_date` date DEFAULT NULL COMMENT '入职日期',
  `operator_id` int DEFAULT NULL COMMENT '关联操作员账号',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`dp_id`),
  KEY `operator_id` (`operator_id`),
  KEY `idx_area` (`area`),
  KEY `idx_status` (`status`),
  CONSTRAINT `delivery_personnel_ibfk_1` FOREIGN KEY (`operator_id`) REFERENCES `operator` (`op_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='配送人员表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `delivery_personnel`
--

LOCK TABLES `delivery_personnel` WRITE;
/*!40000 ALTER TABLE `delivery_personnel` DISABLE KEYS */;
INSERT INTO `delivery_personnel` VALUES (1,'张师傅','13900139001','朝阳区','active',0,0.00,'2026-01-01',NULL,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(2,'李师傅','13900139002','海淀区','active',0,0.00,'2026-01-01',NULL,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(3,'王师傅','13900139003','东城区','active',0,0.00,'2026-01-15',NULL,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(4,'赵师傅','13900139004','西城区','idle',0,0.00,'2026-02-01',NULL,'2026-06-21 23:51:46','2026-06-21 23:51:46');
/*!40000 ALTER TABLE `delivery_personnel` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `delivery_task`
--

DROP TABLE IF EXISTS `delivery_task`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `delivery_task` (
  `task_id` int NOT NULL AUTO_INCREMENT COMMENT '任务编号',
  `sub_id` int NOT NULL COMMENT '订阅编号',
  `dp_id` int DEFAULT NULL COMMENT '配送人员编号',
  `period_no` int DEFAULT NULL COMMENT '期数(第几期)',
  `deliver_date` date DEFAULT NULL COMMENT '应配送日期',
  `actual_date` date DEFAULT NULL COMMENT '实际配送日期',
  `status` enum('pending','delivering','delivered','missed','resent') DEFAULT 'pending' COMMENT '状态: pending待派送, delivering派送中, delivered已送达, missed漏送, resent补发',
  `sign_name` varchar(30) DEFAULT NULL COMMENT '签收人',
  `sign_time` datetime DEFAULT NULL COMMENT '签收时间',
  `notes` varchar(200) DEFAULT NULL COMMENT '备注',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`task_id`),
  KEY `idx_sub` (`sub_id`),
  KEY `idx_dp` (`dp_id`),
  KEY `idx_status` (`status`),
  KEY `idx_deliver_date` (`deliver_date`),
  CONSTRAINT `delivery_task_ibfk_1` FOREIGN KEY (`sub_id`) REFERENCES `subscription` (`sub_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `delivery_task_ibfk_2` FOREIGN KEY (`dp_id`) REFERENCES `delivery_personnel` (`dp_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='配送任务表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `delivery_task`
--

LOCK TABLES `delivery_task` WRITE;
/*!40000 ALTER TABLE `delivery_task` DISABLE KEYS */;
INSERT INTO `delivery_task` VALUES (1,1,1,1,'2026-01-05',NULL,'delivered','张三',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(2,1,1,2,'2026-01-12',NULL,'delivered','张三',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(3,1,1,3,'2026-01-19',NULL,'delivered','张三',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(4,2,1,1,'2026-01-05',NULL,'delivered','王五',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(5,2,1,2,'2026-01-12',NULL,'delivered','王五',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(6,3,2,1,'2026-01-10',NULL,'delivered','李四',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(7,10,3,1,'2026-03-05',NULL,'delivered','林小红',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(8,10,3,2,'2026-03-12',NULL,'delivered','林小红',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(9,14,4,1,'2026-08-05',NULL,'missed',NULL,NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(10,14,4,2,'2026-08-12',NULL,'delivered','吴敏华',NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(11,16,1,1,'2026-10-05',NULL,'delivering',NULL,NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(12,16,1,2,'2026-10-12',NULL,'pending',NULL,NULL,NULL,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(13,4,2,1,'2026-07-05','2026-07-05','delivered','王五',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(14,4,2,2,'2026-07-12','2026-07-12','delivered','王五',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(15,5,1,1,'2026-08-05','2026-08-05','delivered','赵六',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(16,5,1,2,'2026-08-12','2026-08-12','delivered','赵六',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(17,6,2,1,'2026-09-05','2026-09-05','delivered','孙八',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(18,6,2,2,'2026-09-12','2026-09-12','delivered','孙八',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(19,7,3,1,'2026-10-05',NULL,'pending',NULL,NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(20,13,4,1,'2026-07-05','2026-07-05','delivered','陈小明',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(21,13,4,2,'2026-07-12','2026-07-12','delivered','陈小明',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(22,20,2,1,'2026-07-05','2026-07-05','delivered','李四',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(23,20,2,2,'2026-07-12','2026-07-12','delivered','李四',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(24,21,1,1,'2026-08-05','2026-08-05','delivered','张三',NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(25,22,3,1,'2026-09-05',NULL,'delivering',NULL,NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(26,23,4,1,'2026-10-05',NULL,'pending',NULL,NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(27,24,2,1,'2026-10-05',NULL,'pending',NULL,NULL,NULL,'2026-06-22 00:08:33','2026-06-22 00:08:33');
/*!40000 ALTER TABLE `delivery_task` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `department`
--

DROP TABLE IF EXISTS `department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `department` (
  `dept_id` int NOT NULL AUTO_INCREMENT COMMENT '部门编号',
  `dept_name` varchar(50) NOT NULL COMMENT '部门名称',
  `dept_phone` varchar(20) DEFAULT NULL COMMENT '部门电话',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`dept_id`),
  UNIQUE KEY `dept_name` (`dept_name`),
  KEY `idx_dept_name` (`dept_name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='部门表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `department`
--

LOCK TABLES `department` WRITE;
/*!40000 ALTER TABLE `department` DISABLE KEYS */;
INSERT INTO `department` VALUES (1,'技术部','010-12345678','2026-06-21 23:51:46'),(2,'市场部','010-12345679','2026-06-21 23:51:46'),(3,'财务部','010-12345680','2026-06-21 23:51:46'),(4,'人事部','010-12345681','2026-06-21 23:51:46'),(5,'行政部','010-12345682','2026-06-21 23:51:46');
/*!40000 ALTER TABLE `department` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `login_log`
--

DROP TABLE IF EXISTS `login_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `login_log` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `user_type` enum('operator','user') DEFAULT 'operator' COMMENT '用户类型',
  `user_id` int DEFAULT NULL COMMENT '用户编号',
  `username` varchar(30) DEFAULT NULL COMMENT '用户名',
  `login_ip` varchar(50) DEFAULT NULL COMMENT '登录IP',
  `login_device` varchar(200) DEFAULT NULL COMMENT '登录设备',
  `login_status` enum('success','failed','locked') DEFAULT 'success' COMMENT '登录状态',
  `fail_reason` varchar(100) DEFAULT NULL COMMENT '失败原因',
  `login_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`),
  KEY `idx_user` (`user_type`,`user_id`),
  KEY `idx_time` (`login_time`),
  KEY `idx_ip` (`login_ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='登录日志表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `login_log`
--

LOCK TABLES `login_log` WRITE;
/*!40000 ALTER TABLE `login_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `login_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news_category`
--

DROP TABLE IF EXISTS `news_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news_category` (
  `cate_id` int NOT NULL AUTO_INCREMENT COMMENT '分类编号',
  `cate_name` varchar(50) NOT NULL COMMENT '分类名称',
  `parent_id` int DEFAULT NULL COMMENT '父分类编号(支持二级分类)',
  `sort_order` int DEFAULT '0' COMMENT '排序',
  `status` tinyint DEFAULT '1' COMMENT '状态: 1启用 0禁用',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`cate_id`),
  KEY `idx_parent` (`parent_id`),
  CONSTRAINT `news_category_ibfk_1` FOREIGN KEY (`parent_id`) REFERENCES `news_category` (`cate_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='报刊分类表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news_category`
--

LOCK TABLES `news_category` WRITE;
/*!40000 ALTER TABLE `news_category` DISABLE KEYS */;
INSERT INTO `news_category` VALUES (1,'报纸',NULL,1,1,'2026-06-21 23:51:46'),(2,'期刊',NULL,2,1,'2026-06-21 23:51:46'),(3,'杂志',NULL,3,1,'2026-06-21 23:51:46'),(4,'日报',1,1,1,'2026-06-21 23:51:46'),(5,'周报',1,2,1,'2026-06-21 23:51:46'),(6,'月刊',2,1,1,'2026-06-21 23:51:46'),(7,'双月刊',2,2,1,'2026-06-21 23:51:46'),(8,'季刊',3,1,1,'2026-06-21 23:51:46'),(9,'年刊',3,2,1,'2026-06-21 23:51:46');
/*!40000 ALTER TABLE `news_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `newspaper`
--

DROP TABLE IF EXISTS `newspaper`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `newspaper` (
  `paper_id` int NOT NULL AUTO_INCREMENT COMMENT '报刊编号',
  `paper_name` varchar(100) NOT NULL COMMENT '报刊名称',
  `cate_id` int DEFAULT NULL COMMENT '分类编号',
  `category` varchar(30) DEFAULT NULL COMMENT '类别(日报/周刊/月刊/季刊)',
  `publisher` varchar(100) DEFAULT NULL COMMENT '出版社',
  `price` decimal(10,2) NOT NULL COMMENT '单价(元)',
  `yearly_price` decimal(10,2) DEFAULT NULL COMMENT '全年定价',
  `period` varchar(20) DEFAULT NULL COMMENT '出版周期',
  `cover_url` varchar(200) DEFAULT NULL COMMENT '封面图片URL',
  `description` varchar(1000) DEFAULT NULL COMMENT '简介',
  `founder` varchar(50) DEFAULT NULL COMMENT '创刊人',
  `found_date` date DEFAULT NULL COMMENT '创刊日期',
  `stock` int DEFAULT '9999' COMMENT '剩余订阅名额',
  `status` enum('selling','soon_off','stopped','out_of_stock','presale') DEFAULT 'selling' COMMENT '状态: selling在售, soon_off即将下架, stopped停刊, out_of_stock缺货, presale预售',
  `is_recommend` tinyint DEFAULT '0' COMMENT '是否推荐: 0否 1是',
  `sort_order` int DEFAULT '0' COMMENT '排序(越小越靠前)',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`paper_id`),
  UNIQUE KEY `idx_paper_name` (`paper_name`),
  KEY `idx_category` (`category`),
  KEY `idx_status` (`status`),
  KEY `idx_recommend` (`is_recommend`),
  KEY `idx_cate` (`cate_id`),
  CONSTRAINT `newspaper_ibfk_1` FOREIGN KEY (`cate_id`) REFERENCES `news_category` (`cate_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='报刊基本信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `newspaper`
--

LOCK TABLES `newspaper` WRITE;
/*!40000 ALTER TABLE `newspaper` DISABLE KEYS */;
INSERT INTO `newspaper` VALUES (1,'人民日报',4,'日报','人民日报社',1.50,540.00,'每日出版',NULL,'中国共产党中央委员会机关报',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(2,'中国青年报',4,'日报','中国青年报社',1.20,432.00,'每日出版',NULL,'中国共产主义青年团中央机关报',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(3,'读者',6,'月刊','读者出版传媒股份有限公司',9.00,108.00,'每月一期',NULL,'综合类文摘杂志',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(4,'三联生活周刊',6,'周刊','生活·读书·新知三联书店',12.00,576.00,'每周一期',NULL,'综合性新闻和文化周刊',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(5,'财经',6,'周刊','财经杂志社',20.00,960.00,'每周一期',NULL,'财经类专业杂志',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(6,'计算机世界',5,'周刊','计算机世界传媒集团',5.00,240.00,'每周一期',NULL,'IT类专业报纸',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(7,'南方周末',5,'周刊','南方报业传媒集团',3.00,144.00,'每周一期',NULL,'综合性周报',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(8,'中国国家地理',6,'月刊','中国科学院地理科学与资源研究所',30.00,360.00,'每月一期',NULL,'地理知识类杂志',NULL,NULL,9999,'selling',1,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(9,'收获',7,'双月刊','收获文学杂志社',25.00,150.00,'双月一期',NULL,'大型文学双月刊',NULL,NULL,9999,'selling',0,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(10,'科学画报',6,'月刊','上海科学技术出版社',15.00,180.00,'每月一期',NULL,'科普类杂志',NULL,NULL,9999,'selling',0,0,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(11,'环球时报',4,'日报','环球时报社',1.80,NULL,'每日出版',NULL,NULL,NULL,NULL,5000,'selling',1,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(12,'参考消息',4,'日报','参考消息报社',1.00,NULL,'每日出版',NULL,NULL,NULL,NULL,8000,'selling',1,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(13,'第一财经日报',4,'日报','第一财经报社',2.00,NULL,'每日出版',NULL,NULL,NULL,NULL,3000,'selling',0,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(14,'人物',6,'月刊','人民出版社',16.00,NULL,'每月一期',NULL,NULL,NULL,NULL,2000,'selling',1,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(15,'看电影',6,'月刊','看电影杂志社',18.00,NULL,'每月一期',NULL,NULL,NULL,NULL,1500,'selling',0,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(16,'时尚先生',8,'季刊','时尚传媒集团',30.00,NULL,'每季一期',NULL,NULL,NULL,NULL,500,'presale',1,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(17,'电脑报',5,'周刊','电脑报社',6.00,NULL,'每周一期',NULL,NULL,NULL,NULL,200,'soon_off',0,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(18,'故事会',6,'月刊','上海文艺出版社',6.00,NULL,'每月一期',NULL,NULL,NULL,NULL,0,'stopped',0,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(19,'知音',6,'月刊','知音杂志社',8.00,NULL,'每月一期',NULL,NULL,NULL,NULL,0,'out_of_stock',0,0,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(20,'1',NULL,'日报','2',1.02,NULL,'每日出版',NULL,'1212',NULL,NULL,9999,'selling',0,0,'2026-06-22 00:18:46','2026-06-22 00:18:46');
/*!40000 ALTER TABLE `newspaper` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notification`
--

DROP TABLE IF EXISTS `notification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notification` (
  `notif_id` int NOT NULL AUTO_INCREMENT COMMENT '通知编号',
  `user_id` int DEFAULT NULL COMMENT '用户编号(空则全体通知)',
  `notif_type` enum('system','order','delivery','after_sale','announcement') DEFAULT 'system' COMMENT '类型: system系统, order订单, delivery配送, after_sale售后, announcement公告',
  `title` varchar(200) NOT NULL COMMENT '标题',
  `content` text COMMENT '内容',
  `is_read` tinyint DEFAULT '0' COMMENT '是否已读: 0未读 1已读',
  `read_time` datetime DEFAULT NULL COMMENT '阅读时间',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notif_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_type` (`notif_type`),
  KEY `idx_read` (`is_read`),
  KEY `idx_create` (`create_time`),
  CONSTRAINT `notification_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='通知消息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notification`
--

LOCK TABLES `notification` WRITE;
/*!40000 ALTER TABLE `notification` DISABLE KEYS */;
INSERT INTO `notification` VALUES (1,NULL,'system','系统升级通知','系统将于本周六凌晨2:00-4:00进行升级维护',0,NULL,'2026-06-21 23:51:46'),(2,NULL,'system','系统升级通知','系统将于本周六凌晨进行维护升级',0,NULL,'2026-06-22 00:04:40'),(3,NULL,'order','订阅到期提醒','部分订阅即将到期，请及时续费',0,NULL,'2026-06-22 00:04:40');
/*!40000 ALTER TABLE `notification` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `operation_log`
--

DROP TABLE IF EXISTS `operation_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `operation_log` (
  `log_id` int NOT NULL AUTO_INCREMENT COMMENT '日志编号',
  `operator_id` int DEFAULT NULL COMMENT '操作员编号',
  `action` varchar(100) NOT NULL COMMENT '操作动作',
  `target` varchar(100) DEFAULT NULL COMMENT '操作对象',
  `details` varchar(500) DEFAULT NULL COMMENT '详细描述',
  `ip_address` varchar(50) DEFAULT NULL COMMENT 'IP地址',
  `log_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`log_id`),
  KEY `idx_operator` (`operator_id`),
  KEY `idx_action` (`action`),
  KEY `idx_time` (`log_time`),
  CONSTRAINT `operation_log_ibfk_1` FOREIGN KEY (`operator_id`) REFERENCES `operator` (`op_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=63 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='操作日志表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `operation_log`
--

LOCK TABLES `operation_log` WRITE;
/*!40000 ALTER TABLE `operation_log` DISABLE KEYS */;
INSERT INTO `operation_log` VALUES (1,1,'新增订阅','订阅','订阅编号#1, 报刊#1, 金额:540.00',NULL,'2026-06-21 23:51:46'),(2,1,'新增订阅','订阅','订阅编号#2, 报刊#6, 金额:240.00',NULL,'2026-06-21 23:51:46'),(3,1,'新增订阅','订阅','订阅编号#3, 报刊#3, 金额:108.00',NULL,'2026-06-21 23:51:46'),(4,2,'新增订阅','订阅','订阅编号#4, 报刊#1, 金额:540.00',NULL,'2026-06-21 23:51:46'),(5,2,'新增订阅','订阅','订阅编号#5, 报刊#5, 金额:800.00',NULL,'2026-06-21 23:51:46'),(6,1,'新增订阅','订阅','订阅编号#6, 报刊#4, 金额:576.00',NULL,'2026-06-21 23:51:46'),(7,2,'新增订阅','订阅','订阅编号#7, 报刊#8, 金额:360.00',NULL,'2026-06-21 23:51:46'),(8,1,'新增订阅','订阅','订阅编号#8, 报刊#2, 金额:324.00',NULL,'2026-06-21 23:51:46'),(9,2,'新增订阅','订阅','订阅编号#9, 报刊#7, 金额:72.00',NULL,'2026-06-21 23:51:46'),(10,1,'系统初始化','数据库','初始化系统数据(增强版)',NULL,'2026-06-21 23:51:46'),(11,2,'登录','系统','用户登录',NULL,'2026-06-21 23:51:52'),(12,2,'登录','系统','用户登录',NULL,'2026-06-21 23:52:09'),(13,2,'登录','系统','用户登录',NULL,'2026-06-21 23:52:17'),(14,2,'登录','系统','用户登录',NULL,'2026-06-21 23:53:05'),(15,1,'登录','系统','用户登录',NULL,'2026-06-21 23:54:03'),(16,2,'登录','系统','用户登录',NULL,'2026-06-21 23:54:03'),(17,3,'登录','系统','用户登录',NULL,'2026-06-21 23:54:03'),(18,4,'登录','系统','用户登录',NULL,'2026-06-21 23:54:03'),(19,2,'登录','系统','用户登录',NULL,'2026-06-21 23:54:50'),(20,2,'登录','系统','用户登录',NULL,'2026-06-21 23:55:03'),(21,2,'登录','系统','用户登录',NULL,'2026-06-21 23:58:41'),(22,NULL,'日结统计','系统','日期:2026-06-21 自动完成日结统计',NULL,'2026-06-21 23:59:00'),(23,2,'登录','系统','用户登录',NULL,'2026-06-21 23:59:10'),(24,2,'登录','系统','用户登录',NULL,'2026-06-21 23:59:13'),(25,2,'登录','系统','用户登录',NULL,'2026-06-21 23:59:56'),(26,2,'登录','系统','用户登录',NULL,'2026-06-22 00:00:45'),(27,2,'登录','系统','用户登录',NULL,'2026-06-22 00:02:31'),(28,2,'新增订阅','订阅','订阅编号#10, 报刊#1, 金额:270.00',NULL,'2026-06-22 00:02:31'),(29,2,'订阅','订阅管理','新增订阅 #10',NULL,'2026-06-22 00:02:31'),(30,2,'登录','系统','用户登录',NULL,'2026-06-22 00:02:53'),(31,2,'登录','系统','用户登录',NULL,'2026-06-22 00:04:17'),(32,1,'新增订阅','订阅','订阅编号#11, 报刊#2, 金额:432.00',NULL,'2026-06-22 00:04:40'),(33,2,'新增订阅','订阅','订阅编号#12, 报刊#4, 金额:288.00',NULL,'2026-06-22 00:04:40'),(34,1,'新增订阅','订阅','订阅编号#13, 报刊#5, 金额:960.00',NULL,'2026-06-22 00:04:40'),(35,1,'新增订阅','订阅','订阅编号#14, 报刊#8, 金额:180.00',NULL,'2026-06-22 00:04:40'),(36,2,'新增订阅','订阅','订阅编号#15, 报刊#3, 金额:162.00',NULL,'2026-06-22 00:04:40'),(37,1,'新增订阅','订阅','订阅编号#16, 报刊#9, 金额:175.00',NULL,'2026-06-22 00:04:40'),(38,1,'新增订阅','订阅','订阅编号#17, 报刊#10, 金额:90.00',NULL,'2026-06-22 00:04:40'),(39,2,'新增订阅','订阅','订阅编号#18, 报刊#6, 金额:120.00',NULL,'2026-06-22 00:04:40'),(40,1,'新增订阅','订阅','订阅编号#19, 报刊#7, 金额:144.00',NULL,'2026-06-22 00:04:40'),(41,1,'新增订阅','订阅','订阅编号#20, 报刊#1, 金额:135.00',NULL,'2026-06-22 00:04:40'),(42,2,'登录','系统','用户登录',NULL,'2026-06-22 00:04:58'),(43,2,'登录','系统','用户登录',NULL,'2026-06-22 00:05:05'),(44,2,'登录','系统','用户登录',NULL,'2026-06-22 00:05:43'),(45,2,'登录','系统','用户登录',NULL,'2026-06-22 00:06:13'),(46,2,'登录','系统','用户登录',NULL,'2026-06-22 00:08:00'),(47,1,'新增订阅','订阅','订阅编号#21, 报刊#11, 金额:648.00',NULL,'2026-06-22 00:08:33'),(48,2,'新增订阅','订阅','订阅编号#22, 报刊#12, 金额:720.00',NULL,'2026-06-22 00:08:33'),(49,1,'新增订阅','订阅','订阅编号#23, 报刊#14, 金额:96.00',NULL,'2026-06-22 00:08:33'),(50,1,'新增订阅','订阅','订阅编号#24, 报刊#11, 金额:324.00',NULL,'2026-06-22 00:08:33'),(51,2,'新增订阅','订阅','订阅编号#25, 报刊#13, 金额:360.00',NULL,'2026-06-22 00:08:33'),(52,1,'新增订阅','订阅','订阅编号#26, 报刊#15, 金额:216.00',NULL,'2026-06-22 00:08:33'),(53,1,'新增订阅','订阅','订阅编号#27, 报刊#12, 金额:90.00',NULL,'2026-06-22 00:08:33'),(54,2,'登录','系统','用户登录',NULL,'2026-06-22 00:08:51'),(55,2,'登录','系统','用户登录',NULL,'2026-06-22 00:08:57'),(56,2,'登录','系统','用户登录',NULL,'2026-06-22 00:18:16'),(57,2,'新增报刊','报刊管理','新增报刊: 1',NULL,'2026-06-22 00:18:46'),(58,2,'登录','系统','用户登录',NULL,'2026-06-22 00:22:45'),(59,2,'登录','系统','用户登录',NULL,'2026-06-22 00:24:27'),(60,2,'登录','系统','用户登录',NULL,'2026-06-22 00:25:16'),(61,2,'登录','系统','用户登录',NULL,'2026-06-22 00:27:16'),(62,2,'登录','系统','用户登录',NULL,'2026-06-22 00:29:42');
/*!40000 ALTER TABLE `operation_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `operator`
--

DROP TABLE IF EXISTS `operator`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `operator` (
  `op_id` int NOT NULL AUTO_INCREMENT COMMENT '操作员编号',
  `op_name` varchar(30) NOT NULL COMMENT '操作员姓名',
  `password` varchar(64) NOT NULL COMMENT '登录密码(SHA-256)',
  `role` enum('super_admin','admin','operator','auditor','delivery') DEFAULT 'operator' COMMENT '角色: super_admin超级管理员, admin管理员, operator操作员, auditor审核员, delivery配送员',
  `phone` varchar(20) DEFAULT NULL COMMENT '联系电话',
  `email` varchar(50) DEFAULT NULL COMMENT '电子邮箱',
  `status` tinyint DEFAULT '1' COMMENT '状态: 1启用 0禁用',
  `login_attempts` tinyint DEFAULT '0' COMMENT '登录失败次数',
  `last_login` datetime DEFAULT NULL COMMENT '最后登录时间',
  `last_ip` varchar(50) DEFAULT NULL COMMENT '最后登录IP',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`op_id`),
  UNIQUE KEY `idx_op_name` (`op_name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='操作员表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `operator`
--

LOCK TABLES `operator` WRITE;
/*!40000 ALTER TABLE `operator` DISABLE KEYS */;
INSERT INTO `operator` VALUES (1,'超级管理员','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','super_admin',NULL,NULL,1,0,'2026-06-21 23:54:03',NULL,'2026-06-21 23:51:46','2026-06-21 23:54:03'),(2,'系统管理员','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','admin',NULL,NULL,1,0,'2026-06-22 00:29:42',NULL,'2026-06-21 23:51:46','2026-06-22 00:29:42'),(3,'操作员01','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','operator',NULL,NULL,1,0,'2026-06-21 23:54:03',NULL,'2026-06-21 23:51:46','2026-06-21 23:54:03'),(4,'审核员01','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','auditor',NULL,NULL,1,0,'2026-06-21 23:54:03',NULL,'2026-06-21 23:51:46','2026-06-21 23:54:03');
/*!40000 ALTER TABLE `operator` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_operator_before_delete` BEFORE DELETE ON `operator` FOR EACH ROW BEGIN
    INSERT INTO operation_log (operator_id, action, target, details)
    VALUES (OLD.op_id, '删除操作员', '操作员',
            CONCAT('删除操作员: ', OLD.op_name));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `payment_record`
--

DROP TABLE IF EXISTS `payment_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment_record` (
  `pay_id` int NOT NULL AUTO_INCREMENT COMMENT '支付编号',
  `order_no` varchar(32) NOT NULL COMMENT '订单编号',
  `sub_id` int NOT NULL COMMENT '订阅编号',
  `user_id` int DEFAULT NULL COMMENT '用户编号',
  `amount` decimal(10,2) NOT NULL COMMENT '支付金额',
  `pay_method` enum('wechat','alipay','bank_transfer','balance') DEFAULT 'wechat' COMMENT '支付方式',
  `pay_status` enum('pending','success','failed','timeout','refunded') DEFAULT 'pending' COMMENT '支付状态',
  `trade_no` varchar(64) DEFAULT NULL COMMENT '第三方交易号',
  `receipt_url` varchar(200) DEFAULT NULL COMMENT '电子票据URL',
  `invoice_no` varchar(50) DEFAULT NULL COMMENT '发票号码',
  `pay_time` datetime DEFAULT NULL COMMENT '支付时间',
  `refund_time` datetime DEFAULT NULL COMMENT '退款时间',
  `refund_amount` decimal(10,2) DEFAULT '0.00' COMMENT '退款金额',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`pay_id`),
  KEY `sub_id` (`sub_id`),
  KEY `user_id` (`user_id`),
  KEY `idx_order_no` (`order_no`),
  KEY `idx_pay_status` (`pay_status`),
  KEY `idx_trade_no` (`trade_no`),
  CONSTRAINT `payment_record_ibfk_1` FOREIGN KEY (`sub_id`) REFERENCES `subscription` (`sub_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `payment_record_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='支付记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment_record`
--

LOCK TABLES `payment_record` WRITE;
/*!40000 ALTER TABLE `payment_record` DISABLE KEYS */;
INSERT INTO `payment_record` VALUES (1,'SUB20260110000010',10,NULL,432.00,'wechat','success',NULL,NULL,NULL,'2026-01-10 09:35:00',NULL,0.00,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(2,'SUB20260215000011',11,NULL,288.00,'alipay','success',NULL,NULL,NULL,'2026-02-15 14:25:00',NULL,0.00,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(3,'SUB20260401000013',13,NULL,180.00,'wechat','success',NULL,NULL,NULL,'2026-04-01 08:20:00',NULL,0.00,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(4,'SUB20260901000018',18,NULL,144.00,'bank_transfer','success',NULL,NULL,NULL,'2026-09-01 10:35:00',NULL,0.00,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(5,'SUB20261101000020',20,NULL,648.00,'wechat','success',NULL,NULL,NULL,'2026-01-05 08:05:00',NULL,0.00,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(6,'SUB20261201000021',21,NULL,720.00,'alipay','success',NULL,NULL,NULL,'2026-03-01 09:05:00',NULL,0.00,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(7,'SUB20261401000023',23,NULL,324.00,'balance','success',NULL,NULL,NULL,'2026-07-01 11:05:00',NULL,0.00,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(8,'SUB20261501000024',24,NULL,360.00,'wechat','success',NULL,NULL,NULL,'2026-08-01 14:05:00',NULL,0.00,'2026-06-22 00:08:33','2026-06-22 00:08:33'),(9,'SUB20261601000025',25,NULL,216.00,'alipay','success',NULL,NULL,NULL,'2026-09-01 15:05:00',NULL,0.00,'2026-06-22 00:08:33','2026-06-22 00:08:33');
/*!40000 ALTER TABLE `payment_record` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_payment_after_insert` AFTER INSERT ON `payment_record` FOR EACH ROW BEGIN
    IF NEW.pay_status = 'success' THEN
        UPDATE subscription 
        SET status = 'active', pay_time = NEW.pay_time
        WHERE sub_id = NEW.sub_id AND status = 'pending_pay';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `permission`
--

DROP TABLE IF EXISTS `permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permission` (
  `perm_id` int NOT NULL AUTO_INCREMENT COMMENT '权限编号',
  `perm_name` varchar(50) NOT NULL COMMENT '权限名称',
  `perm_key` varchar(100) NOT NULL COMMENT '权限标识符(如: subscriber:add)',
  `parent_id` int DEFAULT NULL COMMENT '父权限编号',
  `perm_type` enum('menu','button','api') DEFAULT 'button' COMMENT '权限类型: menu菜单, button按钮, api接口',
  `sort_order` int DEFAULT '0' COMMENT '排序',
  `status` tinyint DEFAULT '1' COMMENT '状态: 1启用 0禁用',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`perm_id`),
  UNIQUE KEY `perm_key` (`perm_key`),
  KEY `idx_perm_key` (`perm_key`),
  KEY `idx_parent` (`parent_id`),
  CONSTRAINT `permission_ibfk_1` FOREIGN KEY (`parent_id`) REFERENCES `permission` (`perm_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='权限表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permission`
--

LOCK TABLES `permission` WRITE;
/*!40000 ALTER TABLE `permission` DISABLE KEYS */;
/*!40000 ALTER TABLE `permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permission`
--

DROP TABLE IF EXISTS `role_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permission` (
  `rp_id` int NOT NULL AUTO_INCREMENT,
  `role` varchar(30) NOT NULL COMMENT '角色标识',
  `perm_id` int NOT NULL COMMENT '权限编号',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`rp_id`),
  UNIQUE KEY `idx_role_perm` (`role`,`perm_id`),
  KEY `perm_id` (`perm_id`),
  CONSTRAINT `role_permission_ibfk_1` FOREIGN KEY (`perm_id`) REFERENCES `permission` (`perm_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色权限关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permission`
--

LOCK TABLES `role_permission` WRITE;
/*!40000 ALTER TABLE `role_permission` DISABLE KEYS */;
/*!40000 ALTER TABLE `role_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriber`
--

DROP TABLE IF EXISTS `subscriber`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriber` (
  `sub_id` int NOT NULL AUTO_INCREMENT COMMENT '人员编号',
  `sub_name` varchar(30) NOT NULL COMMENT '人员姓名',
  `gender` enum('男','女') DEFAULT '男' COMMENT '性别',
  `phone` varchar(20) DEFAULT NULL COMMENT '联系电话',
  `email` varchar(50) DEFAULT NULL COMMENT '电子邮箱',
  `dept_id` int DEFAULT NULL COMMENT '所属部门编号',
  `address` varchar(200) DEFAULT NULL COMMENT '收货地址',
  `avatar` varchar(200) DEFAULT NULL COMMENT '头像URL',
  `id_card` varchar(18) DEFAULT NULL COMMENT '身份证号',
  `real_name` tinyint DEFAULT '0' COMMENT '实名认证: 0未认证 1已认证',
  `status` tinyint DEFAULT '1' COMMENT '状态: 1正常 0注销 2冻结',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`sub_id`),
  KEY `idx_sub_name` (`sub_name`),
  KEY `idx_phone` (`phone`),
  KEY `idx_dept_id` (`dept_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `subscriber_ibfk_1` FOREIGN KEY (`dept_id`) REFERENCES `department` (`dept_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='订阅人员表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriber`
--

LOCK TABLES `subscriber` WRITE;
/*!40000 ALTER TABLE `subscriber` DISABLE KEYS */;
INSERT INTO `subscriber` VALUES (1,'张三','男','13800138001','zhangsan@company.com',1,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(2,'李四','女','13800138002','lisi@company.com',2,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(3,'王五','男','13800138003','wangwu@company.com',1,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(4,'赵六','女','13800138004','zhaoliu@company.com',3,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(5,'钱七','男','13800138005','qianqi@company.com',4,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(6,'孙八','女','13800138006','sunba@company.com',5,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(7,'周九','男','13800138007','zhoujiu@company.com',2,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(8,'吴十','女','13800138008','wushi@company.com',3,NULL,NULL,NULL,0,1,'2026-06-21 23:51:46','2026-06-21 23:51:46'),(9,'陈小明','男','13900139010','chenxm@company.com',1,'北京市朝阳区建国路88号',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(10,'林小红','女','13900139011','linxh@company.com',2,'北京市海淀区中关村大街1号',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(11,'黄大伟','男','13900139012','huangdw@company.com',3,'北京市东城区王府井大街200号',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(12,'刘美丽','女','13900139013','liuml@company.com',5,'北京市西城区金融街10号',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(13,'杨光明','男','13900139014','yanggm@company.com',4,'北京市朝阳区望京SOHO',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(14,'周晓燕','女','13900139015','zhouxy@company.com',1,'北京市海淀区五道口清华科技园',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(15,'马建华','男','13900139016','majh@company.com',2,'北京市朝阳区国贸CBD',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40'),(16,'吴敏华','女','13900139017','wmh@company.com',3,'北京市丰台区丽泽商务区',NULL,NULL,0,1,'2026-06-22 00:04:40','2026-06-22 00:04:40');
/*!40000 ALTER TABLE `subscriber` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscriber_after_status_update` AFTER UPDATE ON `subscriber` FOR EACH ROW BEGIN
    IF OLD.status <> NEW.status AND NEW.status = 0 THEN
        UPDATE subscription SET status = 'cancelled', notes = '订阅人员注销自动取消'
        WHERE subscriber_id = NEW.sub_id AND status IN ('active','paid');
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscriber_before_delete` BEFORE DELETE ON `subscriber` FOR EACH ROW BEGIN
    DECLARE sub_count INT;
    SELECT COUNT(*) INTO sub_count FROM subscription 
    WHERE subscriber_id = OLD.sub_id AND status IN ('active','paid');
    IF sub_count > 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = '无法删除: 该订阅人员有有效的订阅记录';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `subscription`
--

DROP TABLE IF EXISTS `subscription`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscription` (
  `sub_id` int NOT NULL AUTO_INCREMENT COMMENT '订阅编号',
  `subscriber_id` int NOT NULL COMMENT '订阅人员编号',
  `user_id` int DEFAULT NULL COMMENT '前台用户编号',
  `paper_id` int NOT NULL COMMENT '报刊编号',
  `quantity` int NOT NULL DEFAULT '1' COMMENT '订阅份数',
  `start_date` date NOT NULL COMMENT '订阅开始日期',
  `end_date` date NOT NULL COMMENT '订阅结束日期',
  `months` int NOT NULL COMMENT '订阅月数',
  `unit_price` decimal(10,2) NOT NULL COMMENT '订阅时单价',
  `total_amount` decimal(10,2) NOT NULL COMMENT '总金额',
  `discount` decimal(10,2) DEFAULT '0.00' COMMENT '优惠金额',
  `actual_amount` decimal(10,2) DEFAULT NULL COMMENT '实付金额',
  `operator_id` int DEFAULT NULL COMMENT '操作员编号',
  `order_no` varchar(32) DEFAULT NULL COMMENT '订单编号',
  `delivery_method` enum('mail','self_pick','express') DEFAULT 'mail' COMMENT '配送方式',
  `delivery_address` varchar(200) DEFAULT NULL COMMENT '配送地址',
  `status` enum('pending_pay','paid','active','expired','cancelled','refunding','refunded') DEFAULT 'active' COMMENT '状态: pending_pay待支付, paid已支付, active有效, expired已过期, cancelled已取消, refunding退款中, refunded已退款',
  `notes` varchar(500) DEFAULT NULL COMMENT '备注',
  `sub_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '订阅时间',
  `pay_time` datetime DEFAULT NULL COMMENT '支付时间',
  `expire_time` datetime DEFAULT NULL COMMENT '过期自动取消时间',
  `version` int DEFAULT '1' COMMENT '乐观锁版本号',
  PRIMARY KEY (`sub_id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_subscriber` (`subscriber_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_paper` (`paper_id`),
  KEY `idx_operator` (`operator_id`),
  KEY `idx_status` (`status`),
  KEY `idx_order_no` (`order_no`),
  KEY `idx_sub_time` (`sub_time`),
  KEY `idx_expire` (`expire_time`),
  CONSTRAINT `subscription_ibfk_1` FOREIGN KEY (`subscriber_id`) REFERENCES `subscriber` (`sub_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `subscription_ibfk_2` FOREIGN KEY (`paper_id`) REFERENCES `newspaper` (`paper_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `subscription_ibfk_3` FOREIGN KEY (`operator_id`) REFERENCES `operator` (`op_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `subscription_ibfk_4` FOREIGN KEY (`user_id`) REFERENCES `user_account` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='订阅记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscription`
--

LOCK TABLES `subscription` WRITE;
/*!40000 ALTER TABLE `subscription` DISABLE KEYS */;
INSERT INTO `subscription` VALUES (1,1,NULL,1,1,'2026-01-01','2026-12-31',12,1.50,540.00,0.00,540.00,1,'SUB202601010000001','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(2,1,NULL,6,1,'2026-01-01','2026-12-31',12,5.00,240.00,0.00,240.00,1,'SUB202601010000002','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(3,2,NULL,3,2,'2026-01-01','2026-06-30',6,9.00,108.00,0.00,108.00,1,'SUB202601010000003','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(4,3,NULL,1,1,'2026-01-01','2026-12-31',12,1.50,540.00,0.00,540.00,2,'SUB202601020000004','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(5,4,NULL,5,1,'2026-03-01','2026-12-31',10,20.00,800.00,0.00,800.00,2,'SUB202601030000005','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(6,5,NULL,4,1,'2026-01-01','2026-12-31',12,12.00,576.00,0.00,576.00,1,'SUB202601040000006','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(7,6,NULL,8,1,'2026-01-01','2026-12-31',12,30.00,360.00,0.00,360.00,2,'SUB202601050000007','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(8,7,NULL,2,1,'2026-04-01','2026-12-31',9,1.20,324.00,0.00,324.00,1,'SUB202601060000008','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(9,8,NULL,7,1,'2026-01-01','2026-06-30',6,3.00,72.00,0.00,72.00,2,'SUB202601070000009','mail',NULL,'active',NULL,'2026-06-21 23:51:46',NULL,NULL,1),(10,1,NULL,1,1,'2026-07-01','2026-12-31',6,1.50,270.00,0.00,NULL,2,NULL,'mail',NULL,'active','','2026-06-22 00:02:31',NULL,NULL,1),(11,9,NULL,2,1,'2026-01-01','2026-12-31',12,1.20,432.00,0.00,432.00,1,'SUB20260110000010','mail',NULL,'active',NULL,'2026-01-10 09:30:00',NULL,NULL,1),(12,10,NULL,4,1,'2026-03-01','2026-08-31',6,12.00,288.00,0.00,288.00,2,'SUB20260215000011','mail',NULL,'active',NULL,'2026-02-15 14:20:00',NULL,NULL,1),(13,11,NULL,5,2,'2026-01-01','2026-06-30',6,20.00,960.00,0.00,960.00,1,'SUB20260301000012','mail',NULL,'expired',NULL,'2026-03-01 10:00:00',NULL,NULL,1),(14,1,NULL,8,1,'2026-04-01','2026-09-30',6,30.00,180.00,0.00,180.00,1,'SUB20260401000013','mail',NULL,'active',NULL,'2026-04-01 08:15:00',NULL,NULL,1),(15,3,NULL,3,3,'2026-05-01','2026-10-31',6,9.00,162.00,0.00,162.00,2,'SUB20260501000014','mail',NULL,'active',NULL,'2026-05-01 11:30:00',NULL,NULL,1),(16,12,NULL,9,1,'2026-06-01','2026-12-31',7,25.00,175.00,0.00,175.00,1,'SUB20260601000015','mail',NULL,'pending_pay',NULL,'2026-06-01 16:45:00',NULL,NULL,1),(17,13,NULL,10,1,'2026-07-01','2026-12-31',6,15.00,90.00,0.00,90.00,1,'SUB20260701000016','mail',NULL,'active',NULL,'2026-07-01 09:00:00',NULL,NULL,1),(18,14,NULL,6,2,'2026-08-01','2027-01-31',6,5.00,120.00,0.00,120.00,2,'SUB20260801000017','mail',NULL,'cancelled',NULL,'2026-08-01 13:20:00',NULL,NULL,1),(19,15,NULL,7,1,'2026-09-01','2027-08-31',12,3.00,144.00,0.00,144.00,1,'SUB20260901000018','mail',NULL,'paid',NULL,'2026-09-01 10:30:00',NULL,NULL,1),(20,16,NULL,1,1,'2026-10-01','2026-12-31',3,1.50,135.00,0.00,135.00,1,'SUB20261001000019','mail',NULL,'active',NULL,'2026-10-01 15:00:00',NULL,NULL,1),(21,9,NULL,11,1,'2026-01-01','2026-12-31',12,1.80,648.00,0.00,648.00,1,'SUB20261101000020','mail',NULL,'active',NULL,'2026-01-05 08:00:00',NULL,NULL,1),(22,10,NULL,12,2,'2026-03-01','2027-02-28',12,1.00,720.00,0.00,720.00,2,'SUB20261201000021','mail',NULL,'active',NULL,'2026-03-01 09:00:00',NULL,NULL,1),(23,11,NULL,14,1,'2026-06-01','2026-11-30',6,16.00,96.00,0.00,96.00,1,'SUB20261301000022','mail',NULL,'expired',NULL,'2026-06-01 10:00:00',NULL,NULL,1),(24,2,NULL,11,1,'2026-07-01','2026-12-31',6,1.80,324.00,0.00,324.00,1,'SUB20261401000023','mail',NULL,'active',NULL,'2026-07-01 11:00:00',NULL,NULL,1),(25,5,NULL,13,1,'2026-08-01','2027-01-31',6,2.00,360.00,0.00,360.00,2,'SUB20261501000024','mail',NULL,'active',NULL,'2026-08-01 14:00:00',NULL,NULL,1),(26,7,NULL,15,1,'2026-09-01','2027-08-31',12,18.00,216.00,0.00,216.00,1,'SUB20261601000025','mail',NULL,'active',NULL,'2026-09-01 15:00:00',NULL,NULL,1),(27,4,NULL,12,1,'2026-10-01','2026-12-31',3,1.00,90.00,0.00,90.00,1,'SUB20261701000026','mail',NULL,'active',NULL,'2026-10-01 16:00:00',NULL,NULL,1);
/*!40000 ALTER TABLE `subscription` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscription_after_insert` AFTER INSERT ON `subscription` FOR EACH ROW BEGIN
    INSERT INTO operation_log (operator_id, action, target, details)
    VALUES (NEW.operator_id, '新增订阅', '订阅',
            CONCAT('订阅编号#', NEW.sub_id, ', 报刊#', NEW.paper_id, ', 金额:', NEW.total_amount));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscription_after_update` AFTER UPDATE ON `subscription` FOR EACH ROW BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO operation_log (operator_id, action, target, details)
        VALUES (NEW.operator_id, '状态变更', '订阅',
                CONCAT('订阅#', NEW.sub_id, ' 状态从 ', OLD.status, ' 变为 ', NEW.status));
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `system_config`
--

DROP TABLE IF EXISTS `system_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `system_config` (
  `config_id` int NOT NULL AUTO_INCREMENT,
  `config_key` varchar(100) NOT NULL COMMENT '配置键',
  `config_value` text COMMENT '配置值',
  `config_desc` varchar(200) DEFAULT NULL COMMENT '配置说明',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`config_id`),
  UNIQUE KEY `config_key` (`config_key`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='系统配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `system_config`
--

LOCK TABLES `system_config` WRITE;
/*!40000 ALTER TABLE `system_config` DISABLE KEYS */;
INSERT INTO `system_config` VALUES (1,'site_name','报刊订阅管理系统','网站名称','2026-06-21 23:51:46','2026-06-21 23:51:46'),(2,'site_logo','/images/logo.png','网站LOGO','2026-06-21 23:51:46','2026-06-21 23:51:46'),(3,'order_timeout_minutes','60','订单超时时间(分钟)','2026-06-21 23:51:46','2026-06-21 23:51:46'),(4,'auto_backup_enabled','true','是否启用自动备份','2026-06-21 23:51:46','2026-06-21 23:51:46'),(5,'auto_backup_dir','backup','自动备份目录','2026-06-21 23:51:46','2026-06-21 23:51:46'),(6,'max_login_attempts','5','最大登录失败次数','2026-06-21 23:51:46','2026-06-21 23:51:46'),(7,'refund_rule','按比例退费: 退费金额=总金额×(剩余月数/总月数)','退费规则说明','2026-06-21 23:51:46','2026-06-21 23:51:46'),(8,'delivery_fee','0','配送费','2026-06-21 23:51:46','2026-06-21 23:51:46');
/*!40000 ALTER TABLE `system_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_account`
--

DROP TABLE IF EXISTS `user_account`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_account` (
  `user_id` int NOT NULL AUTO_INCREMENT COMMENT '用户编号',
  `username` varchar(30) NOT NULL COMMENT '用户名',
  `password` varchar(64) NOT NULL COMMENT '登录密码(SHA-256)',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(50) DEFAULT NULL COMMENT '电子邮箱',
  `sub_id` int DEFAULT NULL COMMENT '关联订阅人员编号',
  `avatar` varchar(200) DEFAULT NULL COMMENT '头像',
  `status` enum('normal','frozen','cancelled') DEFAULT 'normal' COMMENT '账号状态: normal正常 frozen冻结 cancelled注销',
  `real_name_status` enum('unverified','pending','verified','rejected') DEFAULT 'unverified' COMMENT '实名认证状态',
  `login_attempts` tinyint DEFAULT '0' COMMENT '登录失败次数',
  `last_login` datetime DEFAULT NULL COMMENT '最后登录时间',
  `last_ip` varchar(50) DEFAULT NULL COMMENT '最后登录IP',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `username` (`username`),
  KEY `sub_id` (`sub_id`),
  KEY `idx_phone` (`phone`),
  KEY `idx_email` (`email`),
  KEY `idx_status` (`status`),
  CONSTRAINT `user_account_ibfk_1` FOREIGN KEY (`sub_id`) REFERENCES `subscriber` (`sub_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户账号表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_account`
--

LOCK TABLES `user_account` WRITE;
/*!40000 ALTER TABLE `user_account` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_account` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_user_after_insert` AFTER INSERT ON `user_account` FOR EACH ROW BEGIN
    INSERT INTO notification (user_id, notif_type, title, content)
    VALUES (NEW.user_id, 'system', '欢迎注册',
            CONCAT('欢迎 ', NEW.username, ' 注册报刊订阅系统！请完善个人资料。'));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `v_dept_stats`
--

DROP TABLE IF EXISTS `v_dept_stats`;
/*!50001 DROP VIEW IF EXISTS `v_dept_stats`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_dept_stats` AS SELECT 
 1 AS `dept_id`,
 1 AS `dept_name`,
 1 AS `subscriber_count`,
 1 AS `sub_count`,
 1 AS `total_spent`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_monthly_revenue`
--

DROP TABLE IF EXISTS `v_monthly_revenue`;
/*!50001 DROP VIEW IF EXISTS `v_monthly_revenue`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_monthly_revenue` AS SELECT 
 1 AS `month`,
 1 AS `order_count`,
 1 AS `total_revenue`,
 1 AS `avg_amount`,
 1 AS `total_copies`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_newspaper_ranking`
--

DROP TABLE IF EXISTS `v_newspaper_ranking`;
/*!50001 DROP VIEW IF EXISTS `v_newspaper_ranking`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_newspaper_ranking` AS SELECT 
 1 AS `paper_id`,
 1 AS `paper_name`,
 1 AS `category`,
 1 AS `sub_count`,
 1 AS `total_quantity`,
 1 AS `total_revenue`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_subscription_detail`
--

DROP TABLE IF EXISTS `v_subscription_detail`;
/*!50001 DROP VIEW IF EXISTS `v_subscription_detail`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_subscription_detail` AS SELECT 
 1 AS `sub_id`,
 1 AS `order_no`,
 1 AS `subscriber_id`,
 1 AS `sub_name`,
 1 AS `phone`,
 1 AS `email`,
 1 AS `dept_name`,
 1 AS `paper_id`,
 1 AS `paper_name`,
 1 AS `category`,
 1 AS `price`,
 1 AS `quantity`,
 1 AS `start_date`,
 1 AS `end_date`,
 1 AS `months`,
 1 AS `unit_price`,
 1 AS `total_amount`,
 1 AS `discount`,
 1 AS `actual_amount`,
 1 AS `status`,
 1 AS `sub_time`,
 1 AS `pay_time`,
 1 AS `delivery_method`,
 1 AS `operator_name`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `verification_code`
--

DROP TABLE IF EXISTS `verification_code`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `verification_code` (
  `vcode_id` int NOT NULL AUTO_INCREMENT,
  `target` varchar(50) NOT NULL COMMENT '手机号或邮箱',
  `code` varchar(6) NOT NULL COMMENT '验证码',
  `type` enum('register','login','reset_pwd','bind_phone','bind_email') DEFAULT 'register' COMMENT '验证码类型',
  `status` tinyint DEFAULT '0' COMMENT '状态: 0未使用 1已使用 2已过期',
  `expire_time` datetime NOT NULL COMMENT '过期时间',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`vcode_id`),
  KEY `idx_target` (`target`,`type`),
  KEY `idx_expire` (`expire_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='验证码表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `verification_code`
--

LOCK TABLES `verification_code` WRITE;
/*!40000 ALTER TABLE `verification_code` DISABLE KEYS */;
/*!40000 ALTER TABLE `verification_code` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Final view structure for view `v_dept_stats`
--

/*!50001 DROP VIEW IF EXISTS `v_dept_stats`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_dept_stats` AS select `d`.`dept_id` AS `dept_id`,`d`.`dept_name` AS `dept_name`,count(distinct `s`.`sub_id`) AS `subscriber_count`,count(`sub`.`sub_id`) AS `sub_count`,coalesce(sum(`sub`.`total_amount`),0) AS `total_spent` from ((`department` `d` left join `subscriber` `s` on((`d`.`dept_id` = `s`.`dept_id`))) left join `subscription` `sub` on(((`s`.`sub_id` = `sub`.`subscriber_id`) and (`sub`.`status` in ('active','paid','expired'))))) group by `d`.`dept_id`,`d`.`dept_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_monthly_revenue`
--

/*!50001 DROP VIEW IF EXISTS `v_monthly_revenue`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_monthly_revenue` AS select date_format(`subscription`.`sub_time`,'%Y-%m') AS `month`,count(0) AS `order_count`,sum(`subscription`.`total_amount`) AS `total_revenue`,avg(`subscription`.`total_amount`) AS `avg_amount`,sum(`subscription`.`quantity`) AS `total_copies` from `subscription` where (`subscription`.`status` <> 'cancelled') group by date_format(`subscription`.`sub_time`,'%Y-%m') order by `month` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_newspaper_ranking`
--

/*!50001 DROP VIEW IF EXISTS `v_newspaper_ranking`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_newspaper_ranking` AS select `n`.`paper_id` AS `paper_id`,`n`.`paper_name` AS `paper_name`,`n`.`category` AS `category`,count(`sub`.`sub_id`) AS `sub_count`,sum(`sub`.`quantity`) AS `total_quantity`,sum(`sub`.`total_amount`) AS `total_revenue` from (`newspaper` `n` left join `subscription` `sub` on(((`n`.`paper_id` = `sub`.`paper_id`) and (`sub`.`status` in ('active','paid','expired'))))) group by `n`.`paper_id`,`n`.`paper_name`,`n`.`category` order by `total_revenue` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_subscription_detail`
--

/*!50001 DROP VIEW IF EXISTS `v_subscription_detail`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_subscription_detail` AS select `sub`.`sub_id` AS `sub_id`,`sub`.`order_no` AS `order_no`,`sub`.`subscriber_id` AS `subscriber_id`,`s`.`sub_name` AS `sub_name`,`s`.`phone` AS `phone`,`s`.`email` AS `email`,`d`.`dept_name` AS `dept_name`,`sub`.`paper_id` AS `paper_id`,`n`.`paper_name` AS `paper_name`,`n`.`category` AS `category`,`n`.`price` AS `price`,`sub`.`quantity` AS `quantity`,`sub`.`start_date` AS `start_date`,`sub`.`end_date` AS `end_date`,`sub`.`months` AS `months`,`sub`.`unit_price` AS `unit_price`,`sub`.`total_amount` AS `total_amount`,`sub`.`discount` AS `discount`,`sub`.`actual_amount` AS `actual_amount`,`sub`.`status` AS `status`,`sub`.`sub_time` AS `sub_time`,`sub`.`pay_time` AS `pay_time`,`sub`.`delivery_method` AS `delivery_method`,`o`.`op_name` AS `operator_name` from ((((`subscription` `sub` left join `subscriber` `s` on((`sub`.`subscriber_id` = `s`.`sub_id`))) left join `department` `d` on((`s`.`dept_id` = `d`.`dept_id`))) left join `newspaper` `n` on((`sub`.`paper_id` = `n`.`paper_id`))) left join `operator` `o` on((`sub`.`operator_id` = `o`.`op_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-06-22  0:30:14
