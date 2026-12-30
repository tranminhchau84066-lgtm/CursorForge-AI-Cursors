@echo off
chcp 65001 >nul
setlocal
title CursorForge 一键开启人物图像
set "PS1=%~dp0scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" (
    echo  [重要提示] 请先右键 .zip 选择「全部解压缩」，再双击本文件！
    pause
    exit /b 1
)
echo.
echo  正在为你一键开启光标人物图像（保留当前角色主题、大小与动静偏好）...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action ShowCharacter
echo.
timeout /t 2 >nul
