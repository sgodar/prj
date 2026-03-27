@echo off
setlocal EnableDelayedExpansion
:: ==============================================================
::  AI Resume Checker - Windows Setup Script
::  - Auto-detects Python, Node.js, MongoDB and fixes PATH
::  - Sets all required environment variables permanently (setx)
::  - Supports Docker Compose path OR manual Python+Node path
::  Run as Administrator for system-wide PATH changes.
:: ==============================================================

title AI Resume Checker - Setup
color 0A
echo.
echo  ============================================================
echo   AI Resume Checker - Automated Windows Setup
echo  ============================================================
echo.

cd /d "%~dp0"

:: ==============================================================
:: STEP ENV — Auto-detect tools and fix PATH + set env variables
:: ==============================================================
echo [ENV] Checking and auto-configuring PATH and environment...
echo.

:: ── AUTO-FIND PYTHON ──────────────────────────────────────────
python --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [PATH] Python not in PATH. Searching common locations...
    set "PYTHON_FOUND=0"
    for %%P in (
        "%LOCALAPPDATA%\Programs\Python\Python313"
        "%LOCALAPPDATA%\Programs\Python\Python312"
        "%LOCALAPPDATA%\Programs\Python\Python311"
        "%LOCALAPPDATA%\Programs\Python\Python310"
        "C:\Python313"
        "C:\Python312"
        "C:\Python311"
        "C:\Python310"
        "%ProgramFiles%\Python313"
        "%ProgramFiles%\Python312"
        "%ProgramFiles%\Python311"
        "%ProgramFiles%\Python310"
    ) do (
        if "!PYTHON_FOUND!"=="0" (
            if exist "%%~P\python.exe" (
                echo  [PATH] Found Python at %%~P
                set "PATH=%%~P;%%~P\Scripts;%PATH%"
                setx PATH "%%~P;%%~P\Scripts;%PATH%" /M >nul 2>&1
                if %ERRORLEVEL% NEQ 0 (
                    setx PATH "%%~P;%%~P\Scripts;%PATH%" >nul 2>&1
                )
                echo  [OK]   Python added to PATH permanently.
                set "PYTHON_FOUND=1"
            )
        )
    )
    if "!PYTHON_FOUND!"=="0" (
        echo  [WARN] Python not found in common locations.
        echo         Install from https://www.python.org/downloads/
        echo         Check "Add Python to PATH" during install.
    )
) else (
    for /f "tokens=*" %%i in ('python --version 2^>^&1') do echo  [OK] %%i already in PATH.
)

:: ── AUTO-FIND NODE.JS ─────────────────────────────────────────
node --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [PATH] Node.js not in PATH. Searching common locations...
    set "NODE_FOUND=0"
    for %%N in (
        "%ProgramFiles%\nodejs"
        "%ProgramFiles(x86)%\nodejs"
        "%APPDATA%\nvm\current"
        "%LOCALAPPDATA%\Programs\nodejs"
    ) do (
        if "!NODE_FOUND!"=="0" (
            if exist "%%~N\node.exe" (
                echo  [PATH] Found Node.js at %%~N
                set "PATH=%%~N;%PATH%"
                setx PATH "%%~N;%PATH%" /M >nul 2>&1
                if %ERRORLEVEL% NEQ 0 (
                    setx PATH "%%~N;%PATH%" >nul 2>&1
                )
                echo  [OK]   Node.js added to PATH permanently.
                set "NODE_FOUND=1"
            )
        )
    )
    if "!NODE_FOUND!"=="0" (
        echo  [WARN] Node.js not found. Install LTS from https://nodejs.org/
    )
) else (
    for /f "tokens=*" %%i in ('node --version 2^>^&1') do echo  [OK] Node.js %%i already in PATH.
)

