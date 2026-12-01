@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0asociace.ps1" -Odinstalovat
echo.
pause
