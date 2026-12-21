-- ========================================================================
-- 办公用品管理系统 建库脚本
-- 数据库: SQLite (或 MySQL 8)
-- 说明: 先运行此脚本建表，再执行 ../db/init_data.sql 插入初始数据
-- SQLite 直接由 init_db.py 自动建表；此脚本用于 MySQL 迁移场景
-- ========================================================================

-- MySQL 版本使用 utf8mb4
-- CREATE DATABASE IF NOT EXISTS office_supplies DEFAULT CHARSET utf8mb4;
-- USE office_supplies;

DROP TABLE IF EXISTS operation_logs;
DROP TABLE IF EXISTS approval_records;
DROP TABLE IF EXISTS requisition_items;
DROP TABLE IF EXISTS purchase_items;
DROP TABLE IF EXISTS requisitions;
DROP TABLE IF EXISTS purchase_requests;
DROP TABLE IF EXISTS inventory_records;
DROP TABLE IF EXISTS supplies;
DROP TABLE IF EXISTS supply_categories;
DROP TABLE IF EXISTS users;

-- 用户
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(80) UNIQUE NOT NULL,
    password_hash VARCHAR(256) NOT NULL,
    real_name VARCHAR(50) NOT NULL,
    email VARCHAR(120),
    department VARCHAR(50),
    phone VARCHAR(20),
    role VARCHAR(20) NOT NULL DEFAULT 'employee',
    is_active BOOLEAN DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);

-- 办公用品分类
CREATE TABLE supply_categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL,
    description VARCHAR(200),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 办公用品
CREATE TABLE supplies (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    category_id INTEGER REFERENCES supply_categories(id),
    specification VARCHAR(200),
    unit VARCHAR(20) DEFAULT '个',
    price FLOAT DEFAULT 0,
    supplier VARCHAR(100),
    min_stock INTEGER DEFAULT 10,
    current_stock INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_supplies_code ON supplies(code);
CREATE INDEX idx_supplies_category ON supplies(category_id);
CREATE INDEX idx_supplies_stock ON supplies(current_stock);

-- 库存变动记录
CREATE TABLE inventory_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    supply_id INTEGER NOT NULL REFERENCES supplies(id),
    type VARCHAR(20) NOT NULL,
    quantity INTEGER NOT NULL,
    balance INTEGER NOT NULL,
    reason VARCHAR(200),
    related_id INTEGER,
    operator VARCHAR(50),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_inventory_supply ON inventory_records(supply_id, created_at);

-- 采购申请单
CREATE TABLE purchase_requests (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    request_no VARCHAR(50) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    requester_id INTEGER NOT NULL REFERENCES users(id),
    department VARCHAR(50),
    total_amount FLOAT DEFAULT 0,
    urgency VARCHAR(20) DEFAULT 'normal',
    status VARCHAR(20) DEFAULT 'pending',
    remark TEXT,
    current_step INTEGER DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_pr_status ON purchase_requests(status);
CREATE INDEX idx_pr_requester ON purchase_requests(requester_id);

-- 采购明细
CREATE TABLE purchase_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    purchase_request_id INTEGER NOT NULL REFERENCES purchase_requests(id) ON DELETE CASCADE,
    supply_id INTEGER REFERENCES supplies(id),
    item_name VARCHAR(100) NOT NULL,
    specification VARCHAR(200),
    quantity INTEGER NOT NULL,
    unit_price FLOAT DEFAULT 0,
    amount FLOAT DEFAULT 0,
    remark VARCHAR(200)
);

-- 领用单
CREATE TABLE requisitions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    requisition_no VARCHAR(50) UNIQUE NOT NULL,
    requester_id INTEGER NOT NULL REFERENCES users(id),
    department VARCHAR(50),
    purpose VARCHAR(200),
    total_items INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'pending',
    remark TEXT,
    current_step INTEGER DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_rq_status ON requisitions(status);
CREATE INDEX idx_rq_requester ON requisitions(requester_id);

-- 领用明细
CREATE TABLE requisition_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    requisition_id INTEGER NOT NULL REFERENCES requisitions(id) ON DELETE CASCADE,
    supply_id INTEGER REFERENCES supplies(id),
    item_name VARCHAR(100) NOT NULL,
    quantity INTEGER NOT NULL,
    unit VARCHAR(20) DEFAULT '个',
    remark VARCHAR(200)
);

-- 审批记录
CREATE TABLE approval_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    purchase_request_id INTEGER REFERENCES purchase_requests(id),
    requisition_id INTEGER REFERENCES requisitions(id),
    step INTEGER NOT NULL,
    approver_id INTEGER NOT NULL REFERENCES users(id),
    action VARCHAR(20) NOT NULL,
    comment TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 操作日志
CREATE TABLE operation_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER REFERENCES users(id),
    action VARCHAR(50) NOT NULL,
    target_type VARCHAR(50),
    target_id INTEGER,
    detail VARCHAR(500),
    ip_address VARCHAR(50),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