:: ── AUTO-FIND MONGODB ─────────────────────────────────────────
mongod --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [PATH] MongoDB not in PATH. Searching common locations...
    set "MONGO_FOUND=0"
    for %%M in (
        "%ProgramFiles%\MongoDB\Server\8.0\bin"
        "%ProgramFiles%\MongoDB\Server\7.0\bin"
        "%ProgramFiles%\MongoDB\Server\6.0\bin"
        "%ProgramFiles%\MongoDB\Server\5.0\bin"
        "C:\MongoDB\bin"
    ) do (
        if "!MONGO_FOUND!"=="0" (
            if exist "%%~M\mongod.exe" (
                echo  [PATH] Found MongoDB at %%~M
                set "PATH=%%~M;%PATH%"
                setx PATH "%%~M;%PATH%" /M >nul 2>&1
                if %ERRORLEVEL% NEQ 0 (
                    setx PATH "%%~M;%PATH%" >nul 2>&1
                )
                echo  [OK]   MongoDB added to PATH permanently.
                set "MONGO_FOUND=1"
            )
        )
    )
    if "!MONGO_FOUND!"=="0" (
        echo  [INFO] MongoDB not found locally (will configure via Atlas or Docker).
    )
) else (
    echo  [OK] MongoDB already in PATH.
)

:: ── SET APPLICATION ENVIRONMENT VARIABLES ────────────────────
echo.
echo  [ENV] Setting application environment variables...

:: FLASK environment
setx FLASK_ENV "development" >nul 2>&1
setx FLASK_PORT "5000" >nul 2>&1
set  FLASK_ENV=development
set  FLASK_PORT=5000
echo  [OK] FLASK_ENV=development
echo  [OK] FLASK_PORT=5000

:: MongoDB URI (user-level — override in backend\.env for production)
setx MONGO_URI "mongodb://localhost:27017/resume_checker" >nul 2>&1
set  MONGO_URI=mongodb://localhost:27017/resume_checker
echo  [OK] MONGO_URI=mongodb://localhost:27017/resume_checker

:: React API URL
setx REACT_APP_API_URL "http://localhost:5000/api" >nul 2>&1
set  REACT_APP_API_URL=http://localhost:5000/api
echo  [OK] REACT_APP_API_URL=http://localhost:5000/api

:: Project root (useful for scripts)
setx RESUME_CHECKER_HOME "%~dp0" >nul 2>&1
set  RESUME_CHECKER_HOME=%~dp0
echo  [OK] RESUME_CHECKER_HOME=%~dp0

echo.
echo  [OK] Environment variables configured (user-level, permanent).
echo  Note: Open a new terminal after setup for PATH changes to take effect.
echo.

:: Enable delayed variable expansion for PATH search loops above
:: (re-check after setx changes — new terminal required for full effect)

:: ==============================================================
:: STEP 0 — Detect Docker and offer the fast path
:: ==============================================================
echo [0/1] Checking for Docker...
echo.

docker --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [INFO] Docker Desktop is NOT installed or not running.
    echo  Proceeding with manual setup (Python + Node + MongoDB).
    echo.
    goto :MANUAL_SETUP
)

:: Docker is present — check Docker Compose
docker compose version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    docker-compose --version >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        echo  [WARNING] Docker found but Docker Compose is unavailable.
        echo  Proceeding with manual setup.
        echo.
        goto :MANUAL_SETUP
    )
)

for /f "tokens=*" %%i in ('docker --version 2^>^&1') do echo  [OK] %%i
echo.
echo  Docker Desktop is installed!
echo.
echo  ============================================================
echo   Setup Method — Choose One:
echo.
echo    [D]  Docker Compose (RECOMMENDED)
echo         Starts MongoDB + Flask + React automatically.
echo         No Python/Node installs needed.
echo.
echo    [M]  Manual Setup
echo         Install Python venv, npm packages, SpaCy model.
echo         Requires Python 3.10+, Node.js 18+, MongoDB.
echo  ============================================================
echo.
set /p SETUP_CHOICE="Enter choice (D or M): "
echo.

if /i "%SETUP_CHOICE%"=="D" goto :DOCKER_SETUP
if /i "%SETUP_CHOICE%"=="M" goto :MANUAL_SETUP

echo  Invalid choice. Defaulting to Docker setup.
goto :DOCKER_SETUP


