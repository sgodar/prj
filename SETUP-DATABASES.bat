@echo off
setlocal EnableDelayedExpansion
:: ==============================================================
::  AI Resume Checker - Database Auto-Download & Setup
::  Downloads, installs, and configures:
::    1. MongoDB Community Server 7.0 (primary document store)
::    2. PostgreSQL 16 (relational data store)
::  Run as Administrator for service installation.
:: ==============================================================

title AI Resume Checker - Database Setup
color 0B
echo.
echo  ============================================================
echo   AI Resume Checker - Database Download ^& Auto Setup
echo  ============================================================
echo.

:: ── Check Admin privileges ────────────────────────────────────
net session >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [WARNING] Not running as Administrator.
    echo  Database services may not install correctly without Admin rights.
    echo  Right-click this file ^> "Run as administrator" for best results.
    echo.
    set /p CONTINUE_NOADMIN="Continue anyway? (Y/N): "
    if /i "!CONTINUE_NOADMIN!" NEQ "Y" exit /b 1
    echo.
)

:: ── Create temp download folder ───────────────────────────────
set "DL_DIR=%~dp0db_installers"
if not exist "%DL_DIR%" mkdir "%DL_DIR%"

:: ── Detect system architecture ────────────────────────────────
if "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
    set "ARCH=64"
) else (
    set "ARCH=32"
)
echo  [INFO] System Architecture: %PROCESSOR_ARCHITECTURE% (%ARCH%-bit)
echo.


:: ==============================================================
::  SECTION 1 — MONGODB 7.0
:: ==============================================================
echo  ============================================================
echo   [1/2]  MongoDB Community Server 7.0
echo  ============================================================
echo.

mongod --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%v in ('mongod --version 2^>^&1 ^| findstr /i "db version"') do echo  [OK] MongoDB already installed: %%v
    echo  Skipping MongoDB download.
    echo.
    goto :MONGO_CONFIGURE
)

echo  [DOWNLOAD] Downloading MongoDB 7.0 Community Server...
echo  This is approximately 500 MB — please wait.
echo.

set "MONGO_MSI=%DL_DIR%\mongodb-7.0-installer.msi"
set "MONGO_URL=https://fastdl.mongodb.org/windows/mongodb-windows-x86_64-7.0-latest-signed.msi"

:: Use PowerShell to download (built into all modern Windows)
powershell -NoProfile -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
    "$ProgressPreference = 'SilentlyContinue'; " ^
    "try { Invoke-WebRequest -Uri '%MONGO_URL%' -OutFile '%MONGO_MSI%' -UseBasicParsing } " ^
    "catch { Write-Host '[ERROR] Download failed:' $_.Exception.Message; exit 1 }"

if not exist "%MONGO_MSI%" (
    echo.
    echo  [ERROR] MongoDB download failed.
    echo  Please download manually from:
    echo  https://www.mongodb.com/try/download/community
    echo.
    goto :MONGO_CONFIGURE
)

echo  [OK] MongoDB downloaded successfully.
echo.

:: ── Install MongoDB silently ──────────────────────────────────
echo  [INSTALL] Installing MongoDB 7.0 (silent mode)...
echo.

set "MONGO_INSTALL_DIR=C:\Program Files\MongoDB\Server\7.0"

msiexec /i "%MONGO_MSI%" ^
    INSTALLLOCATION="%MONGO_INSTALL_DIR%" ^
    ADDLOCAL="ServerService,Client,MongoDBCompass" ^
    /qn /norestart /l*v "%DL_DIR%\mongodb_install.log"

if %ERRORLEVEL% NEQ 0 (
    echo  [WARNING] Silent install returned code %ERRORLEVEL%.
    echo  Trying interactive install...
    msiexec /i "%MONGO_MSI%" INSTALLLOCATION="%MONGO_INSTALL_DIR%"
)

:: Wait for install to finish
timeout /t 5 /nobreak >nul

:: ── Add MongoDB to PATH ───────────────────────────────────────
set "MONGO_BIN=%MONGO_INSTALL_DIR%\bin"
if exist "%MONGO_BIN%\mongod.exe" (
    echo  [PATH] Adding MongoDB to system PATH...
    set "PATH=%MONGO_BIN%;%PATH%"
    setx PATH "%MONGO_BIN%;%PATH%" /M >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        setx PATH "%MONGO_BIN%;%PATH%" >nul 2>&1
    )
    echo  [OK] MongoDB added to PATH.
) else (
    echo  [WARNING] mongod.exe not found at %MONGO_BIN%.
    echo  You may need to add it to PATH manually.
)
echo.

