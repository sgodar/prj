@echo off
setlocal EnableDelayedExpansion
:: ==============================================================
::  AI Resume Checker — INSTALL-ALL.bat
::  One-click complete setup for a fresh Windows machine.
::
::  What this script does (in order):
::    [0]  Check for required tools (Python, Node.js)
::    [1]  Auto-detect and fix PATH for Python / Node / MongoDB
::    [2]  Set all application environment variables (setx)
::    [3]  Download and install MongoDB 7 (if not present)
::    [4]  Download and install PostgreSQL 16 (if not present)
::    [5]  Create PostgreSQL project database and tables
::    [6]  Create Python virtual environment
::    [7]  pip install -r requirements.txt (Flask, SpaCy, PyTorch...)
::    [8]  Download SpaCy en_core_web_sm language model
::    [9]  Pre-download Sentence-Transformer model (all-MiniLM-L6-v2)
::    [10] npm install (React, Axios, react-dropzone...)
::    [11] Create .env configuration files
::    [12] Optionally build and run Docker containers
::    [13] Launch Flask API + React frontend
::
::  Run as Administrator for system-wide PATH and service setup.
:: ==============================================================

title AI Resume Checker - Complete Install
color 0A

echo.
echo  ================================================================
echo   AI Resume Checker ^| Complete One-Click Setup
echo   React . Flask . SpaCy . Transformers . MongoDB . PostgreSQL
echo  ================================================================
echo.

:: ── Project paths ─────────────────────────────────────────────
set "ROOT=%~dp0"
set "BACKEND=%ROOT%backend"
set "FRONTEND=%ROOT%frontend"
set "VENV=%BACKEND%\venv"
set "VENV_PY=%VENV%\Scripts\python.exe"
set "VENV_ACT=%VENV%\Scripts\activate.bat"
set "LOG_DIR=%ROOT%logs"
set "DL_DIR=%ROOT%db_installers"
set "API_PORT=5000"
set "REACT_PORT=3000"

:: ── Default PostgreSQL password ────────────────────────────────
set "PG_PASSWORD=postgres"

:: ── Create working directories ─────────────────────────────────
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"
if not exist "%DL_DIR%" mkdir "%DL_DIR%"

:: ── Check Admin status ─────────────────────────────────────────
net session >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [WARN] Not running as Administrator.
    echo  Some steps (service installs, PATH changes) may not fully apply.
    echo  For best results: right-click INSTALL-ALL.bat ^> Run as administrator
    echo.
    set /p CONTINUE_AS_USER="Continue as standard user? (Y/N): "
    if /i "!CONTINUE_AS_USER!" NEQ "Y" exit /b 1
    echo.
)

echo  Project root : %ROOT%
echo  Backend      : %BACKEND%
echo  Frontend     : %FRONTEND%
echo  Logs         : %LOG_DIR%
echo.


:: ================================================================
::  STEP 0 — Check prerequisite tools
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 0/13]  Checking required tools
echo  ──────────────────────────────────────────────────────────────
echo.

set "PYTHON_OK=0"
set "NODE_OK=0"

python --version >nul 2>&1
if %ERRORLEVEL% EQU 0 ( set "PYTHON_OK=1" )

node --version >nul 2>&1
if %ERRORLEVEL% EQU 0 ( set "NODE_OK=1" )

