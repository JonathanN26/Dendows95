@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install-host-deps.ps1" %*
exit /b %errorlevel%
