@echo off
chcp 65001 >nul
setlocal
title CursorForge 一键安装 - 千问大小姐
set "PS1=%~dp0scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" set "PS1=%~dp0..\scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" (
    echo.
    echo  [重要提示] 请先右键 .zip 压缩包选择「全部解压缩」，再双击安装！
    echo.
    pause
    exit /b 1
)
if not exist "%~dp0cursors\animated\01_Normal.ani" (
    echo.
    echo  [重要提示] 未找到同目录下的 cursors 文件夹，请确认已完整解压整个压缩包！
    echo.
    pause
    exit /b 1
)
echo.
echo  正在免管理员一键切换至【千问大小姐】全套 17 枚多 DPI 光标...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action Install -SuiteDir "%~dp0." -Slug "qwen" -DisplayName "千问大小姐"
echo.
pause
