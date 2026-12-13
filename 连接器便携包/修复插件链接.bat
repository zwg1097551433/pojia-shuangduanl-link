@echo off
chcp 936 >nul
title 修复插件链接
echo ================================================
echo   插件装了但左侧栏看不到「连接器」？用这个
echo ================================================
echo.
pause
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\修复插件链接.ps1"
