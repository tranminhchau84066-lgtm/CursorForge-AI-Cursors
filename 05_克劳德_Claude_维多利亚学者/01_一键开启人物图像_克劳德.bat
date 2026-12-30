@echo off
chcp 65001 >nul
setlocal
title CursorForge 一键开启人物图像 - 克劳德
set "PS1=%~dp0scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" set "PS1=%~dp0..\scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" (
    echo  [重要提示] 请先右键 .zip 选择「全部解压缩」，再双击本文件！
    pause
    exit /b 1
)
echo.
echo  正在一键安装/切换至【克劳德 · 含人物版】全套 17 枚多 DPI 光标...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action Install -SuiteDir "%~dp0." -Slug "claude" -DisplayName "克劳德" -ShowCharacter On
echo.
timeout /t 2 >nul
