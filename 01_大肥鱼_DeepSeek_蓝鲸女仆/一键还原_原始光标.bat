@echo off
chcp 65001 >nul
setlocal
title CursorForge 一键还原原始光标与大小
set "PS1=%~dp0scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" set "PS1=%~dp0..\scripts\CursorForge_Manager.ps1"
if not exist "%PS1%" (
    echo.
    echo  [重要提示] 请先右键 .zip 压缩包选择「全部解压缩」，再双击还原！
    echo.
    pause
    exit /b 1
)
echo.
echo  正在从永久原始快照还原你的原始系统光标与原始大小...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action Restore
echo.
pause
