@echo off
chcp 65001 >nul
setlocal
set "GUI=%~dp0scripts\CursorForge_GUI.ps1"
if not exist "%GUI%" (
    echo.
    echo  ==============================================================
    echo   [重要提示] 请先完整解压压缩包，再双击打开控制中心！
    echo  ==============================================================
    echo   检测到你可能是直接在 .zip 压缩包预览窗口中双击了本文件。
    echo   请先关闭此窗口：
    echo     1. 右键点击收到的 .zip 压缩包
    echo     2. 选择「全部解压缩」
    echo     3. 进入解压后的文件夹，再双击本文件即可弹出可视化配置窗口！
    echo.
    pause
    exit /b 1
)
start "" /b powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%GUI%"
