@echo off
:: ==============================================================
::  AI Resume Checker - Start Application
::  Launches MongoDB, Backend, and Frontend in separate windows.
:: ==============================================================

title AI Resume Checker - Launcher
color 0B
echo.
echo  ============================================================
echo   AI Resume Checker - Starting Application...
echo  ============================================================
echo.

:: --------------------------------------------------
:: 1. Start MongoDB (if installed locally)
:: --------------------------------------------------
mongod --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  Starting MongoDB...
    start "MongoDB" cmd /k "mongod --dbpath=%USERPROFILE%\data\db 2>nul || mongod"
    timeout /t 3 /nobreak >nul
    echo  [OK] MongoDB starting in separate window
) else (
    echo  [INFO] MongoDB not found in PATH.
    echo  Make sure MongoDB is running (locally, Docker, or Atlas).
)
echo.

:: --------------------------------------------------
:: 2. Start Flask Backend
:: --------------------------------------------------
echo  Starting Flask backend on port 5000...
cd /d "%~dp0backend"
start "Backend - Flask API" cmd /k "call venv\Scripts\activate.bat && python app.py"
timeout /t 3 /nobreak >nul
echo  [OK] Backend starting in separate window
echo.

:: --------------------------------------------------
:: 3. Start React Frontend
:: --------------------------------------------------
echo  Starting React frontend on port 3000...
cd /d "%~dp0frontend"
start "Frontend - React" cmd /k "npm start"
echo  [OK] Frontend starting in separate window
echo.

:: --------------------------------------------------
:: 4. Open browser after a short delay
:: --------------------------------------------------
echo  Opening browser in 8 seconds...
timeout /t 8 /nobreak >nul
start http://localhost:3000

echo.
echo  ============================================================
echo   All services launched!
echo.
echo   Backend API:  http://localhost:5000/api/health
echo   Frontend UI:  http://localhost:3000
echo.
echo   Close this window anytime. The app windows run separately.
echo  ============================================================
echo.
pause