if "!PYTHON_OK!"=="0" (
    echo  [REQUIRED] Python 3.10+ is not installed.
    echo.
    echo  Download from: https://www.python.org/downloads/
    echo  IMPORTANT: Check "Add Python to PATH" during installation.
    echo.
    set /p OPEN_PY="Open Python download page in browser? (Y/N): "
    if /i "!OPEN_PY!"=="Y" start https://www.python.org/downloads/
    echo.
    echo  Install Python, then re-run this script.
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('python --version 2^>^&1') do echo  [OK] %%v

if "!NODE_OK!"=="0" (
    echo  [REQUIRED] Node.js 18+ is not installed.
    echo.
    echo  Download from: https://nodejs.org/  (choose LTS)
    echo.
    set /p OPEN_NODE="Open Node.js download page in browser? (Y/N): "
    if /i "!OPEN_NODE!"=="Y" start https://nodejs.org/
    echo.
    echo  Install Node.js, then re-run this script.
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('node --version 2^>^&1') do echo  [OK] Node.js %%v
for /f "tokens=*" %%v in ('npm --version 2^>^&1') do echo  [OK] npm %%v
echo.


:: ================================================================
::  STEP 1 — Auto-detect tools and fix PATH
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 1/13]  Auto-configuring PATH for all tools
echo  ──────────────────────────────────────────────────────────────
echo.

:: ── Python PATH ────────────────────────────────────────────────
python --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    for %%P in (
        "%LOCALAPPDATA%\Programs\Python\Python313"
        "%LOCALAPPDATA%\Programs\Python\Python312"
        "%LOCALAPPDATA%\Programs\Python\Python311"
        "%LOCALAPPDATA%\Programs\Python\Python310"
        "C:\Python313" "C:\Python312" "C:\Python311" "C:\Python310"
        "%ProgramFiles%\Python313" "%ProgramFiles%\Python312"
        "%ProgramFiles%\Python311" "%ProgramFiles%\Python310"
    ) do (
        if exist "%%~P\python.exe" (
            set "PATH=%%~P;%%~P\Scripts;!PATH!"
            setx PATH "%%~P;%%~P\Scripts;!PATH!" /M >nul 2>&1
            if !ERRORLEVEL! NEQ 0 setx PATH "%%~P;%%~P\Scripts;!PATH!" >nul 2>&1
            echo  [PATH] Python found and added: %%~P
            goto :PYTHON_PATH_DONE
        )
    )
)
echo  [OK] Python in PATH.
:PYTHON_PATH_DONE

:: ── Node.js PATH ───────────────────────────────────────────────
node --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    for %%N in (
        "%ProgramFiles%\nodejs"
        "%ProgramFiles(x86)%\nodejs"
        "%APPDATA%\nvm\current"
        "%LOCALAPPDATA%\Programs\nodejs"
    ) do (
        if exist "%%~N\node.exe" (
            set "PATH=%%~N;!PATH!"
            setx PATH "%%~N;!PATH!" /M >nul 2>&1
            if !ERRORLEVEL! NEQ 0 setx PATH "%%~N;!PATH!" >nul 2>&1
            echo  [PATH] Node.js found and added: %%~N
            goto :NODE_PATH_DONE
        )
    )
)
echo  [OK] Node.js in PATH.
:NODE_PATH_DONE
echo.


:: ================================================================
::  STEP 2 — Set application environment variables
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 2/13]  Setting permanent environment variables
echo  ──────────────────────────────────────────────────────────────
echo.

:: Flask
setx FLASK_ENV "development" >nul 2>&1
setx FLASK_PORT "5000" >nul 2>&1
set  FLASK_ENV=development
set  FLASK_PORT=5000
echo  [ENV] FLASK_ENV=development
echo  [ENV] FLASK_PORT=5000

:: MongoDB
setx MONGO_URI "mongodb://localhost:27017/resume_checker" >nul 2>&1
set  MONGO_URI=mongodb://localhost:27017/resume_checker
echo  [ENV] MONGO_URI=mongodb://localhost:27017/resume_checker

:: React
setx REACT_APP_API_URL "http://localhost:5000/api" >nul 2>&1
set  REACT_APP_API_URL=http://localhost:5000/api
echo  [ENV] REACT_APP_API_URL=http://localhost:5000/api

:: PostgreSQL
setx PGUSER "postgres" >nul 2>&1
setx PGPORT "5432" >nul 2>&1
setx PGDATABASE "resume_checker_pg" >nul 2>&1
set  PGUSER=postgres
set  PGPORT=5432
set  PGDATABASE=resume_checker_pg
echo  [ENV] PGUSER=postgres  PGPORT=5432  PGDATABASE=resume_checker_pg

:: Project home
setx RESUME_CHECKER_HOME "%ROOT%" >nul 2>&1
set  RESUME_CHECKER_HOME=%ROOT%
echo  [ENV] RESUME_CHECKER_HOME=%ROOT%
echo.


:: ================================================================
::  STEP 3 — MongoDB: download and install if needed
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 3/13]  MongoDB 7 — Download ^& Install
echo  ──────────────────────────────────────────────────────────────
echo.