:: ==============================================================
:DOCKER_SETUP
:: ==============================================================
echo  ============================================================
echo   DOCKER COMPOSE SETUP
echo  ============================================================
echo.

:: Verify Docker daemon is running
docker info >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] Docker Desktop is installed but not running.
    echo  Please start Docker Desktop and try again.
    echo.
    pause
    exit /b 1
)
echo  [OK] Docker daemon is running.
echo.

:: Create .env files if missing (containers need them baked in)
echo  Configuring environment files...

if exist "backend\.env" (
    echo  [OK] backend\.env already exists.
) else (
    copy "backend\.env.example" "backend\.env" >nul
    echo  [OK] Created backend\.env from template.
)

if exist "frontend\.env" (
    echo  [OK] frontend\.env already exists.
) else (
    copy "frontend\.env.example" "frontend\.env" >nul
    echo  [OK] Created frontend\.env from template.
)
echo.

:: Pull latest base images silently
echo  Pulling base images (mongo:7, python, node)...
docker compose pull --quiet 2>nul || docker-compose pull --quiet 2>nul
echo.

:: Build and start all services
echo  Building and starting all services...
echo  (This will take several minutes on first run — PyTorch + SpaCy are large.)
echo.

docker compose up --build -d 2>nul
if %ERRORLEVEL% NEQ 0 (
    docker-compose up --build -d
    if %ERRORLEVEL% NEQ 0 (
        echo.
        echo  [ERROR] docker-compose up failed.
        echo  Check Docker Desktop is running and docker-compose.yml exists.
        pause
        exit /b 1
    )
)

echo.
echo  Waiting for services to become healthy...
timeout /t 15 /nobreak >nul

:: Check containers are running
echo.
echo  Container status:
docker compose ps 2>nul || docker-compose ps
echo.

echo  ============================================================
echo   DOCKER SETUP COMPLETE!
echo  ============================================================
echo.
echo   Services running:
echo     MongoDB   →  localhost:27017
echo     Backend   →  http://localhost:5000/api/health
echo     Frontend  →  http://localhost:3000
echo.
echo   Useful commands:
echo     View logs :  docker compose logs -f
echo     Stop all  :  docker compose down
echo     Restart   :  docker compose restart
echo.
echo   Opening browser...
timeout /t 3 /nobreak >nul
start http://localhost:3000
echo  ============================================================
echo.
pause
exit /b 0


:: ==============================================================
:MANUAL_SETUP
:: ==============================================================
echo  ============================================================
echo   MANUAL SETUP  (Python + Node.js + MongoDB)
echo  ============================================================
echo.

:: --------------------------------------------------
:: 1. Check Prerequisites
:: --------------------------------------------------
echo [1/8] Checking prerequisites...
echo.

:: Check Python
python --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] Python is NOT installed.
    echo  Please install Python 3.10+ from https://www.python.org/downloads/
    echo  IMPORTANT: Check "Add Python to PATH" during installation.
    echo.
    pause
    exit /b 1
) else (
    for /f "tokens=*" %%i in ('python --version 2^>^&1') do echo  [OK] %%i found
)

:: Check pip
pip --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] pip is NOT installed. Reinstall Python with pip included.
    pause
    exit /b 1
) else (
    echo  [OK] pip found
)

:: Check Node.js
node --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] Node.js is NOT installed.
    echo  Please install Node.js 18+ from https://nodejs.org/
    echo.
    pause
    exit /b 1
) else (
    for /f "tokens=*" %%i in ('node --version 2^>^&1') do echo  [OK] Node.js %%i found
)

:: Check npm
npm --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] npm is NOT installed.
    pause
    exit /b 1
) else (
    for /f "tokens=*" %%i in ('npm --version 2^>^&1') do echo  [OK] npm %%i found
)

echo.
echo  All core prerequisites found.
echo.

:: --------------------------------------------------
:: 2. Check MongoDB
:: --------------------------------------------------
echo [2/8] Checking MongoDB...

