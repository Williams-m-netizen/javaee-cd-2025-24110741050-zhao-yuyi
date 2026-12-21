@echo off
chcp 65001 >nul
title 办公用品管理系统 - 一键启动

echo ========================================
echo   企业办公用品采购与领用管理系统
echo   一键启动脚本
echo ========================================
echo.

REM 切换到脚本所在目录
cd /d "%~dp0"

REM 检查 Python 是否可用
where python >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未检测到 Python，请先安装 Python 3.8+
    echo 下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)

REM 检查依赖是否已安装
if not exist "requirements_installed.flag" (
    echo [首次运行] 正在安装依赖，请稍候...
    pip install -r requirements.txt
    if %errorlevel% neq 0 (
        echo [错误] 依赖安装失败
        pause
        exit /b 1
    )
    echo. > requirements_installed.flag
    echo [完成] 依赖安装成功
)

REM 检查数据库是否存在
if not exist "office_supplies.db" (
    echo [首次运行] 正在初始化数据库...
    python init_db.py
    if %errorlevel% neq 0 (
        echo [错误] 数据库初始化失败
        pause
        exit /b 1
    )
)

REM 检查 5000 端口是否已被占用（服务是否已在运行）
netstat -ano | findstr ":5000 " | findstr "LISTENING" >nul 2>&1
if %errorlevel% equ 0 (
    echo [提示] 检测到服务已在运行，直接打开浏览器...
    start "" "http://127.0.0.1:5000"
    exit /b 0
)

echo.
echo [启动] 正在启动 Flask 服务...
echo [提示] 请勿关闭此窗口，关闭后服务将停止
echo.

REM 后台启动 Flask，然后打开浏览器（等待 3 秒）
start "Flask-Server" python app.py

REM 等待服务启动
timeout /t 3 /nobreak >nul

REM 打开浏览器
echo [打开] 正在打开浏览器...
start "" "http://127.0.0.1:5000"

echo.
echo ========================================
echo   服务已启动！浏览器应该已经打开
echo   访问地址: http://127.0.0.1:5000
echo ========================================
echo.

REM 保持窗口打开，显示 Flask 运行日志
echo 按 Ctrl+C 可停止服务
echo.
python -c "import time; time.sleep(999999)" 2>nul