mongod --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%v in ('mongod --version 2^>^&1 ^| findstr /i "db version"') do echo  [OK] %%v  ^(already installed^)
    echo  Skipping MongoDB download.
) else (
    echo  [DOWNLOAD] Downloading MongoDB 7.0 Community Server (~500 MB)...
    set "MONGO_MSI=%DL_DIR%\mongodb-7.0-installer.msi"
    powershell -NoProfile -Command ^
        "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; " ^
        "try { Invoke-WebRequest -Uri 'https://fastdl.mongodb.org/windows/mongodb-windows-x86_64-7.0-latest-signed.msi' -OutFile '!MONGO_MSI!' -UseBasicParsing } " ^
        "catch { Write-Host '[ERROR]' $_.Exception.Message; exit 1 }"

    if exist "!MONGO_MSI!" (
        echo  [INSTALL] Installing MongoDB 7.0 silently...
        msiexec /i "!MONGO_MSI!" ^
            INSTALLLOCATION="C:\Program Files\MongoDB\Server\7.0" ^
            ADDLOCAL="ServerService,Client,MongoDBCompass" ^
            /qn /norestart /l*v "%LOG_DIR%\mongodb_install.log"
        timeout /t 5 /nobreak >nul

        :: Add to PATH
        if exist "C:\Program Files\MongoDB\Server\7.0\bin\mongod.exe" (
            set "MONGO_BIN=C:\Program Files\MongoDB\Server\7.0\bin"
            set "PATH=!MONGO_BIN!;!PATH!"
            setx PATH "!MONGO_BIN!;!PATH!" /M >nul 2>&1
            if !ERRORLEVEL! NEQ 0 setx PATH "!MONGO_BIN!;!PATH!" >nul 2>&1
            echo  [PATH] MongoDB added to PATH: !MONGO_BIN!
        )
        echo  [OK] MongoDB installed.
    ) else (
        echo  [WARN] MongoDB download failed. Install manually from:
        echo         https://www.mongodb.com/try/download/community
    )
)

:: Ensure data directory exists
if not exist "C:\data\db" mkdir "C:\data\db"
if not exist "C:\data\log" mkdir "C:\data\log"
echo  [OK] MongoDB data dir: C:\data\db
echo.


:: ================================================================
::  STEP 4 — PostgreSQL: download and install if needed
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 4/13]  PostgreSQL 16 — Download ^& Install
echo  ──────────────────────────────────────────────────────────────
echo.

psql --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%v in ('psql --version 2^>^&1') do echo  [OK] %%v  ^(already installed^)
    echo  Skipping PostgreSQL download.
) else (
    echo  Enter a password for the PostgreSQL 'postgres' user.
    set /p PG_PASSWORD="  Password [default: postgres]: "
    if "!PG_PASSWORD!"=="" set "PG_PASSWORD=postgres"
    echo.

    echo  [DOWNLOAD] Downloading PostgreSQL 16 installer (~300 MB)...
    set "PG_EXE=%DL_DIR%\postgresql-16-installer.exe"
    powershell -NoProfile -Command ^
        "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; " ^
        "try { Invoke-WebRequest -Uri 'https://get.enterprisedb.com/postgresql/postgresql-16.8-1-windows-x64.exe' -OutFile '!PG_EXE!' -UseBasicParsing } " ^
        "catch { Write-Host '[ERROR]' $_.Exception.Message; exit 1 }"

    if exist "!PG_EXE!" (
        echo  [INSTALL] Installing PostgreSQL 16 silently...
        "!PG_EXE!" --mode unattended --unattendedmodeui minimal ^
            --superpassword "!PG_PASSWORD!" --serverport 5432 ^
            --prefix "C:\Program Files\PostgreSQL\16" ^
            --datadir "C:\Program Files\PostgreSQL\16\data" ^
            --install_runtimes 0
        timeout /t 10 /nobreak >nul

        :: Add to PATH
        for %%V in (16 15 14) do (
            if exist "C:\Program Files\PostgreSQL\%%V\bin\psql.exe" (
                set "PG_BIN=C:\Program Files\PostgreSQL\%%V\bin"
                set "PATH=!PG_BIN!;!PATH!"
                setx PATH "!PG_BIN!;!PATH!" /M >nul 2>&1
                if !ERRORLEVEL! NEQ 0 setx PATH "!PG_BIN!;!PATH!" >nul 2>&1
                echo  [PATH] PostgreSQL %%V added to PATH: !PG_BIN!
                goto :PG_PATH_SET
            )
        )
        :PG_PATH_SET
        echo  [OK] PostgreSQL installed.
    ) else (
        echo  [WARN] PostgreSQL download failed. Install manually from:
        echo         https://www.postgresql.org/download/windows/
    )
)
echo.


