@echo off
:: ==============================================================
::  AI Resume Checker - Stop All Services
:: ==============================================================

title AI Resume Checker - Stop
color 0C
echo.
echo  Stopping all AI Resume Checker services...
echo.

:: Kill Python (Flask)
taskkill /F /IM python.exe /T >nul 2>&1
echo  [OK] Flask backend stopped

:: Kill Node (React)
taskkill /F /IM node.exe /T >nul 2>&1
echo  [OK] React frontend stopped

echo.
echo  All services stopped.
echo.
pause
