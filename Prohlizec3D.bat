@echo off
rem Prohlizec3D - spusti Prohlizec3D.exe (vytvori ho Instalovat_asociace.bat), jinak zalozni spoustec spustit.ps1.
if exist "%~dp0Prohlizec3D.exe" (
  start "" "%~dp0Prohlizec3D.exe" %*
  goto :eof
)
start "" /min powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0spustit.ps1" %*
