@echo off
title 办公用品管理系统 - 停止服务

echo 正在停止 Flask 服务...

REM 查找占用 5000 端口的进程并杀掉
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":5000 " ^| findstr "LISTENING"') do (
    taskkill /F /PID %%a >nul 2>&1
)

echo 服务已停止。
timeout /t 2 >nul
