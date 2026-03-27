@echo off
setlocal EnableDelayedExpansion
:: ==============================================================
::  AI Resume Checker - API Host & Setup Script
::  Automatically:
::    - Verifies / sets up the Python environment
::    - Ensures MongoDB is running
::    - Starts the Flask REST API on port 5000
::    - Starts the React frontend on port 3000
::    - Runs an API health check
::    - Opens API test URLs in the browser
::    - Optionally runs as Production (Gunicorn) or Dev (Flask)
:: ==============================================================

title AI Resume Checker - API Host Setup
color 0A

echo.
echo  ============================================================
echo   AI Resume Checker - API Auto-Host Setup
echo  ============================================================
echo.

:: ── Root of the project ──────────────────────────────────────
set "ROOT=%~dp0"
set "BACKEND=%ROOT%backend"
set "FRONTEND=%ROOT%frontend"
set "VENV=%BACKEND%\venv"
set "VENV_PY=%VENV%\Scripts\python.exe"
set "VENV_ACT=%VENV%\Scripts\activate.bat"
set "LOG_DIR=%ROOT%logs"
set "API_PORT=5000"
set "REACT_PORT=3000"

if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

:: ==============================================================
::  SECTION 1 — Choose Run Mode
:: ==============================================================
echo  ─────────────────────────────────────────────────────────
echo   Select API run mode:
echo.
echo    [D]  Development   (Flask dev server, auto-reload, debug)
echo    [P]  Production    (Gunicorn WSGI, multi-worker, stable)
echo    [A]  API Only      (Flask backend only, no React frontend)
echo    [F]  Full Stack    (Flask API + React frontend together)
echo  ─────────────────────────────────────────────────────────
echo.
set /p RUN_MODE="Enter choice [D/P/A/F, default=F]: "
if "!RUN_MODE!"=="" set "RUN_MODE=F"
echo.

:: Validate
if /i "!RUN_MODE!"=="D" goto :CHECK_PREREQS
if /i "!RUN_MODE!"=="P" goto :CHECK_PREREQS
if /i "!RUN_MODE!"=="A" goto :CHECK_PREREQS
if /i "!RUN_MODE!"=="F" goto :CHECK_PREREQS
echo  [ERROR] Invalid choice. Defaulting to Full Stack (F).
set "RUN_MODE=F"


:: ==============================================================
::  SECTION 2 — Check Prerequisites
:: ==============================================================
:CHECK_PREREQS
echo  [1/6] Checking prerequisites...
echo.

:: ── Python ────────────────────────────────────────────────────
if exist "%VENV_PY%" (
    for /f "tokens=*" %%v in ('"%VENV_PY%" --version 2^>^&1') do echo  [OK] venv Python: %%v
    set "USE_VENV=1"
    goto :CHECK_PY_DONE
)
python --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%v in ('python --version 2^>^&1') do echo  [OK] System Python: %%v
    echo  [WARN] No venv found. Run SETUP.bat first for an isolated environment.
    set "USE_VENV=0"
    goto :CHECK_PY_DONE
)
echo  [ERROR] Python is not installed or not in PATH.
echo  Run SETUP.bat first to install and configure Python.
pause
exit /b 1

:CHECK_PY_DONE

:: ── pip packages check ─────────────────────────────────────────
echo  [CHECK] Verifying required Python packages...
if "!USE_VENV!"=="1" (
    "%VENV_PY%" -c "import flask, spacy, sentence_transformers" >nul 2>&1
) else (
    python -c "import flask, spacy, sentence_transformers" >nul 2>&1
)
if %ERRORLEVEL% NEQ 0 (
    echo  [WARN] Some packages are missing. Running pip install now...
    if "!USE_VENV!"=="1" (
        call "%VENV_ACT%"
    )
    pip install -r "%BACKEND%\requirements.txt"
    if %ERRORLEVEL% NEQ 0 (
        echo  [ERROR] pip install failed. Run SETUP.bat first.
        pause
        exit /b 1
    )
    echo  [OK] All packages installed.
) else (
    echo  [OK] Flask, SpaCy, Sentence-Transformers all found.
)

