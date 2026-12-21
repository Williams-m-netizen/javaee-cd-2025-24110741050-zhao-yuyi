-- ========================================================================
-- 办公用品管理系统 初始化数据脚本
-- 此脚本仅作参考；实际初始化通过 init_db.py（Python 脚本）完成
-- ========================================================================

-- 用户 (密码已预哈希，对应 admin123 / manager123 / employee123 / employee123)
INSERT INTO users (username, password_hash, real_name, email, department, phone, role, is_active) VALUES
('admin',      'pbkdf2:sha256:260000$xxxxxx$hash_placeholder_admin',  '系统管理员',  'admin@company.com',     '信息中心', '13800000000', 'admin',    1),
('manager',    'pbkdf2:sha256:260000$xxxxxx$hash_placeholder_mgr',   '张经理',    'manager@company.com',   '行政部',   '13800000001', 'manager',  1),
('employee1',  'pbkdf2:sha256:260000$xxxxxx$hash_placeholder_e1',    '李小明',    'lixm@company.com',      '研发部',   '13800000002', 'employee', 1),
('employee2',  'pbkdf2:sha256:260000$xxxxxx$hash_placeholder_e2',    '王小红',    'wangxh@company.com',    '市场部',   '13800000003', 'employee', 1);

-- 分类
INSERT INTO supply_categories (name, description) VALUES
('书写工具',   '笔、本、便签等'),
('纸类用品',   'A4纸、信封、文件夹等'),
('办公设备',   '打印机、扫描仪等'),
('装订用品',   '订书机、回形针、胶带等'),
('清洁用品',   '纸巾、清洁剂等'),
('电子耗材',   '墨盒、U盘、电池等');

-- 办公用品（示例）
INSERT INTO supplies (code, name, category_id, specification, unit, price, supplier, min_stock, current_stock) VALUES
('PEN001', '中性笔',      1, '0.5mm 黑色',         '支',  2.50, '得力集团', 50, 200),
('PEN002', '笔记本',      1, 'A5 80页',            '本',  8.00, '得力集团', 20,  80),
('PAP001', 'A4复印纸',    2, '70g 500张/包',        '包', 25.00, '晨光',     10,  30),
('PAP004', '文件夹',      2, 'A4 双夹',            '个', 12.00, '得力集团', 15,  45),
('BIN001', '订书机',      4, '中型',               '个', 18.00, '得力集团',  5,  25),
('BIN002', '订书钉',      4, '24/6',               '盒',  3.00, '得力集团', 20,  80),
('ELE001', '打印机墨盒',  6, 'HP CF217A 黑色',      '个',180.00, '惠普',      3,   8),
('ELE002', 'U盘',         6, '32GB USB3.0',        '个', 45.00, '金士顿',    5,  20);