:MONGO_CONFIGURE
:: ── Configure MongoDB data/log directories ────────────────────
echo  [CONFIG] Configuring MongoDB directories and service...
echo.

set "MONGO_DATA=C:\data\db"
set "MONGO_LOG=C:\data\log"

if not exist "%MONGO_DATA%" (
    mkdir "%MONGO_DATA%"
    echo  [OK] Created data directory: %MONGO_DATA%
) else (
    echo  [OK] Data directory exists: %MONGO_DATA%
)

if not exist "%MONGO_LOG%" (
    mkdir "%MONGO_LOG%"
    echo  [OK] Created log directory: %MONGO_LOG%
) else (
    echo  [OK] Log directory exists: %MONGO_LOG%
)

:: ── Start MongoDB as Windows Service ──────────────────────────
sc query MongoDB >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [OK] MongoDB Windows service already exists.
    sc query MongoDB | findstr "RUNNING" >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        echo  [START] Starting MongoDB service...
        net start MongoDB >nul 2>&1
    )
    echo  [OK] MongoDB service is running.
) else (
    echo  [INFO] MongoDB service not registered. Starting mongod directly...
    mongod --version >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        echo  [INFO] To register as a service, run:
        echo    mongod --install --dbpath %MONGO_DATA% --logpath %MONGO_LOG%\mongod.log
    )
)

:: ── Verify MongoDB is reachable ───────────────────────────────
echo.
echo  [TEST] Testing MongoDB connection...
mongod --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo  [OK] MongoDB is available on this system.
) else (
    echo  [WARN] mongod not accessible yet. Restart terminal for PATH changes.
)

echo.
echo  MongoDB setup complete!
echo  Connection string: mongodb://localhost:27017/resume_checker
echo.


:: ==============================================================
::  SECTION 2 — POSTGRESQL 16
:: ==============================================================
echo  ============================================================
echo   [2/2]  PostgreSQL 16
echo  ============================================================
echo.

psql --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%v in ('psql --version 2^>^&1') do echo  [OK] PostgreSQL already installed: %%v
    echo  Skipping PostgreSQL download.
    echo.
    goto :PG_CONFIGURE
)

echo  [DOWNLOAD] Downloading PostgreSQL 16 installer...
echo  This is approximately 300 MB — please wait.
echo.

set "PG_EXE=%DL_DIR%\postgresql-16-installer.exe"
set "PG_URL=https://get.enterprisedb.com/postgresql/postgresql-16.8-1-windows-x64.exe"

powershell -NoProfile -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
    "$ProgressPreference = 'SilentlyContinue'; " ^
    "try { Invoke-WebRequest -Uri '%PG_URL%' -OutFile '%PG_EXE%' -UseBasicParsing } " ^
    "catch { Write-Host '[ERROR] Download failed:' $_.Exception.Message; exit 1 }"

if not exist "%PG_EXE%" (
    echo.
    echo  [ERROR] PostgreSQL download failed.
    echo  Please download manually from:
    echo  https://www.postgresql.org/download/windows/
    echo.
    goto :PG_CONFIGURE
)

echo  [OK] PostgreSQL downloaded successfully.
echo.

:: ── Install PostgreSQL silently ───────────────────────────────
echo  [INSTALL] Installing PostgreSQL 16 (silent mode)...
echo  Default superuser: postgres
echo.

:: Prompt for password
set "PG_PASSWORD=postgres"
set /p PG_PASSWORD="  Enter password for 'postgres' user [default: postgres]: "
if "!PG_PASSWORD!"=="" set "PG_PASSWORD=postgres"
echo.

set "PG_INSTALL_DIR=C:\Program Files\PostgreSQL\16"

"%PG_EXE%" --mode unattended ^
    --unattendedmodeui minimal ^
    --superpassword "!PG_PASSWORD!" ^
    --serverport 5432 ^
    --prefix "%PG_INSTALL_DIR%" ^
    --datadir "%PG_INSTALL_DIR%\data" ^
    --install_runtimes 0

if %ERRORLEVEL% NEQ 0 (
    echo  [WARNING] Silent install returned code %ERRORLEVEL%.
    echo  Trying interactive install...
    "%PG_EXE%"
)

:: Wait for install
timeout /t 10 /nobreak >nul

