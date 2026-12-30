@echo off
chcp 65001 >nul
setlocal
title CursorForge 一键关闭人物图像（纯净指针版） - 千问大小姐
set "PS1=%~dp0scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" set "PS1=%~dp0..\scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" (
    echo  [重要提示] 请先右键 .zip 选择「全部解压缩」，再双击本文件！
    pause
    exit /b 1
)
echo.
echo  正在一键关闭人物图像，切换至【千问大小姐 · 纯净指针版】全套 17 枚多 DPI 光标...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action Install -SuiteDir "%~dp0." -Slug "qwen" -DisplayName "千问大小姐" -ShowCharacter Off
echo.
timeout /t 2 >nul