:: ================================================================
::  STEP 5 — Create PostgreSQL database and tables
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 5/13]  PostgreSQL — Create database ^& tables
echo  ──────────────────────────────────────────────────────────────
echo.

:: Start PostgreSQL service
sc query postgresql-x64-16 >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    sc query postgresql-x64-16 | findstr "RUNNING" >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        net start postgresql-x64-16 >nul 2>&1
        timeout /t 3 /nobreak >nul
    )
    echo  [OK] PostgreSQL service running.
)

psql --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set "PGPASSWORD=!PG_PASSWORD!"

    :: Create database
    psql -U postgres -tc "SELECT 1 FROM pg_database WHERE datname='resume_checker_pg'" 2>nul | findstr "1" >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        psql -U postgres -c "CREATE DATABASE resume_checker_pg;" 2>nul
        echo  [OK] Database 'resume_checker_pg' created.
    ) else (
        echo  [OK] Database 'resume_checker_pg' already exists.
    )

    :: Create tables
    psql -U postgres -d resume_checker_pg -c "
        CREATE TABLE IF NOT EXISTS users (
            id SERIAL PRIMARY KEY, email VARCHAR(255) UNIQUE NOT NULL,
            name VARCHAR(255), created_at TIMESTAMP DEFAULT NOW());
        CREATE TABLE IF NOT EXISTS job_postings (
            id SERIAL PRIMARY KEY, title VARCHAR(255), company VARCHAR(255),
            description TEXT, created_by INTEGER REFERENCES users(id),
            created_at TIMESTAMP DEFAULT NOW());
        CREATE TABLE IF NOT EXISTS analysis_audit (
            id SERIAL PRIMARY KEY, user_id INTEGER REFERENCES users(id),
            resume_id VARCHAR(24), job_posting_id INTEGER REFERENCES job_postings(id),
            score NUMERIC(5,2), analyzed_at TIMESTAMP DEFAULT NOW());
        CREATE INDEX IF NOT EXISTS idx_audit_user ON analysis_audit(user_id);
        CREATE INDEX IF NOT EXISTS idx_audit_date ON analysis_audit(analyzed_at);
    " 2>nul
    if %ERRORLEVEL% EQU 0 (
        echo  [OK] Tables created: users, job_postings, analysis_audit
    ) else (
        echo  [WARN] Table creation had issues — may need to run manually.
    )
) else (
    echo  [SKIP] psql not accessible. Run SETUP-DATABASES.bat manually for DB setup.
)
echo.


:: ================================================================
::  STEP 6 — Python virtual environment
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 6/13]  Creating Python virtual environment
echo  ──────────────────────────────────────────────────────────────
echo.

cd /d "%BACKEND%"

if exist "%VENV_PY%" (
    echo  [OK] Virtual environment already exists. Skipping creation.
) else (
    python -m venv venv
    if %ERRORLEVEL% NEQ 0 (
        echo  [ERROR] Failed to create virtual environment.
        pause
        exit /b 1
    )
    echo  [OK] Virtual environment created at: %VENV%
)
echo.


:: ================================================================
::  STEP 7 — pip install all Python packages
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 7/13]  Installing Python packages
echo              Flask, SpaCy, PyTorch, Transformers, pymongo...
echo              (This may take 5-15 minutes on first install)
echo  ──────────────────────────────────────────────────────────────
echo.

call "%VENV_ACT%"

:: Upgrade pip first
python -m pip install --upgrade pip --quiet
echo  [OK] pip upgraded.

:: Install all project dependencies
pip install -r requirements.txt
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo  [ERROR] pip install failed for some packages.
    echo  Common fix — install PyTorch CPU-only (smaller, ~200 MB):
    echo    pip install torch --index-url https://download.pytorch.org/whl/cpu
    echo.
    set /p TRY_CPU="Try CPU-only PyTorch instead? (Y/N): "
    if /i "!TRY_CPU!"=="Y" (
        pip install torch --index-url https://download.pytorch.org/whl/cpu
        pip install -r requirements.txt --ignore-installed torch
    ) else (
        echo  Continuing — some features may not work. Fix manually and re-run.
    )
) else (
    echo  [OK] All Python packages installed successfully.
)
echo.


