# 部署与复现说明（DEPLOY.md）

> 目标读者：没有参与本项目开发、需要在本机或服务器上把系统跑起来的人。
> 按本文顺序执行即可完成部署；每一步都给出预期输出，输出不一致时先看第 7 节「常见问题」。

## 1. 环境前提

| 组件 | 版本要求 | 校验命令 |
|------|----------|----------|
| Python | 3.8 及以上（实测 3.11.7） | `python --version` |
| pip | 20 及以上（实测 23.2.1） | `python -m pip --version` |
| 操作系统 | Windows / Linux / macOS 均可 | — |
| 数据库 | 默认 SQLite（无需安装）；可选 MySQL 8.0 | `mysql --version` |
| 端口 | 5000（可改） | 见 7.1 端口占用 |

说明：本项目为 Flask 应用，不需要 Tomcat；如课程要求 JavaEE8 部署形态，接口与分层保持一一对应，另行提供 WAR 迁移说明。

## 2. 获取代码

```bash
git clone https://github.com/Williams-m-netizen/office-supplies-management.git
cd office-supplies-management
```

预期：目录中出现 `app.py`、`models.py`、`init_db.py`、`routes/`、`templates/`。

## 3. 安装依赖

Windows：

```powershell
python -m venv venv
venv\Scripts\python -m pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
```

Linux / macOS：

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
```

预期输出末行：`Successfully installed Flask-3.0.0 Flask-SQLAlchemy-3.1.1 Flask-Login-0.6.3 ...`

> 使用 MySQL 时无需额外安装驱动：`requirements.txt` 已包含 `PyMySQL` 与 `cryptography`。

## 4. 配置环境变量

复制模板并修改（**不要提交真实密钥**）：

```bash
cp .env.example .env     # Windows: copy .env.example .env
```

至少设置 `SECRET_KEY`。运行方式二选一：

- 直接导出环境变量（推荐，无需额外依赖）
  - PowerShell：`$env:SECRET_KEY="本地随机字符串"`
  - Linux：`export SECRET_KEY="本地随机字符串"`
- 或使用 `python-dotenv` 加载 `.env`（需自行安装，本项目默认不依赖）

## 5. 初始化数据库

```bash
python init_db.py
```

预期输出：

```
✓ 数据库初始化完成！

默认账号：
  管理员: admin / admin123
  经理:   manager / manager123
  员工:   employee1 / employee123
  员工:   employee2 / employee123
```

- 默认使用 SQLite，数据文件位于 `instance/office_supplies.db`（**不在项目根目录**）。
- 使用 MySQL 时先导入 `sql/init.sql` 建库建表，或直接执行 `python init_db.py`（会通过 ORM 建表）。

## 6. 启动与验证

```bash
python app.py
```

预期输出：

```
 * Serving Flask app 'app'
 * Debug mode: off
 * Running on all addresses (0.0.0.0)
 * Running on http://127.0.0.1:5000
 * Running on http://<本机局域网IP>:5000
```

验证：

1. 浏览器打开 `http://127.0.0.1:5000` → 自动跳转 `/auth/login`。
2. 用 `manager / manager123` 登录 → 进入仪表盘，显示「办公用品种类 15」。
3. 健康检查：`curl http://127.0.0.1:5000/healthz` → `{"status":"ok","db":true,...}`。
4. 一键验证脚本：`python health_check.py` → 全部 `[PASS]`，退出码 0。

外部访问（同一局域网的另一台设备）：

- 确认启动日志包含 `0.0.0.0`；
- 放行防火墙 5000 端口（Windows：`New-NetFirewallRule -DisplayName "OfficeSupplies-5000" -Direction Inbound -Protocol TCP -LocalPort 5000 -Action Allow`）；
- 浏览器访问 `http://<本机局域网IP>:5000`。

## 7. 常见问题（故障分支）

### 7.1 端口被占用

现象：`OSError: [WinError 10048] 通常每个套接字地址(协议/网络地址/端口)只允许使用一次。`

排查：`netstat -ano | findstr :5000`，记录 PID。

处理：`taskkill /PID <PID> /F`，或换端口启动 `python app.py --port 5001`（或修改 `app.py` 中 port）。

### 7.2 外部设备打不开

按顺序检查：①启动日志是否为 `0.0.0.0`；②本机 `curl http://<局域网IP>:5000` 是否通；③防火墙入站规则是否放行；④两台设备是否在同一网段。

### 7.3 登录失败 / 提示用户名或密码错误

多为未初始化数据：执行 `python init_db.py` 后重试。

### 7.4 数据库提示 no such table

SQLite 文件位于 `instance/` 目录，且需先初始化。检查 `instance/office_supplies.db` 是否存在。

### 7.5 依赖安装失败

换镜像源（如上）；确认使用的是虚拟环境里的解释器：`venv\Scripts\python -m pip install ...`；若公司网络限制外网，改用离线 whl 包。

## 8. Docker 部署（可选，推荐用于交付）

```bash
cp .env.example .env      # 修改 SECRET_KEY
docker compose up -d --build
docker compose ps
curl http://127.0.0.1:5000/healthz
```

- 应用：`http://127.0.0.1:5000`
- MySQL：宿主端口 3307，容器内 3306
- 停止并保留数据：`docker compose down`
- 停止并删除数据卷：`docker compose down -v`

## 9. 部署工件清单

| 文件 | 作用 |
|------|------|
| `Dockerfile` | 应用镜像，gunicorn 启动 |
| `docker-compose.yml` | 应用 + MySQL8 编排 |
| `.env.example` | 环境变量模板 |
| `sql/init.sql` | MySQL 建库建表 |
| `health_check.py` | 部署后自动验证 |
| `DEPLOY.md` | 本文件 |