:: ── SpaCy model ────────────────────────────────────────────────
if "!USE_VENV!"=="1" (
    "%VENV_PY%" -c "import spacy; spacy.load('en_core_web_sm')" >nul 2>&1
) else (
    python -c "import spacy; spacy.load('en_core_web_sm')" >nul 2>&1
)
if %ERRORLEVEL% NEQ 0 (
    echo  [DOWNLOAD] SpaCy model not found. Downloading en_core_web_sm...
    if "!USE_VENV!"=="1" (
        call "%VENV_ACT%"
    )
    python -m spacy download en_core_web_sm
    if %ERRORLEVEL% NEQ 0 (
        echo  [WARN] SpaCy model download failed. API will run with limited NLP.
    ) else (
        echo  [OK] SpaCy model ready.
    )
) else (
    echo  [OK] SpaCy en_core_web_sm model found.
)
echo.


:: ==============================================================
::  SECTION 3 — Configure .env
:: ==============================================================
echo  [2/6] Checking API environment configuration...
echo.

if not exist "%BACKEND%\.env" (
    if exist "%BACKEND%\.env.example" (
        copy "%BACKEND%\.env.example" "%BACKEND%\.env" >nul
        echo  [OK] Created backend\.env from template.
    ) else (
        :: Create minimal .env inline
        (
            echo FLASK_ENV=development
            echo SECRET_KEY=auto-generated-change-me
            echo MONGO_URI=mongodb://localhost:27017/resume_checker
        ) > "%BACKEND%\.env"
        echo  [OK] Created minimal backend\.env.
    )
) else (
    echo  [OK] backend\.env exists.
)

:: Create uploads folder
if not exist "%BACKEND%\uploads" mkdir "%BACKEND%\uploads"
echo  [OK] uploads/ directory ready.
echo.


:: ==============================================================
::  SECTION 4 — Start MongoDB
:: ==============================================================
echo  [3/6] Checking MongoDB...
echo.

:: Check if MongoDB is already running (port 27017 in use)
netstat -an 2>nul | findstr ":27017" | findstr "LISTENING" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [OK] MongoDB is already running on port 27017.
    goto :MONGO_READY
)

:: Try starting as Windows service
sc query MongoDB >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [START] Starting MongoDB Windows service...
    net start MongoDB >nul 2>&1
    timeout /t 3 /nobreak >nul
    netstat -an 2>nul | findstr ":27017" | findstr "LISTENING" >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        echo  [OK] MongoDB service started.
        goto :MONGO_READY
    )
)

:: Try starting mongod directly
mongod --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [START] Starting mongod in background...
    if not exist "C:\data\db" mkdir "C:\data\db"
    start "MongoDB" /min cmd /c "mongod --dbpath C:\data\db --port 27017 >> "%LOG_DIR%\mongodb.log" 2>&1"
    echo  [OK] mongod launched. Log: %LOG_DIR%\mongodb.log
    timeout /t 4 /nobreak >nul
    goto :MONGO_READY
)

:: Try via Docker
docker --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    docker ps --filter "name=resume_mongo" --format "{{.Names}}" 2>nul | findstr "resume_mongo" >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        echo  [DOCKER] Starting MongoDB container...
        docker run -d --name resume_mongo -p 27017:27017 mongo:7 >nul 2>&1
        if %ERRORLEVEL% EQU 0 (
            echo  [OK] MongoDB Docker container started.
            timeout /t 5 /nobreak >nul
            goto :MONGO_READY
        )
    ) else (
        docker start resume_mongo >nul 2>&1
        echo  [OK] MongoDB Docker container re-started.
        timeout /t 3 /nobreak >nul
        goto :MONGO_READY
    )
)

