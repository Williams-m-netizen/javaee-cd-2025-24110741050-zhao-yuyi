# 企业办公用品采购与领用管理系统

| 项目信息 | 内容 |
|----------|------|
| 课程 | Java EE 及高级开发课程设计 |
| 学号 | 24110741050 |
| 姓名 | 赵禹懿（zhaoyuyi） |
| 仓库名 | `javaee-cd-2026-24110741050-zhaoyuyi` |
| 题目来源 | 《Java EE 及高级开发课程设计》126 题题库 · 第 1 类「企业信息管理」· 第 10 题 |
| 业务范围 | 办公用品分类维护、库存预警、采购申请（审批→到货入库）、领用申请（审批→发放出库）、三类角色权限 |
| 技术栈 | Python 3.8+ / Flask 3.0 / Flask-SQLAlchemy / SQLite / Bootstrap 5 |

## 0. 必备交付物索引

| 必备项 | 位置 | 说明 |
|--------|------|------|
| 数据库脚本 | [`db/schema.sql`](db/schema.sql)、[`db/init_data.sql`](db/init_data.sql)、[`sql/init.sql`](sql/init.sql) | 建表脚本 + 初始化数据；`sql/init.sql` 为单文件合并版，可直接在 SQLite 客户端执行 |
| AI 使用日志 | [`AI_LOG.md`](AI_LOG.md) | L2 协作逐条记录：时间、提示要点、产出、采纳与修改、未采纳建议及理由 |
| 架构设计文档 | [`docs/设计/架构设计说明书.md`](docs/设计/架构设计说明书.md) | 分层职责、技术选型 ADR、备选方案取舍、包结构 |
| 数据库设计文档 | [`docs/设计/数据库设计说明书.md`](docs/设计/数据库设计说明书.md) | 10 张表字段说明、ER 关系、3NF 说明、事务边界 |
| 需求文档 | [`docs/需求/需求规格说明书.md`](docs/需求/需求规格说明书.md)、[`docs/需求/需求分析说明书.docx`](docs/需求/需求分析说明书.docx) | v0.1→v1.0 三轮迭代痕迹；Word 版为答辩版（含用例图、状态机图、验收清单） |
| 接口清单 | [`docs/设计/接口清单.md`](docs/设计/接口清单.md) | 全部路由、权限矩阵、错误响应 |
| 测试报告 | [`docs/测试/测试用例与测试报告.md`](docs/测试/测试用例与测试报告.md) | 用例、缺陷登记、风险 |
| 部署说明 | [`DEPLOY.md`](DEPLOY.md)、`Dockerfile`、`docker-compose.yml` | 单机与容器两种部署方式 |
| 答辩材料 | `答辩材料/` | 答辩 PPT、演示脚本、工程总结报告、部署说明 |

## 1. 技术栈

| 层 | 选型 | 说明 |
|----|------|------|
| Web 框架 | Flask 3.0.0 | Python 生态，轻量 |
| ORM | Flask-SQLAlchemy 3.1.1 | 与 Flask 集成 |
| 数据库 | SQLite | 零配置、单文件；生产可切 MySQL |
| 认证 | Flask-Login + Werkzeug | PBKDF2 哈希 |
| 前端 | Bootstrap 5 + Bootstrap Icons | CDN |
| 运行环境 | Python 3.8+ | |

> 注：课程名称为 Java EE 课程设计，但本项目以 Python + Flask 实现，架构分层、数据库设计、接口清单、测试报告等产出物符合考核文档的工程规范要求。技术选型与备选方案取舍说明见 `docs/设计/架构设计说明书.md`。

## 2. 目录结构

```
javaee-cd-2026-24110741050-zhaoyuyi/
├── README.md                 ← 本文件
├── AI_LOG.md                 ← AI 使用日志（按课程要求）
├── DEPLOY.md                 ← 部署说明
├── requirements.txt          ← 依赖清单
├── config.py                 ← 配置
├── app.py                    ← 应用入口
├── models.py                 ← ORM 模型（10 张表）
├── init_db.py                ← 数据库初始化（生成 SQLite 与示例数据）
├── Dockerfile                ← 容器镜像
├── docker-compose.yml        ← 容器编排
├── routes/                   ← 路由层（Blueprint 分模块）
│   ├── auth.py               登录登出
│   ├── main.py               仪表盘
│   ├── supplies.py           办公用品管理
│   ├── inventory.py          库存管理
│   ├── purchase.py           采购申请
│   ├── requisition.py        领用申请
│   └── approval.py           审批中心
├── utils/                    ← 公共工具（单号生成等）
├── templates/                ← Jinja2 模板
├── docs/
│   ├── 需求/需求规格说明书.md
│   ├── 需求/需求分析说明书.docx
│   ├── 设计/架构设计说明书.md
│   ├── 设计/数据库设计说明书.md
│   ├── 设计/接口清单.md
│   ├── 测试/测试用例与测试报告.md
│   └── 实验报告/              ← 实验一～实验八（课程实验报告，含截图）
├── db/
│   ├── schema.sql            建表脚本
│   └── init_data.sql         初始化数据
├── sql/
│   └── init.sql              建表 + 初始化合并版（单文件可直接执行）
├── 答辩材料/                 ← 答辩 PPT、演示脚本、工程总结报告、部署说明
├── 启动系统.bat               ← 一键启动
├── 停止服务.bat               ← 一键停止
└── .gitignore
```

