@echo off
setlocal
title PS Node Installer

rem Ask for administrator rights once; the installer writes under Program Files.
fltmc >nul 2>&1
if errorlevel 1 (
    echo Requesting administrator permission...
    set "SELF=%~f0"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:SELF -Verb RunAs"
    exit /b
)

cd /d "%~dp0"
if not exist "%~dp0scripts\install-uxp.ps1" (
    echo [ERROR] scripts\install-uxp.ps1 not found.
    echo Extract the whole zip first, then run this file again.
    pause
    exit /b 1
)

echo Installing the PS Node panel...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install-uxp.ps1"
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" (
    echo [ERROR] Installation failed. Code: %RC%
    echo Check the messages above, then try again as administrator.
) else (
    echo [OK] Installation finished.
    echo Next: fully quit Photoshop, reopen it, then open Plugins ^> PS Node.
)
echo.
pause
exit /b %RC%