echo  [WARN] Could not start MongoDB automatically.
echo  The API will start but database operations will fail.
echo  Install MongoDB via SETUP-DATABASES.bat first.
echo.

:MONGO_READY
echo.


:: ==============================================================
::  SECTION 5 — Kill anything already using API port
:: ==============================================================
echo  [4/6] Checking port %API_PORT% availability...
echo.

netstat -ano 2>nul | findstr ":%API_PORT%" | findstr "LISTENING" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [WARN] Port %API_PORT% is already in use.
    for /f "tokens=5" %%P in ('netstat -ano 2^>nul ^| findstr ":%API_PORT%" ^| findstr "LISTENING"') do (
        set "OLD_PID=%%P"
    )
    set /p KILL_OLD="  Kill existing process on port %API_PORT% (PID !OLD_PID!)? (Y/N): "
    if /i "!KILL_OLD!"=="Y" (
        taskkill /PID !OLD_PID! /F >nul 2>&1
        echo  [OK] Killed PID !OLD_PID!.
        timeout /t 2 /nobreak >nul
    ) else (
        echo  [INFO] Port conflict not resolved. API may fail to start.
    )
) else (
    echo  [OK] Port %API_PORT% is free.
)
echo.


:: ==============================================================
::  SECTION 6 — Launch API
:: ==============================================================
echo  [5/6] Launching Flask API...
echo.

cd /d "%BACKEND%"
if "!USE_VENV!"=="1" call "%VENV_ACT%"

if /i "!RUN_MODE!"=="P" (
    :: ── Production: Gunicorn ────────────────────────────────────
    echo  [MODE] Production mode - Gunicorn WSGI server
    echo  [INFO] Workers: 4  |  Port: %API_PORT%  |  Timeout: 120s
    echo.

    :: Check gunicorn available
    gunicorn --version >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        echo  [INSTALL] Installing gunicorn...
        pip install gunicorn
    )

    start "Flask API [Production]" cmd /k ^
        "cd /d "%BACKEND%" && call "%VENV_ACT%" 2>nul & ^
        gunicorn --bind 0.0.0.0:%API_PORT% --workers 4 --timeout 120 ^
        --access-logfile "%LOG_DIR%\api_access.log" ^
        --error-logfile "%LOG_DIR%\api_error.log" ^
        "app:create_app()""

    echo  [OK] Gunicorn started in new window.
    echo  [LOG] Access log : %LOG_DIR%\api_access.log
    echo  [LOG] Error  log : %LOG_DIR%\api_error.log

) else (
    :: ── Development: Flask dev server ────────────────────────────
    echo  [MODE] Development mode - Flask dev server (auto-reload enabled)
    echo  [INFO] Debug: ON  |  Port: %API_PORT%  |  Host: 0.0.0.0
    echo.

    start "Flask API [Development]" cmd /k ^
        "cd /d "%BACKEND%" && call "%VENV_ACT%" 2>nul & ^
        set FLASK_ENV=development && set FLASK_DEBUG=1 && ^
        python app.py"

    echo  [OK] Flask dev server started in new window.
)
echo.


:: ==============================================================
::  SECTION 7 — Launch React Frontend (Full Stack / F mode)
:: ==============================================================
if /i "!RUN_MODE!"=="F" (
    echo  [6/6] Launching React Frontend...
    echo.

    if not exist "%FRONTEND%\node_modules" (
        echo  [INSTALL] node_modules not found. Running npm install...
        cd /d "%FRONTEND%"
        call npm install
        if %ERRORLEVEL% NEQ 0 (
            echo  [WARN] npm install failed. Frontend may not start.
        )
    ) else (
        echo  [OK] node_modules found.
    )

    :: Check for frontend .env
    if not exist "%FRONTEND%\.env" (
        if exist "%FRONTEND%\.env.example" (
            copy "%FRONTEND%\.env.example" "%FRONTEND%\.env" >nul
            echo  [OK] Created frontend\.env from template.
        )
    )

    start "React Frontend" cmd /k "cd /d "%FRONTEND%" && npm start"
    echo  [OK] React frontend started in new window on port %REACT_PORT%.
    echo.
) else if /i "!RUN_MODE!"=="D" (
    echo  [6/6] API-only mode — skipping React frontend.
    echo.
) else if /i "!RUN_MODE!"=="P" (
    echo  [6/6] API-only (Production) — skipping React frontend.
    echo.
) else if /i "!RUN_MODE!"=="A" (
    echo  [6/6] API-only mode — skipping React frontend.
    echo.
)


