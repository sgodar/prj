# AI Resume Checker — Complete Windows Setup Guide

Full step-by-step setup guide covering every technology in the stack:
**React · Flask · Python · SpaCy · Transformers · MongoDB · PostgreSQL · Docker · Cloud**

---

## Table of Contents

1. [Batch File Quick Start](#1-batch-file-quick-start)
2. [Install Core Tools](#2-install-core-tools)
3. [Python & Virtual Environment](#3-python--virtual-environment)
4. [Backend — Flask API Setup](#4-backend--flask-api-setup)
5. [AI & NLP — SpaCy + Transformers](#5-ai--nlp--spacy--transformers)
6. [Database — MongoDB Setup](#6-database--mongodb-setup)
7. [Database — PostgreSQL Setup](#7-database--postgresql-setup)
8. [Frontend — React Setup](#8-frontend--react-setup)
9. [Running the Application](#9-running-the-application)
10. [Docker — Build & Run Containers](#10-docker--build--run-containers)
11. [Cloud Deployment](#11-cloud-deployment)
12. [Verifying the Installation](#12-verifying-the-installation)
13. [Troubleshooting](#13-troubleshooting)
14. [Batch Files Reference](#14-batch-files-reference)

---

## 1. Batch File Quick Start

The fastest way to set up the entire project on a new Windows machine is to run the batch files **in order**. Each one is fully automated.

### Recommended Order

| Step | File | What it does | Run as Admin? |
|------|------|-------------|---------------|
| 1 | `SETUP-DATABASES.bat` | Downloads, installs, and configures MongoDB 7 + PostgreSQL 16. Creates project databases and tables. | ✅ Yes |
| 2 | `SETUP.bat` | Auto-detects PATH, sets environment variables, creates Python venv, installs all pip + npm packages, downloads SpaCy model. | ✅ Recommended |
| 3 | `SETUP-API.bat` | Starts MongoDB, launches Flask API (dev or production mode), optionally starts React frontend. | ❌ No |
| — | `START-APP.bat` | One-click launch of all services after setup is complete. | ❌ No |
| — | `STOP-APP.bat` | Stops all running services. | ❌ No |
| — | `INSTALL-ALL.bat` | **Single all-in-one script** — runs all of the above in sequence. | ✅ Yes |

### Steps

```
Right-click INSTALL-ALL.bat → Run as administrator
```

That single file performs the entire setup: databases → Python → Node → packages → models → launch.

> If you prefer to run each step separately, continue reading Section 2 onwards.

---

## 2. Install Core Tools

These must be installed manually before running any batch files (or use `INSTALL-ALL.bat` which checks and guides you).

### 2.1 Python 3.10 or later

1. Download from **https://www.python.org/downloads/**
2. Run the installer.
3. ✅ **Check "Add Python to PATH"** on the first installer screen — this is critical.
4. Click **Install Now**.
5. Verify in a new terminal:
   ```cmd
   python --version
   pip --version
   ```
   Expected: `Python 3.10.x` or higher, `pip 23.x` or higher.

### 2.2 Node.js 18 or later

1. Download the **LTS** version from **https://nodejs.org/**
2. Run the installer — accept all defaults.
3. Verify:
   ```cmd
   node --version
   npm --version
   ```
   Expected: `v18.x.x` or higher, `10.x.x` or higher.

### 2.3 Git (optional — for cloning)

- Download from **https://git-scm.com/download/win**
- Accept defaults. Enables `git clone` and version control.

### 2.4 Docker Desktop (optional — for containerized setup)

1. Download from **https://www.docker.com/products/docker-desktop/**
2. Run the installer. Requires WSL 2 on Windows 10/11.
3. Start Docker Desktop after install.
4. Verify:
   ```cmd
   docker --version
   docker compose version
   ```

> If Docker is installed, `SETUP.bat` will offer a one-command Docker Compose setup that skips all manual Python/Node/MongoDB steps.

---

## 3. Python & Virtual Environment

A virtual environment isolates all Python packages for this project so they don't conflict with other Python projects on your machine.

### 3.1 Create the Virtual Environment

```cmd
cd C:\Projects\PRJ\backend

:: Create venv
python -m venv venv
```

This creates a `backend\venv\` folder containing an isolated Python interpreter.

### 3.2 Activate the Virtual Environment

```cmd
:: Activate (Windows)
venv\Scripts\activate
```

Your terminal prompt changes to show `(venv)`. **You must activate the venv before every session.**

To deactivate later:
```cmd
deactivate
```

### 3.3 Upgrade pip

```cmd
python -m pip install --upgrade pip
```

### 3.4 Why Use a Virtual Environment?

| Without venv | With venv |
|-------------|-----------|
| Packages installed globally | Packages isolated to project |
| Version conflicts possible | Clean, reproducible installs |
| Harder to manage dependencies | `requirements.txt` captures exact versions |

---

## 4. Backend — Flask API Setup

### 4.1 Install Python Dependencies

With the venv activated:

```cmd
cd C:\Projects\PRJ\backend
venv\Scripts\activate

pip install -r requirements.txt
```

This installs all packages listed in `requirements.txt`:

| Package | Version | Purpose |
|---------|---------|---------|
| `flask` | 3.1.0 | Core web framework |
| `flask-cors` | 5.0.1 | Allow React (port 3000) to call Flask (port 5000) |
| `flask-pymongo` | 2.3.0 | MongoDB integration for Flask |
| `pymongo` | 4.11.3 | MongoDB Python driver |
| `python-dotenv` | 1.1.0 | Load `.env` config files |
| `spacy` | 3.8.4 | NLP text processing |
| `transformers` | 4.48.1 | Hugging Face transformer models |
| `torch` | 2.6.0 | PyTorch ML runtime (~2 GB) |
| `sentence-transformers` | 3.4.1 | Semantic similarity model |
| `scikit-learn` | 1.6.1 | Cosine similarity |
| `PyPDF2` | 3.0.1 | Parse PDF resumes |
| `python-docx` | 1.1.2 | Parse DOCX resumes |
| `gunicorn` | 23.0.0 | Production WSGI server |

> **Note:** PyTorch (~2 GB) will take several minutes to download on first install.

### 4.2 Configure the Backend Environment File

```cmd
cd C:\Projects\PRJ\backend
copy .env.example .env
```

Edit `backend\.env`:
```env
FLASK_ENV=development
SECRET_KEY=replace-with-a-random-string-here

# MongoDB
MONGO_URI=mongodb://localhost:27017/resume_checker

# PostgreSQL
POSTGRES_URI=postgresql://postgres:yourpassword@localhost:5432/resume_checker_pg
```

### 4.3 Create the Uploads Directory

```cmd
mkdir C:\Projects\PRJ\backend\uploads
```

### 4.4 Flask Application Structure

```
backend/
├── app.py                   ← Flask app factory (entry point)
├── config.py                ← Reads .env, sets DEBUG/PROD mode
├── requirements.txt
├── routes/
│   ├── resume_routes.py     ← POST /api/resume/upload, GET /list, DELETE /<id>
│   └── analysis_routes.py   ← POST /api/analysis/score, GET /history
└── services/
    ├── parser.py            ← Extracts text from PDF/DOCX/TXT
    └── analyzer.py          ← SpaCy + Transformer AI scoring engine
```

### 4.5 Run the Flask Development Server

```cmd
cd C:\Projects\PRJ\backend
venv\Scripts\activate
python app.py
```

Expected output:
```
 * Serving Flask app 'app'
 * Debug mode: on
 * Running on http://0.0.0.0:5000
```

### 4.6 Run in Production with Gunicorn

```cmd
cd C:\Projects\PRJ\backend
venv\Scripts\activate
gunicorn --bind 0.0.0.0:5000 --workers 4 --timeout 120 "app:create_app()"
```

> Gunicorn is Linux/macOS native. On Windows production, use `waitress` instead:
> ```cmd
> pip install waitress
> waitress-serve --port=5000 "app:create_app()"
> ```

---

## 5. AI & NLP — SpaCy + Transformers

### 5.1 Download the SpaCy Language Model

With the venv activated:

```cmd
python -m spacy download en_core_web_sm
```

This downloads the **English small model** (~12 MB) which provides:
- Tokenization
- Part-of-speech tagging (NOUN, VERB, ADJ…)
- Named entity recognition
- Lemmatization

Verify it works:
```cmd
python -c "import spacy; nlp = spacy.load('en_core_web_sm'); print('SpaCy OK')"
```

### 5.2 Sentence-Transformers Model (Auto-Download)

The `all-MiniLM-L6-v2` model (~80 MB) downloads **automatically** the first time the API handles an analysis request. No manual step required.

To pre-download it manually:
```cmd
python -c "from sentence_transformers import SentenceTransformer; SentenceTransformer('all-MiniLM-L6-v2'); print('Model ready')"
```

Models are cached in: `%USERPROFILE%\.cache\huggingface\hub\`

### 5.3 How the AI Pipeline Works

```
Resume Text ──► SpaCy NLP ──────────────────► Keyword Set
                                                    │
Job Desc   ──► SpaCy NLP ──────────────────► Keyword Set
                                                    │
                                          Keyword Overlap Score (25%)

Resume Text ──► Sentence-Transformer ──► 384-dim Vector ──┐
                                                           ├► Cosine Similarity Score (25%)
Job Desc   ──► Sentence-Transformer ──► 384-dim Vector ──┘

Resume Text ──► Regex Skill Scan ──────────────────────► Skill Match Score (30%)

Resume Text ──► Heuristic Rules ───────────────────────► Quality Score (20%)
                                                               │
                                                    ┌──────────▼──────────┐
                                                    │   Overall Score     │
                                                    │  (Weighted 0–100%)  │
                                                    └─────────────────────┘
```

### 5.4 Available NLP Models

| Model | Size | Use Case | Command |
|-------|------|----------|---------|
| `en_core_web_sm` | ~12 MB | Keyword extraction (used in this project) | `python -m spacy download en_core_web_sm` |
| `en_core_web_md` | ~43 MB | Better accuracy with word vectors | `python -m spacy download en_core_web_md` |
| `en_core_web_lg` | ~741 MB | Highest accuracy | `python -m spacy download en_core_web_lg` |
| `all-MiniLM-L6-v2` | ~80 MB | Semantic similarity (auto-downloaded) | Auto on first run |

---

## 6. Database — MongoDB Setup

### 6.1 Install MongoDB (Method A — Automated)

Run **`SETUP-DATABASES.bat`** as Administrator. It downloads and installs MongoDB 7 silently.

### 6.2 Install MongoDB (Method B — Manual)

1. Download **MongoDB Community Server 7.0** from:
   **https://www.mongodb.com/try/download/community**
2. Run the MSI installer.
3. ✅ Check **"Install MongoDB as a Service"** — starts MongoDB automatically on boot.
4. ✅ Check **"Install MongoDB Compass"** (optional GUI tool).

### 6.3 Verify MongoDB

```cmd
mongod --version
mongosh --version
```

Start manually if not running as a service:
```cmd
:: Create data directory first
mkdir C:\data\db

:: Start MongoDB
mongod --dbpath C:\data\db
```

### 6.4 MongoDB Connection in This Project

| Setting | Value |
|---------|-------|
| Connection URI | `mongodb://localhost:27017/resume_checker` |
| Port | `27017` |
| Database | `resume_checker` |
| Collections | `resumes`, `analyses` |

**Resumes collection** (stores parsed resume text):
```json
{
  "_id": ObjectId,
  "filename": "resume.pdf",
  "text": "John Doe – Senior Engineer...",
  "uploaded_at": ISODate
}
```

**Analyses collection** (stores score history):
```json
{
  "_id": ObjectId,
  "resume_id": "string",
  "overall_score": 72.5,
  "created_at": ISODate
}
```

### 6.5 MongoDB via Docker (No Install Required)

```cmd
docker run -d ^
  --name resume_mongo ^
  -p 27017:27017 ^
  -v mongo_data:/data/db ^
  mongo:7
```

### 6.6 MongoDB Atlas (Free Cloud)

1. Sign up at **https://www.mongodb.com/atlas**
2. Create a free M0 cluster.
3. Get your connection string:
   ```
   mongodb+srv://user:password@cluster.mongodb.net/resume_checker
   ```
4. Replace `MONGO_URI` in `backend\.env`.

---

## 7. Database — PostgreSQL Setup

### 7.1 Install PostgreSQL (Method A — Automated)

Run **`SETUP-DATABASES.bat`** as Administrator. It downloads and installs PostgreSQL 16 silently and creates the project database and tables.

### 7.2 Install PostgreSQL (Method B — Manual)

1. Download **PostgreSQL 16** from:
   **https://www.postgresql.org/download/windows/**
2. Run the installer.
3. Choose a password for the `postgres` superuser — remember this.
4. Default port: **5432** (keep it).
5. Install **pgAdmin 4** (optional GUI) when prompted.

### 7.3 Verify PostgreSQL

```cmd
psql --version
```

Connect to PostgreSQL:
```cmd
psql -U postgres
```

### 7.4 Create the Project Database

```sql
-- In psql shell:
CREATE DATABASE resume_checker_pg;
\c resume_checker_pg
```

### 7.5 Create Project Tables

```sql
-- Users table (for future user accounts)
CREATE TABLE IF NOT EXISTS users (
    id          SERIAL PRIMARY KEY,
    email       VARCHAR(255) UNIQUE NOT NULL,
    name        VARCHAR(255),
    created_at  TIMESTAMP DEFAULT NOW()
);

-- Job postings metadata
CREATE TABLE IF NOT EXISTS job_postings (
    id          SERIAL PRIMARY KEY,
    title       VARCHAR(255),
    company     VARCHAR(255),
    description TEXT,
    created_by  INTEGER REFERENCES users(id),
    created_at  TIMESTAMP DEFAULT NOW()
);

-- Analysis audit log
CREATE TABLE IF NOT EXISTS analysis_audit (
    id             SERIAL PRIMARY KEY,
    user_id        INTEGER REFERENCES users(id),
    resume_id      VARCHAR(24),
    job_posting_id INTEGER REFERENCES job_postings(id),
    score          NUMERIC(5,2),
    analyzed_at    TIMESTAMP DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_audit_user ON analysis_audit(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_date ON analysis_audit(analyzed_at);
```

### 7.6 PostgreSQL Connection String

```
postgresql://postgres:yourpassword@localhost:5432/resume_checker_pg
```

Add to `backend\.env`:
```env
POSTGRES_URI=postgresql://postgres:yourpassword@localhost:5432/resume_checker_pg
```

### 7.7 PostgreSQL via Docker

```cmd
docker run -d ^
  --name resume_postgres ^
  -e POSTGRES_PASSWORD=postgres ^
  -e POSTGRES_DB=resume_checker_pg ^
  -p 5432:5432 ^
  -v pg_data:/var/lib/postgresql/data ^
  postgres:16
```

---

## 8. Frontend — React Setup

### 8.1 Install Node.js Dependencies

```cmd
cd C:\Projects\PRJ\frontend
npm install
```

This installs all packages listed in `package.json`:

| Package | Purpose |
|---------|---------|
| `react` ^18.3.1 | UI component framework |
| `react-dom` ^18.3.1 | React DOM renderer |
| `react-scripts` 5.0.1 | Create React App build tooling |
| `axios` ^1.7.9 | HTTP client for API calls |
| `react-dropzone` ^14.3.5 | Drag & drop file upload |
| `react-circular-progressbar` ^2.1.0 | Score gauge visualization |
| `react-toastify` ^10.0.6 | Toast notifications |

### 8.2 Configure the Frontend Environment

```cmd
cd C:\Projects\PRJ\frontend
copy .env.example .env
```

Edit `frontend\.env`:
```env
REACT_APP_API_URL=http://localhost:5000/api
```

> If deploying to a server, replace `localhost:5000` with your server's IP or domain.

### 8.3 React Component Structure

```
src/
├── App.js                    ← Root component, manages global state
├── index.js                  ← Entry point
├── api/
│   └── resumeApi.js          ← Axios calls to Flask API
├── components/
│   ├── Header.js             ← Title bar
│   ├── ResumeUploader.js     ← Drag-drop + paste resume input
│   ├── JobDescriptionInput.js ← JD text area
│   ├── ScoreDisplay.js       ← Circular score gauge
│   ├── SkillMatch.js         ← Matched / missing / extra skill tags
│   ├── KeywordMatch.js       ← NLP keyword overlap tags
│   ├── QualityAssessment.js  ← Heuristic check list
│   └── Suggestions.js        ← Improvement recommendations
└── styles/
    ├── index.css             ← Global reset and base styles
    └── App.css               ← Component layout and theming
```

### 8.4 Start the React Development Server

```cmd
cd C:\Projects\PRJ\frontend
npm start
```

Expected output:
```
Compiled successfully!

  Local:            http://localhost:3000
  On Your Network:  http://192.168.x.x:3000
```

Browser opens automatically. Hot-reload is enabled — changes to `.js` and `.css` files reload instantly.

### 8.5 Build for Production

```cmd
cd C:\Projects\PRJ\frontend
npm run build
```

Creates an optimized static build in `frontend\build\`. Serve this with Nginx or a CDN.

---

## 9. Running the Application

### Method A — One-Click (after setup)

Double-click **`START-APP.bat`**. Opens MongoDB, Flask, and React in separate windows and opens the browser automatically.

### Method B — SETUP-API.bat

Run **`SETUP-API.bat`** and choose a mode:

| Mode | Description |
|------|-------------|
| `F` Full Stack | Flask API + React frontend (default) |
| `D` Development | Flask with auto-reload and debug |
| `P` Production | Gunicorn WSGI with 4 workers |
| `A` API Only | Flask backend only, no React |

### Method C — Manual (three terminals)

**Terminal 1 — MongoDB:**
```cmd
mongod
```

**Terminal 2 — Flask Backend:**
```cmd
cd C:\Projects\PRJ\backend
venv\Scripts\activate
python app.py
```

**Terminal 3 — React Frontend:**
```cmd
cd C:\Projects\PRJ\frontend
npm start
```

**Open browser:**
```
http://localhost:3000
```

### Method D — Stop Everything

Double-click **`STOP-APP.bat`** or press `Ctrl+C` in each terminal.

---

## 10. Docker — Build & Run Containers

Docker runs the entire stack in isolated containers — no need to install Python, Node.js, or MongoDB locally.

### 10.1 Prerequisites

- Docker Desktop installed and running
- Verify: `docker --version` and `docker compose version`

### 10.2 Option A — Full Stack via Docker Compose (Recommended)

```cmd
cd C:\Projects\PRJ

:: Build all images and start all containers
docker compose up --build
```

This starts **three containers**:

| Container | Image | Port | Purpose |
|-----------|-------|------|---------|
| `resume_checker_mongo` | `mongo:7` | 27017 | MongoDB database |
| `resume_checker_api` | Custom (Python 3.11) | 5000 | Flask API + AI models |
| `resume_checker_ui` | Custom (Node 20) | 3000 | React frontend |

Open **http://localhost:3000** when all containers show `Started`.

### 10.3 Option B — Run in Background (Detached)

```cmd
docker compose up --build -d
```

Check status:
```cmd
docker compose ps
docker compose logs -f
```

### 10.4 Option C — Build Individual Images

**Backend only:**
```cmd
cd C:\Projects\PRJ\backend
docker build -t resume-checker-api .
docker run -d -p 5000:5000 ^
  -e MONGO_URI=mongodb://host.docker.internal:27017/resume_checker ^
  resume-checker-api
```

**Frontend only:**
```cmd
cd C:\Projects\PRJ\frontend
docker build -t resume-checker-ui .
docker run -d -p 3000:3000 resume-checker-ui
```

### 10.5 Docker Useful Commands

```cmd
:: Stop all containers
docker compose down

:: Stop and delete volumes (wipes database data)
docker compose down -v

:: Rebuild after code changes
docker compose up --build

:: View logs
docker compose logs backend
docker compose logs frontend
docker compose logs mongodb

:: Shell into running container
docker exec -it resume_checker_api bash
docker exec -it resume_checker_mongo mongosh
```

### 10.6 Docker Compose Services Overview

The `docker-compose.yml` defines:

```yaml
services:
  mongodb:    mongo:7               → port 27017
  backend:    ./backend/Dockerfile  → port 5000   (depends on mongodb)
  frontend:   ./frontend/Dockerfile → port 3000   (depends on backend)

volumes:
  mongo_data        → persistent MongoDB data
  backend_uploads   → uploaded resume files
```

---

## 11. Cloud Deployment

### 11.1 AWS Deployment

**Services used:**

| Component | AWS Service |
|-----------|------------|
| React Frontend | S3 (static) + CloudFront (CDN) |
| Flask Backend | ECS Fargate (serverless containers) |
| MongoDB | Amazon DocumentDB or MongoDB Atlas |
| PostgreSQL | Amazon RDS (PostgreSQL engine) |
| File Uploads | Amazon S3 |
| Secrets | AWS Secrets Manager |

**Steps:**

1. **Push Docker images to ECR:**
```cmd
aws ecr create-repository --repository-name resume-checker-api
aws ecr get-login-password | docker login --username AWS --password-stdin <account>.dkr.ecr.<region>.amazonaws.com
docker build -t resume-checker-api ./backend
docker tag resume-checker-api:latest <account>.dkr.ecr.<region>.amazonaws.com/resume-checker-api:latest
docker push <account>.dkr.ecr.<region>.amazonaws.com/resume-checker-api:latest
```

2. **Deploy to ECS Fargate** via AWS Console or `copilot init`.

3. **Build and deploy React:**
```cmd
cd frontend
npm run build
aws s3 sync build/ s3://your-bucket-name --delete
```

4. **Configure CloudFront** distribution pointing to the S3 bucket.

### 11.2 Azure Deployment

| Component | Azure Service |
|-----------|--------------|
| React Frontend | Azure Static Web Apps |
| Flask Backend | Azure Container Instances / App Service |
| MongoDB | Azure Cosmos DB (MongoDB API) |
| PostgreSQL | Azure Database for PostgreSQL |

**Deploy backend container:**
```cmd
az login
az acr create --name resumecheckeracr --sku Basic
az acr build --registry resumecheckeracr --image resume-checker-api ./backend
az container create ^
  --resource-group myRG ^
  --name resume-checker-api ^
  --image resumecheckeracr.azurecr.io/resume-checker-api:latest ^
  --ports 5000
```

**Deploy frontend:**
```cmd
az staticwebapp create --name resume-checker-ui --source ./frontend
```

### 11.3 GCP Deployment

| Component | GCP Service |
|-----------|------------|
| React Frontend | Firebase Hosting |
| Flask Backend | Cloud Run |
| MongoDB | MongoDB Atlas (on GCP) |
| PostgreSQL | Cloud SQL |

**Deploy to Cloud Run:**
```cmd
gcloud auth login
gcloud builds submit --tag gcr.io/PROJECT_ID/resume-checker-api ./backend
gcloud run deploy resume-checker-api ^
  --image gcr.io/PROJECT_ID/resume-checker-api ^
  --platform managed ^
  --allow-unauthenticated ^
  --port 5000
```

**Deploy React to Firebase:**
```cmd
npm install -g firebase-tools
cd frontend
npm run build
firebase login
firebase init hosting
firebase deploy
```

### 11.4 Environment Variables for Cloud

Replace `.env` file values with cloud secret management:

| Variable | Cloud Service |
|----------|--------------|
| `MONGO_URI` | Atlas connection string or DocumentDB |
| `POSTGRES_URI` | RDS / Azure DB / Cloud SQL connection |
| `SECRET_KEY` | AWS Secrets Manager / Azure Key Vault |
| `REACT_APP_API_URL` | Your cloud backend URL |

---

## 12. Verifying the Installation

### 12.1 Test the Flask API

```cmd
:: Health check
curl http://localhost:5000/api/health
```
Expected: `{"status": "ok"}`

```cmd
:: List resumes
curl http://localhost:5000/api/resume/list
```
Expected: `[]` (empty array on fresh install)

```cmd
:: Test analysis endpoint
curl -X POST http://localhost:5000/api/analysis/score ^
  -H "Content-Type: application/json" ^
  -d "{\"resume_text\": \"Python developer with Flask experience\", \"job_description\": \"Looking for Python Flask developer\"}"
```
Expected: JSON with `overall_score`, `skill_match`, `keyword_match`, `suggestions`.

### 12.2 Test the React Frontend

Open **http://localhost:3000** — you should see:
- Resume upload panel (left) with drag-drop zone
- Job description text area (right)
- "Analyze Resume" button

### 12.3 Test End-to-End

1. Paste sample resume text in the left panel.
2. Paste a job description in the right panel.
3. Click **Analyze Resume**.
4. Results appear with:
   - Overall score gauge (0–100%)
   - Skill Match card (matched ✅, missing ❌, extra ➕)
   - Keyword Match card
   - Quality Assessment card
   - Improvement Suggestions list

### 12.4 Test MongoDB

```cmd
mongosh
use resume_checker
db.resumes.find()
db.analyses.find()
```

### 12.5 Test PostgreSQL

```cmd
psql -U postgres -d resume_checker_pg
\dt
SELECT * FROM users;
SELECT * FROM analysis_audit;
```

---

## 13. Troubleshooting

### `python` is not recognized
- Reinstall Python and check **"Add Python to PATH"**
- Or run `SETUP.bat` — it auto-searches common install locations and adds to PATH

### `node` is not recognized
- Reinstall Node.js from https://nodejs.org/
- Open a **new** terminal after installation

### `pip install` fails on `torch`
- Ensure 64-bit Python (not 32-bit)
- Install CPU-only PyTorch (smaller, ~200 MB):
  ```cmd
  pip install torch --index-url https://download.pytorch.org/whl/cpu
  ```

### `ModuleNotFoundError: No module named 'flask'`
- Virtual environment is not activated
  ```cmd
  venv\Scripts\activate
  ```
- Then re-run `python app.py`

### MongoDB: `Connection refused`
- MongoDB is not running
  ```cmd
  net start MongoDB
  :: or manually:
  mongod --dbpath C:\data\db
  ```
- Or use Docker: `docker start resume_mongo`

### PostgreSQL: `Connection refused on port 5432`
```cmd
net start postgresql-x64-16
```

### CORS error in browser
- Backend is not running or on a different port
- Check `frontend\.env` has `REACT_APP_API_URL=http://localhost:5000/api`
- Restart React: `npm start`

### SpaCy model not found
```cmd
venv\Scripts\activate
python -m spacy download en_core_web_sm
```

### Port 5000 or 3000 already in use
```cmd
:: Find the process
netstat -ano | findstr :5000

:: Kill it (replace 1234 with actual PID)
taskkill /PID 1234 /F
```

### Frontend build errors / stale packages
```cmd
cd frontend
rmdir /s /q node_modules
npm install
```

### Docker: containers not starting
```cmd
docker compose down
docker compose up --build
docker compose logs
```

### Slow first analysis request
The first request loads SpaCy and the Sentence-Transformer model into memory (~10–30 seconds). Subsequent requests are fast.

---

## 14. Batch Files Reference

Complete reference for all `.bat` files included in the project root.

| File | Purpose | Run as Admin |
|------|---------|-------------|
| `INSTALL-ALL.bat` | **All-in-one**: databases → Python → Node → packages → models → launch app | ✅ |
| `SETUP-DATABASES.bat` | Download + install MongoDB 7 & PostgreSQL 16, create databases and tables | ✅ |
| `SETUP.bat` | Auto-detect PATH, set env vars, create venv, `pip install`, SpaCy download, `npm install` | ✅ Recommended |
| `SETUP-API.bat` | Start MongoDB + Flask API (dev or production) + optional React frontend | ❌ |
| `START-APP.bat` | One-click launch after setup: MongoDB + Flask + React + browser | ❌ |
| `STOP-APP.bat` | Kill all Python and Node processes | ❌ |

### Environment Variables Automatically Set by `SETUP.bat`

| Variable | Value | Scope |
|----------|-------|-------|
| `FLASK_ENV` | `development` | User |
| `FLASK_PORT` | `5000` | User |
| `MONGO_URI` | `mongodb://localhost:27017/resume_checker` | User |
| `REACT_APP_API_URL` | `http://localhost:5000/api` | User |
| `PGUSER` | `postgres` | User |
| `PGPORT` | `5432` | User |
| `PGDATABASE` | `resume_checker_pg` | User |
| `RESUME_CHECKER_HOME` | Full path to project root | User |

### Ports Reference

| Service | URL | Port |
|---------|-----|------|
| React Frontend | http://localhost:3000 | 3000 |
| Flask API | http://localhost:5000 | 5000 |
| API Health | http://localhost:5000/api/health | 5000 |
| MongoDB | mongodb://localhost:27017 | 27017 |
| PostgreSQL | postgresql://localhost:5432 | 5432 |

### API Endpoints Reference

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/health` | Health check |
| `POST` | `/api/resume/upload` | Upload PDF/DOCX/TXT |
| `GET` | `/api/resume/list` | List all resumes |
| `GET` | `/api/resume/<id>` | Get resume by ID |
| `DELETE` | `/api/resume/<id>` | Delete resume |
| `POST` | `/api/analysis/score` | Score resume vs job description |
| `GET` | `/api/analysis/history` | Past analysis results |

