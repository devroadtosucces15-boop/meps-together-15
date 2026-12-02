@echo off
rem Double-click installer for Windows. Runs install.ps1 for this process only
rem (no permanent change to your PowerShell execution policy).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
echo.
pause
