@echo off
chcp 65001 >nul
setlocal
title CursorForge 一键关闭人物图像（纯净指针版）
set "PS1=%~dp0scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" (
    echo  [重要提示] 请先右键 .zip 选择「全部解压缩」，再双击本文件！
    pause
    exit /b 1
)
echo.
echo  正在为你一键关闭人物图像，切换为同画风纯净版指针（保留原有光标功能与大小/动静偏好）...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action HideCharacter
echo.
timeout /t 2 >nul
