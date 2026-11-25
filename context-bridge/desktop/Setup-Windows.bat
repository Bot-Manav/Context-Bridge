@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-Windows.ps1"
if errorlevel 1 (
  echo.
  echo Setup failed. Check the error above and your internet connection.
  pause
  exit /b 1
)