## 3. 快速开始

### 3.1 安装依赖

```bash
pip install -r requirements.txt
```

### 3.2 初始化数据库

```bash
python init_db.py
```

自动创建 SQLite 数据库 `office_supplies.db`、预置：
- 4 个用户（admin / manager / employee1 / employee2）
- 7 个办公用品分类
- 15 种办公用品示例数据

### 3.3 启动服务

```bash
python app.py
```

或 Windows 下双击桌面快捷方式「办公用品系统 - 启动」。

访问 http://127.0.0.1:5000

## 4. 默认账号

| 角色 | 用户名 | 密码 | 权限范围 |
|------|--------|------|----------|
| 管理员 | admin | admin123 | 全部，含删除物品 |
| 经理 | manager | manager123 | 审批、物品维护、库存操作 |
| 员工 | employee1 | employee123 | 发起采购/领用申请 |
| 员工 | employee2 | employee123 | 同上 |

## 5. 核心业务流程

### 5.1 采购流程
```
员工 → 新建采购申请 → 经理审批 → 经理确认到货 → 自动入库 (+库存)
```

### 5.2 领用流程
```
员工 → 新建领用申请（系统校验库存）→ 经理审批 → 经理发放 → 自动出库 (-库存)
```

### 5.3 库存预警
```
仪表盘实时展示：当前库存 ≤ 警戒线 的物品 → 经理决定是否采购
```

## 6. 仓库与分支规范

| 分支 | 用途 | 说明 |
|------|------|------|
| main | 可运行主干 | 里程碑标签：v0.1 / v0.2 / v0.5 / v1.0 |
| dev | 集成分支 | 合入 feature 后在此验证 |
| feature/<功能名> | 功能分支 | 每项功能一个分支，完成后 PR 合入 dev |

提交信息格式：`类型(范围): 说明`

| 类型 | 说明 |
|------|------|
| feat | 新功能 |
| fix | 修复 |
| refactor | 重构 |
| docs | 文档 |
| test | 测试 |
| chore | 构建/配置 |

示例：
```
feat(purchase): 采购申请增加多物品清单和自动合计金额
fix(config): SECRET_KEY 增加默认值避免启动崩溃
docs(design): 补充数据库设计说明书中的 3NF 说明
```

## 7. AI 工具使用声明

| 工具 | 使用等级 | 说明 |
|------|----------|------|
| Trae IDE AI (DeepSeek V4.1-Flash) | L1 + L2 | 代码补全（L1）；需求拆解 / 架构比选 / 文档生成（L2，详见 AI_LOG.md） |
| GitHub Copilot | L1 | 代码补全、样板代码生成 |

L1 场景（代码补全、报错解释、注释润色）无需逐条记录；L2 场景（需求拆解、架构设计、数据库设计、核心业务规则生成）已在 AI_LOG.md 逐条记录：时间、工具、提示要点、产出摘要、采纳与修改情况、未采纳建议及理由。

未发生 L3 禁止行为。

## 8. 他机复现步骤

在一台全新的 Windows 电脑上：

1. 安装 Python 3.8+（勾选 Add to PATH）
2. 安装 Git
3. 克隆仓库：`git clone https://github.com/Williams-m-netizen/javaee-cd-2026-24110741050-zhaoyuyi.git`
4. 进入目录：`cd javaee-cd-2026-24110741050-zhaoyuyi`
5. 安装依赖：`pip install -r requirements.txt`
6. 初始化数据库：`python init_db.py`
7. 启动：`python app.py`
8. 浏览器访问 http://127.0.0.1:5000 并用账号登录

## 9. 部署说明

### 9.1 单机（开发）
直接运行 `python app.py` 即可，SQLite 零配置。

### 9.2 生产（可选）
- WSGI Server：`gunicorn -w 2 -b 0.0.0.0:5000 app:app`
- 或 Windows：用 waitress 替代 gunicorn
- 数据库：改 `DATABASE_URL` 环境变量指向 MySQL
- SECRET_KEY：通过环境变量注入