mongod --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [WARNING] MongoDB is not installed or not in PATH.
    echo.
    echo  Options:
    echo    A) Install MongoDB Community:
    echo       https://www.mongodb.com/try/download/community
    echo    B) Use MongoDB Atlas (cloud):
    echo       https://www.mongodb.com/atlas
    echo    C) Use Docker for MongoDB only:
    echo       docker run -d -p 27017:27017 --name resume_mongo mongo:7
    echo.
    echo  The app expects: mongodb://localhost:27017/resume_checker
    echo  You can change this in backend\.env after setup.
    echo.
    set /p MONGO_CONTINUE="Continue setup without MongoDB? (Y/N): "
    if /i "%MONGO_CONTINUE%" NEQ "Y" (
        echo  Setup cancelled. Install MongoDB first.
        pause
        exit /b 1
    )
) else (
    echo  [OK] MongoDB found
)
echo.

:: --------------------------------------------------
:: 3. Setup Backend - Virtual Environment
:: --------------------------------------------------
echo [3/8] Setting up Python virtual environment...
echo.

cd /d "%~dp0backend"

if exist "venv" (
    echo  [OK] Virtual environment already exists. Skipping creation.
) else (
    echo  Creating virtual environment...
    python -m venv venv
    if %ERRORLEVEL% NEQ 0 (
        echo  [ERROR] Failed to create virtual environment.
        pause
        exit /b 1
    )
    echo  [OK] Virtual environment created.
)
echo.

:: --------------------------------------------------
:: 4. Install Backend Dependencies
:: --------------------------------------------------
echo [4/8] Installing Python dependencies (this may take several minutes)...
echo.

call venv\Scripts\activate.bat

python -m pip install --upgrade pip >nul 2>&1

pip install -r requirements.txt
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo  [ERROR] Failed to install some Python packages.
    echo  Try running manually: pip install -r requirements.txt
    pause
    exit /b 1
)
echo.
echo  [OK] Python dependencies installed.
echo.

:: --------------------------------------------------
:: 5. Download SpaCy Language Model
:: --------------------------------------------------
echo [5/8] Downloading SpaCy English language model...
echo.

python -m spacy download en_core_web_sm
if %ERRORLEVEL% NEQ 0 (
    echo  [WARNING] SpaCy model download failed. Try manually:
    echo  python -m spacy download en_core_web_sm
) else (
    echo  [OK] SpaCy model downloaded.
)
echo.

:: --------------------------------------------------
:: 6. Configure Backend Environment
:: --------------------------------------------------
echo [6/8] Configuring backend environment...
echo.

if exist ".env" (
    echo  [OK] backend\.env already exists. Skipping.
) else (
    copy .env.example .env >nul
    echo  [OK] Created backend\.env from template.
    echo  Edit backend\.env to customize MongoDB URI or secret key.
)

if not exist "uploads" mkdir uploads
echo  [OK] uploads/ directory ready.
echo.

:: --------------------------------------------------
:: 7. Install Frontend Dependencies
:: --------------------------------------------------
echo [7/8] Installing frontend dependencies...
echo.

cd /d "%~dp0frontend"

if exist ".env" (
    echo  [OK] frontend\.env already exists.
) else (
    copy .env.example .env >nul
    echo  [OK] Created frontend\.env from template.
)

echo  Running npm install (this may take a few minutes)...
call npm install
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] npm install failed.
    echo  Try running manually: cd frontend ^& npm install
    pause
    exit /b 1
)
echo.
echo  [OK] Frontend dependencies installed.
echo.

:: --------------------------------------------------
:: 8. Setup Complete
:: --------------------------------------------------
cd /d "%~dp0"

echo.
echo  ============================================================
echo   MANUAL SETUP COMPLETE!
echo  ============================================================
echo.
echo  To start the application:
echo.
echo    1) Start MongoDB (if not running as a service):
echo       mongod
echo.
echo    2) Start the backend (new terminal):
echo       cd backend
echo       venv\Scripts\activate
echo       python app.py
echo.
echo    3) Start the frontend (another terminal):
echo       cd frontend
echo       npm start
echo.
echo    4) Open your browser:
echo       http://localhost:3000
echo.
echo  Or double-click START-APP.bat for one-click launch!
echo  ============================================================
echo.
pause
