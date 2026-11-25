@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-Windows.ps1" -BuildInstaller
if errorlevel 1 (
  echo.
  echo Installer build failed. Check the error above.
  pause
  exit /b 1
)
echo.
pause
