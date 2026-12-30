@echo off
chcp 65001 >nul
setlocal
set "GUI=%~dp0scripts\CursorForge_GUI.ps1"
if not exist "%GUI%" set "GUI=%~dp0..\scripts\CursorForge_GUI.ps1"
if not exist "%GUI%" (
    echo  [重要提示] 请先右键 .zip 选择「全部解压缩」，再双击本文件！
    pause
    exit /b 1
)
start "" /b powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%GUI%" -SuiteDir "%~dp0."