:: ================================================================
::  STEP 8 — Download SpaCy language model
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 8/13]  Downloading SpaCy en_core_web_sm model
echo  ──────────────────────────────────────────────────────────────
echo.

python -c "import spacy; spacy.load('en_core_web_sm')" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [OK] SpaCy en_core_web_sm already downloaded.
) else (
    python -m spacy download en_core_web_sm
    if %ERRORLEVEL% EQU 0 (
        echo  [OK] SpaCy model downloaded successfully.
    ) else (
        echo  [WARN] SpaCy model download failed.
        echo  Run manually: python -m spacy download en_core_web_sm
    )
)
echo.


:: ================================================================
::  STEP 9 — Pre-download Sentence-Transformer model
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 9/13]  Pre-downloading Sentence-Transformer model
echo              all-MiniLM-L6-v2 (~80 MB)
echo  ──────────────────────────────────────────────────────────────
echo.

python -c "from sentence_transformers import SentenceTransformer; SentenceTransformer('all-MiniLM-L6-v2'); print('[OK] Model ready.')"
if %ERRORLEVEL% NEQ 0 (
    echo  [WARN] Model pre-download failed. Will auto-download on first API request.
)
echo.


:: ================================================================
::  STEP 10 — npm install (React frontend)
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 10/13]  Installing Node.js packages (npm install)
echo               React, Axios, react-dropzone, react-toastify...
echo  ──────────────────────────────────────────────────────────────
echo.

cd /d "%FRONTEND%"
call npm install
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] npm install failed.
    echo  Try: cd frontend ^& npm install
    pause
    exit /b 1
)
echo  [OK] Node.js packages installed.
echo.


:: ================================================================
::  STEP 11 — Create .env configuration files
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 11/13]  Configuring .env files
echo  ──────────────────────────────────────────────────────────────
echo.

:: Backend .env
if exist "%BACKEND%\.env" (
    echo  [OK] backend\.env already exists.
    :: Ensure POSTGRES_URI is present
    findstr "POSTGRES_URI" "%BACKEND%\.env" >nul 2>&1
    if %ERRORLEVEL! NEQ 0 (
        echo.>> "%BACKEND%\.env"
        echo # PostgreSQL>> "%BACKEND%\.env"
        echo POSTGRES_URI=postgresql://postgres:!PG_PASSWORD!@localhost:5432/resume_checker_pg>> "%BACKEND%\.env"
        echo  [OK] Added POSTGRES_URI to backend\.env
    )
) else (
    (
        echo # Environment
        echo FLASK_ENV=development
        echo SECRET_KEY=change-this-to-a-secure-random-value
        echo.
        echo # MongoDB
        echo MONGO_URI=mongodb://localhost:27017/resume_checker
        echo.
        echo # PostgreSQL
        echo POSTGRES_URI=postgresql://postgres:!PG_PASSWORD!@localhost:5432/resume_checker_pg
    ) > "%BACKEND%\.env"
    echo  [OK] Created backend\.env
)

:: Frontend .env
if exist "%FRONTEND%\.env" (
    echo  [OK] frontend\.env already exists.
) else (
    echo REACT_APP_API_URL=http://localhost:5000/api > "%FRONTEND%\.env"
    echo  [OK] Created frontend\.env
)

:: Uploads folder
if not exist "%BACKEND%\uploads" mkdir "%BACKEND%\uploads"
echo  [OK] uploads/ directory ready.
echo.


:: ================================================================
::  STEP 12 — Docker (optional)
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 12/13]  Docker (optional)
echo  ──────────────────────────────────────────────────────────────
echo.

docker --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%v in ('docker --version 2^>^&1') do echo  [OK] Docker found: %%v
    echo.
    echo  Docker is available. You can run the full stack in containers:
    echo.
    set /p USE_DOCKER="  Build and run using Docker Compose instead? (Y/N): "
    if /i "!USE_DOCKER!"=="Y" (
        cd /d "%ROOT%"
        echo.
        echo  [DOCKER] Building and starting all containers...
        echo  (First build may take 10-20 minutes — downloading Python/Node images)
        echo.
        docker info >nul 2>&1
        if %ERRORLEVEL% NEQ 0 (
            echo  [ERROR] Docker Desktop is not running. Start it and try again.
        ) else (
            docker compose up --build -d 2>nul
            if %ERRORLEVEL% NEQ 0 docker-compose up --build -d
            echo.
            echo  Waiting for containers to start...
            timeout /t 20 /nobreak >nul
            echo.
            docker compose ps 2>nul || docker-compose ps
            echo.
            echo  [DOCKER] All services launched via Docker Compose.
            echo  Open: http://localhost:3000
            echo.
            start http://localhost:3000
            goto :DONE
        )
    ) else (
        echo  [INFO] Skipping Docker. Proceeding with direct launch.
    )
) else (
    echo  [INFO] Docker not installed. Skipping Docker step.
    echo  Get Docker Desktop from: https://www.docker.com/products/docker-desktop/
)
echo.


