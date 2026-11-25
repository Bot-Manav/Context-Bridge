@echo off
setlocal
cd /d "%~dp0"
where node >nul 2>nul || (echo Node.js is required. Install Node.js 22.12 or newer. & pause & exit /b 1)
echo Installing project dependencies...
call npm install
if errorlevel 1 (echo Dependency installation failed. & pause & exit /b 1)
call npm start