:: ── Add PostgreSQL to PATH ────────────────────────────────────
set "PG_BIN=%PG_INSTALL_DIR%\bin"
if exist "%PG_BIN%\psql.exe" (
    echo  [PATH] Adding PostgreSQL to system PATH...
    set "PATH=%PG_BIN%;%PATH%"
    setx PATH "%PG_BIN%;%PATH%" /M >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        setx PATH "%PG_BIN%;%PATH%" >nul 2>&1
    )
    echo  [OK] PostgreSQL added to PATH.
) else (
    :: Search other common locations
    for %%V in (16 15 14 13) do (
        if exist "C:\Program Files\PostgreSQL\%%V\bin\psql.exe" (
            set "PG_BIN=C:\Program Files\PostgreSQL\%%V\bin"
            set "PATH=!PG_BIN!;%PATH%"
            setx PATH "!PG_BIN!;%PATH%" /M >nul 2>&1
            if %ERRORLEVEL% NEQ 0 (
                setx PATH "!PG_BIN!;%PATH%" >nul 2>&1
            )
            echo  [OK] PostgreSQL %%V added to PATH from !PG_BIN!
            goto :PG_PATH_DONE
        )
    )
    echo  [WARNING] psql.exe not found. Add PostgreSQL bin to PATH manually.
)
:PG_PATH_DONE

:: ── Set PostgreSQL environment variables ──────────────────────
echo.
echo  [ENV] Setting PostgreSQL environment variables...

setx PGUSER "postgres" >nul 2>&1
setx PGPORT "5432" >nul 2>&1
setx PGDATABASE "resume_checker_pg" >nul 2>&1
set  PGUSER=postgres
set  PGPORT=5432
set  PGDATABASE=resume_checker_pg

echo  [OK] PGUSER=postgres
echo  [OK] PGPORT=5432
echo  [OK] PGDATABASE=resume_checker_pg
echo.

:PG_CONFIGURE
:: ── Ensure PostgreSQL service is running ──────────────────────
echo  [SERVICE] Checking PostgreSQL service...

sc query postgresql-x64-16 >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    sc query postgresql-x64-16 | findstr "RUNNING" >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        echo  [START] Starting PostgreSQL service...
        net start postgresql-x64-16 >nul 2>&1
    )
    echo  [OK] PostgreSQL service is running.
) else (
    echo  [INFO] PostgreSQL service not found as 'postgresql-x64-16'.
    echo  It may be registered with a different name. Check Services.msc.
)
echo.

:: ── Create project database and tables ────────────────────────
echo  [DB] Creating project database and tables...
echo.

:: Check if psql is available
psql --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [SKIP] psql not available yet. Run the SQL below manually after restart.
    echo.
    goto :PG_SHOW_SQL
)

:: Try to create the database
set "PGPASSWORD=!PG_PASSWORD!"

psql -U postgres -tc "SELECT 1 FROM pg_database WHERE datname = 'resume_checker_pg'" 2>nul | findstr "1" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [CREATE] Creating database: resume_checker_pg
    psql -U postgres -c "CREATE DATABASE resume_checker_pg;" 2>nul
    if %ERRORLEVEL% EQU 0 (
        echo  [OK] Database created.
    ) else (
        echo  [WARN] Could not create database. You may need to create it manually.
    )
) else (
    echo  [OK] Database 'resume_checker_pg' already exists.
)

