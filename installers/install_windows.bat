@echo off
setlocal
echo Running WPS Office Persian (fa_IR) Installer for Windows...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install_windows.ps1" %*
echo.
pause
