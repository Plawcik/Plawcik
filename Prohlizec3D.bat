@echo off
chcp 65001 >nul
setlocal
rem Prohlizec 3D - kdyz existuje spoustec Prohlizec3D.exe (vytvori ho Instalovat_asociace.bat), pouzij ho.
if exist "%~dp0Prohlizec3D.exe" (
  start "" "%~dp0Prohlizec3D.exe" %*
  goto :eof
)

set "HTML=%~dp0index.html"
set "URL=file:///%HTML:\=/%"
if not "%~1"=="" set "URL=%URL%#%~f1"
set "PROFILE=%LOCALAPPDATA%\Prohlizec3D\EdgeProfil"

set "EDGE="
if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not defined EDGE if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not defined EDGE if exist "%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe" set "EDGE=%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe"

if defined EDGE (
  start "" "%EDGE%" --app="%URL%" --user-data-dir="%PROFILE%" --allow-file-access-from-files --window-size=1400,900 --no-first-run
) else (
  start "" "%HTML%"
)
endlocal