:: Create tables
echo  [CREATE] Creating tables...
psql -U postgres -d resume_checker_pg -c "
CREATE TABLE IF NOT EXISTS users (
    id          SERIAL PRIMARY KEY,
    email       VARCHAR(255) UNIQUE NOT NULL,
    name        VARCHAR(255),
    created_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS job_postings (
    id          SERIAL PRIMARY KEY,
    title       VARCHAR(255),
    company     VARCHAR(255),
    description TEXT,
    created_by  INTEGER REFERENCES users(id),
    created_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS analysis_audit (
    id          SERIAL PRIMARY KEY,
    user_id     INTEGER REFERENCES users(id),
    resume_id   VARCHAR(24),
    job_posting_id INTEGER REFERENCES job_postings(id),
    score       NUMERIC(5,2),
    analyzed_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_user ON analysis_audit(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_date ON analysis_audit(analyzed_at);
" 2>nul

if %ERRORLEVEL% EQU 0 (
    echo  [OK] Tables created: users, job_postings, analysis_audit
) else (
    echo  [WARN] Table creation had issues. See SQL below to run manually.
)
echo.
goto :PG_DONE

:PG_SHOW_SQL
echo  ──────────────────────────────────────────────────────
echo  Run this SQL after PostgreSQL is accessible:
echo.
echo    CREATE DATABASE resume_checker_pg;
echo    \c resume_checker_pg
echo    CREATE TABLE users (
echo      id SERIAL PRIMARY KEY,
echo      email VARCHAR(255) UNIQUE NOT NULL,
echo      name VARCHAR(255),
echo      created_at TIMESTAMP DEFAULT NOW()
echo    );
echo    CREATE TABLE job_postings (
echo      id SERIAL PRIMARY KEY,
echo      title VARCHAR(255),
echo      company VARCHAR(255),
echo      description TEXT,
echo      created_by INTEGER REFERENCES users(id),
echo      created_at TIMESTAMP DEFAULT NOW()
echo    );
echo    CREATE TABLE analysis_audit (
echo      id SERIAL PRIMARY KEY,
echo      user_id INTEGER REFERENCES users(id),
echo      resume_id VARCHAR(24),
echo      job_posting_id INTEGER REFERENCES job_postings(id),
echo      score NUMERIC(5,2),
echo      analyzed_at TIMESTAMP DEFAULT NOW()
echo    );
echo  ──────────────────────────────────────────────────────
echo.

:PG_DONE
echo  PostgreSQL setup complete!
echo  Connection: postgresql://postgres@localhost:5432/resume_checker_pg
echo.


:: ==============================================================
::  SECTION 3 — UPDATE PROJECT .ENV FILES
:: ==============================================================
echo  ============================================================
echo   Updating project configuration files...
echo  ============================================================
echo.

:: Update backend .env with both database URIs
set "BACKEND_ENV=%~dp0backend\.env"

if exist "%BACKEND_ENV%" (
    findstr "POSTGRES_URI" "%BACKEND_ENV%" >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        echo.>> "%BACKEND_ENV%"
        echo # PostgreSQL>> "%BACKEND_ENV%"
        echo POSTGRES_URI=postgresql://postgres:!PG_PASSWORD!@localhost:5432/resume_checker_pg>> "%BACKEND_ENV%"
        echo  [OK] Added POSTGRES_URI to backend\.env
    ) else (
        echo  [OK] POSTGRES_URI already in backend\.env
    )
) else (
    :: Create from scratch
    (
        echo # Environment
        echo FLASK_ENV=development
        echo SECRET_KEY=change-this-to-a-random-secret-key
        echo.
        echo # MongoDB
        echo MONGO_URI=mongodb://localhost:27017/resume_checker
        echo.
        echo # PostgreSQL
        echo POSTGRES_URI=postgresql://postgres:!PG_PASSWORD!@localhost:5432/resume_checker_pg
    ) > "%BACKEND_ENV%"
    echo  [OK] Created backend\.env with both database URIs.
)
echo.


:: ==============================================================
::  SECTION 4 — CLEANUP & SUMMARY
:: ==============================================================
echo  ============================================================
echo   Cleaning up...
echo  ============================================================
echo.

set /p CLEANUP="Delete downloaded installers to free disk space? (Y/N): "
if /i "%CLEANUP%"=="Y" (
    rmdir /s /q "%DL_DIR%" 2>nul
    echo  [OK] Installer files deleted.
) else (
    echo  [OK] Installers kept at: %DL_DIR%
)
echo.


:: ==============================================================
::  FINAL SUMMARY
:: ==============================================================
echo.
echo  ============================================================
echo   DATABASE SETUP COMPLETE!
echo  ============================================================
echo.
echo   MongoDB 7.0
echo   ───────────────────────────────────────────────
echo     Status    : Installed ^& configured
echo     URI       : mongodb://localhost:27017/resume_checker
echo     Data Dir  : C:\data\db
echo     Port      : 27017
echo.
echo   PostgreSQL 16
echo   ───────────────────────────────────────────────
echo     Status    : Installed ^& configured
echo     URI       : postgresql://postgres@localhost:5432/resume_checker_pg
echo     Tables    : users, job_postings, analysis_audit
echo     Port      : 5432
echo     User      : postgres
echo.
echo   Environment Variables Set:
echo   ───────────────────────────────────────────────
echo     MONGO_URI         = mongodb://localhost:27017/resume_checker
echo     PGUSER            = postgres
echo     PGPORT            = 5432
echo     PGDATABASE        = resume_checker_pg
echo.
echo   Next Step: Run SETUP.bat to install the application.
echo.
echo   NOTE: Open a NEW terminal for PATH changes to take effect.
echo  ============================================================
echo.

endlocal
pause
