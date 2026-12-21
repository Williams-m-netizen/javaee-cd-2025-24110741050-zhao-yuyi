-- 企业办公用品采购与领用管理系统：MySQL8 初始化脚本
-- 用法：mysql -uroot -p < sql/init.sql

CREATE DATABASE IF NOT EXISTS office_supplies
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE office_supplies;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(256) NOT NULL,
  real_name VARCHAR(50) NOT NULL,
  email VARCHAR(120),
  department VARCHAR(50),
  phone VARCHAR(20),
  role VARCHAR(20) NOT NULL DEFAULT 'employee',
  is_active TINYINT(1) DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS supply_categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(200),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS supplies (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(50) NOT NULL UNIQUE,
  name VARCHAR(100) NOT NULL,
  category_id INT,
  specification VARCHAR(200),
  unit VARCHAR(20) DEFAULT '个',
  price DOUBLE DEFAULT 0,
  supplier VARCHAR(100),
  min_stock INT DEFAULT 10,
  current_stock INT DEFAULT 0,
  is_active TINYINT(1) DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_supply_category FOREIGN KEY (category_id) REFERENCES supply_categories(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS inventory_records (
  id INT AUTO_INCREMENT PRIMARY KEY,
  supply_id INT NOT NULL,
  type VARCHAR(20) NOT NULL,
  quantity INT NOT NULL,
  balance INT NOT NULL,
  reason VARCHAR(200),
  related_id INT,
  operator VARCHAR(50),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_record_supply FOREIGN KEY (supply_id) REFERENCES supplies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS purchase_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  request_no VARCHAR(50) NOT NULL UNIQUE,
  title VARCHAR(200) NOT NULL,
  requester_id INT NOT NULL,
  department VARCHAR(50),
  total_amount DOUBLE DEFAULT 0,
  urgency VARCHAR(20) DEFAULT 'normal',
  status VARCHAR(20) DEFAULT 'pending',
  remark TEXT,
  current_step INT DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_purchase_user FOREIGN KEY (requester_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS purchase_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  purchase_request_id INT NOT NULL,
  supply_id INT,
  item_name VARCHAR(100) NOT NULL,
  specification VARCHAR(200),
  quantity INT NOT NULL,
  unit_price DOUBLE DEFAULT 0,
  amount DOUBLE DEFAULT 0,
  remark VARCHAR(200),
  CONSTRAINT fk_item_purchase FOREIGN KEY (purchase_request_id) REFERENCES purchase_requests(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS requisitions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  requisition_no VARCHAR(50) NOT NULL UNIQUE,
  requester_id INT NOT NULL,
  department VARCHAR(50),
  purpose VARCHAR(200),
  total_items INT DEFAULT 0,
  status VARCHAR(20) DEFAULT 'pending',
  remark TEXT,
  current_step INT DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_requisition_user FOREIGN KEY (requester_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS requisition_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  requisition_id INT NOT NULL,
  supply_id INT,
  item_name VARCHAR(100) NOT NULL,
  quantity INT NOT NULL,
  unit VARCHAR(20) DEFAULT '个',
  remark VARCHAR(200),
  CONSTRAINT fk_item_requisition FOREIGN KEY (requisition_id) REFERENCES requisitions(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_records (
  id INT AUTO_INCREMENT PRIMARY KEY,
  purchase_request_id INT,
  requisition_id INT,
  step INT NOT NULL,
  approver_id INT NOT NULL,
  action VARCHAR(20) NOT NULL,
  comment TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 基础数据由 python init_db.py 写入（含密码哈希），此处仅建立结构。
