@echo off
setlocal
title Drivewise Vehicle Rental - Development Server

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is not installed or is not on PATH.
  echo Install Node.js 20 LTS or newer from https://nodejs.org/
  pause
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo npm was not found. Reinstall Node.js with npm included.
  pause
  exit /b 1
)

cd /d "%~dp0"

if not exist "node_modules" (
  echo Installing project dependencies...
  call npm install
  if errorlevel 1 (
    echo Dependency installation failed.
    pause
    exit /b 1
  )
)

echo.
echo Starting Drivewise...
echo Open http://localhost:5173 in your browser.
echo Keep this window open while using the app.
echo Press Ctrl+C to stop the development server.
echo.
call npm run dev
pause