:: ================================================================
::  STEP 13 — Launch the application
:: ================================================================
echo  ──────────────────────────────────────────────────────────────
echo  [STEP 13/13]  Starting all services
echo  ──────────────────────────────────────────────────────────────
echo.

cd /d "%ROOT%"

:: ── Start MongoDB ──────────────────────────────────────────────
echo  [START] Starting MongoDB...
netstat -an 2>nul | findstr ":27017" | findstr "LISTENING" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [OK] MongoDB already running on port 27017.
) else (
    sc query MongoDB >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        net start MongoDB >nul 2>&1
        echo  [OK] MongoDB service started.
    ) else (
        mongod --version >nul 2>&1
        if %ERRORLEVEL% EQU 0 (
            start "MongoDB" /min cmd /c "mongod --dbpath C:\data\db --port 27017 >> "%LOG_DIR%\mongodb.log" 2>&1"
            echo  [OK] mongod launched ^(log: %LOG_DIR%\mongodb.log^)
        ) else (
            echo  [WARN] MongoDB not found. Ensure it was installed in Step 3.
        )
    )
)
timeout /t 3 /nobreak >nul
echo.

:: ── Start Flask API ────────────────────────────────────────────
echo  [START] Starting Flask API on port %API_PORT%...
start "Flask API" cmd /k "cd /d "%BACKEND%" && call "%VENV_ACT%" && set FLASK_ENV=development && set FLASK_DEBUG=1 && python app.py"
echo  [OK] Flask API started in new window.
echo.

:: ── Start React frontend ───────────────────────────────────────
echo  [START] Starting React frontend on port %REACT_PORT%...
start "React Frontend" cmd /k "cd /d "%FRONTEND%" && npm start"
echo  [OK] React frontend started in new window.
echo.

:: ── Wait and run health check ──────────────────────────────────
echo  Waiting 15 seconds for services to initialise...
timeout /t 15 /nobreak >nul
echo.
echo  [HEALTH CHECK] Testing Flask API...
powershell -NoProfile -Command ^
    "try { $r = Invoke-WebRequest -Uri 'http://localhost:%API_PORT%/api/health' -UseBasicParsing -TimeoutSec 10; " ^
    "Write-Host '  [OK] GET /api/health ->' $r.StatusCode $r.Content } " ^
    "catch { Write-Host '  [INFO] API still loading models. First request may take ~30s.' }"
echo.

:: ── Open browser ───────────────────────────────────────────────
echo  Opening application in browser...
timeout /t 3 /nobreak >nul
start http://localhost:%REACT_PORT%


:: ================================================================
::  DONE
:: ================================================================
:DONE
echo.
echo  ================================================================
echo   INSTALLATION COMPLETE!
echo  ================================================================
echo.
echo   Services:
echo     MongoDB       mongodb://localhost:27017/resume_checker
echo     PostgreSQL    postgresql://postgres@localhost:5432/resume_checker_pg
echo     Flask API     http://localhost:%API_PORT%/api/health
echo     React UI      http://localhost:%REACT_PORT%
echo.
echo   API Endpoints:
echo     GET    /api/health
echo     POST   /api/resume/upload
echo     GET    /api/resume/list
echo     POST   /api/analysis/score
echo     GET    /api/analysis/history
echo.
echo   Batch Files:
echo     START-APP.bat      — Launch all services next time
echo     STOP-APP.bat       — Stop all services
echo     SETUP-API.bat      — Advanced API launch options
echo.
echo   Logs: %LOG_DIR%\
echo.
echo   NOTE: Open a NEW terminal for PATH changes to take effect.
echo  ================================================================
echo.

endlocal
pause