:: ==============================================================
::  HEALTH CHECK — Verify API responds
:: ==============================================================
echo  Waiting for API to start (10 seconds)...
timeout /t 10 /nobreak >nul

echo.
echo  [HEALTH CHECK] Testing API endpoints...
echo.

:: Use PowerShell to hit the health endpoint
powershell -NoProfile -Command ^
    "try { " ^
    "  $r = Invoke-WebRequest -Uri 'http://localhost:%API_PORT%/api/health' -UseBasicParsing -TimeoutSec 10; " ^
    "  Write-Host '  [OK] GET /api/health         ->  ' $r.StatusCode $r.Content; " ^
    "} catch { Write-Host '  [FAIL] API not responding yet. It may still be loading models (~30s first run).' }"

echo.

:: Show all available API endpoints
echo  ──────────────────────────────────────────────────────────
echo   Available API Endpoints:
echo  ──────────────────────────────────────────────────────────
echo.
echo    Health Check
echo      GET  http://localhost:%API_PORT%/api/health
echo.
echo    Resume Endpoints
echo      POST   http://localhost:%API_PORT%/api/resume/upload
echo      GET    http://localhost:%API_PORT%/api/resume/list
echo      GET    http://localhost:%API_PORT%/api/resume/^<id^>
echo      DELETE http://localhost:%API_PORT%/api/resume/^<id^>
echo.
echo    Analysis Endpoints
echo      POST   http://localhost:%API_PORT%/api/analysis/score
echo      GET    http://localhost:%API_PORT%/api/analysis/history
echo.
echo    Example curl commands:
echo      curl http://localhost:%API_PORT%/api/health
echo      curl -X POST http://localhost:%API_PORT%/api/analysis/score ^
echo           -H "Content-Type: application/json" ^
echo           -d "{\"resume_text\":\"...\",\"job_description\":\"...\"}"
echo  ──────────────────────────────────────────────────────────
echo.


:: ==============================================================
::  OPEN IN BROWSER
:: ==============================================================
set /p OPEN_BROWSER="Open API health check in browser? (Y/N): "
if /i "!OPEN_BROWSER!"=="Y" (
    start http://localhost:%API_PORT%/api/health
    if /i "!RUN_MODE!"=="F" (
        timeout /t 2 /nobreak >nul
        start http://localhost:%REACT_PORT%
    )
)
echo.


:: ==============================================================
::  FINAL SUMMARY
:: ==============================================================
echo.
echo  ============================================================
echo   API HOST SETUP COMPLETE!
echo  ============================================================
echo.
if /i "!RUN_MODE!"=="P" (
    echo   Mode      : Production ^(Gunicorn - 4 workers^)
) else (
    echo   Mode      : Development ^(Flask auto-reload^)
)
echo.
echo   Flask API : http://localhost:%API_PORT%/api/health
if /i "!RUN_MODE!"=="F" (
echo   React UI  : http://localhost:%REACT_PORT%
)
echo   MongoDB   : mongodb://localhost:27017/resume_checker
echo   Logs      : %LOG_DIR%\
echo.
echo   To stop:  Run STOP-APP.bat
echo             or close the API terminal window
echo  ============================================================
echo.

endlocal
pause
