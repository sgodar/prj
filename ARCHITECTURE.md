# AI Resume Checker — Full-Stack Architecture Documentation

This document describes the complete technical architecture of the AI Resume Checker, covering how each component interacts within the system, the purpose it serves, and why it was chosen.

---

## Table of Contents

1. [Architecture Overview](#1-architecture-overview)
2. [Frontend Technologies](#2-frontend-technologies)
3. [Backend Technologies](#3-backend-technologies)
4. [AI / NLP Stack](#4-ai--nlp-stack)
5. [Database Layer](#5-database-layer)
6. [Deployment & DevOps](#6-deployment--devops)
7. [Component Interaction Flow](#7-component-interaction-flow)
8. [Technology Selection Rationale](#8-technology-selection-rationale)

---

## 1. Architecture Overview

The AI Resume Checker follows a **decoupled, service-oriented full-stack architecture** with three primary tiers:

```
┌─────────────────────────────────────────────────────────────────┐
│                        CLIENT TIER                              │
│              React.js SPA  (port 3000)                          │
└────────────────────────────┬────────────────────────────────────┘
                             │  HTTP/REST (JSON)
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                       APPLICATION TIER                          │
│          Python · Flask REST API  (port 5000)                   │
│          ┌──────────────────────────────────────┐               │
│          │     AI / NLP Processing Layer        │               │
│          │  spaCy · Sentence-Transformers · ML  │               │
│          └──────────────────────────────────────┘               │
└────────────────────────────┬────────────────────────────────────┘
                             │  Driver Connections
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                         DATA TIER                               │
│       MongoDB (documents)     PostgreSQL (relational)           │
└─────────────────────────────────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                   DEPLOYMENT LAYER                              │
│      Docker Containers · Cloud (AWS / Azure / GCP)             │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. Frontend Technologies

### 2.1 React.js

**Role:** Builds the entire user-facing interface as a Single Page Application (SPA).

**How it is used:**

| Component | Purpose |
|-----------|---------|
| `App.js` | Root component; manages global state (resume text, job description, analysis result) |
| `ResumeUploader` | Handles drag-and-drop file upload and text paste input |
| `JobDescriptionInput` | Captures the target job description text |
| `ScoreDisplay` | Renders the overall match score as an animated circular gauge |
| `SkillMatch` | Displays matched, missing, and extra skills as color-coded tags |
| `KeywordMatch` | Shows NLP-extracted keyword overlap |
| `QualityAssessment` | Lists heuristic resume quality checks (contact info, verbs, metrics) |
| `Suggestions` | Renders prioritized, actionable improvement recommendations |

**State flow:**

```
User Input (resume + JD)
       │
       ▼
  App.js state
       │  axios POST /api/analysis/score
       ▼
  Flask API  ──►  AI Analyzer  ──►  JSON response
       │
       ▼
  App.js receives result
       │  props passed down
       ▼
  ScoreDisplay / SkillMatch / KeywordMatch / QualityAssessment / Suggestions
```

**Why React.js:**
- Component-based architecture makes each result panel independently maintainable
- Virtual DOM enables fast re-renders when analysis results arrive
- Rich ecosystem (react-dropzone, react-circular-progressbar, react-toastify) reduces development time
- Easy integration with REST APIs via Axios

### 2.2 HTML & CSS

**Role:** Provides the structural markup and visual styling for the application.

- `public/index.html` — the single HTML shell that mounts the React app
- `src/styles/index.css` — global reset, typography, and base styles
- `src/styles/App.css` — component-level layout: responsive grid, cards, dropzone, tags, progress bars, animations

**Key design decisions:**
- CSS custom properties (`var()`) for a consistent color palette
- CSS Grid for the two-column input layout and three-column results grid
- `@media` queries ensure a fully responsive layout down to mobile screens
- No external CSS framework — keeps the bundle lean and styles fully controlled

---

## 3. Backend Technologies

### 3.1 Python

**Role:** Core programming language for all server-side logic, AI/NLP processing, and database operations.

**Why Python:**
- First-class support for AI/ML libraries (PyTorch, Hugging Face, SpaCy, scikit-learn)
- Readable syntax that keeps the NLP analysis code maintainable
- Mature ecosystem for file parsing (PyPDF2, python-docx)

### 3.2 Flask

**Role:** Lightweight WSGI web framework that exposes the AI processing layer as a REST API.

**Application structure:**

```
app.py  (factory)
  │
  ├── Blueprint: /api/resume
  │     ├── POST   /upload       ← accepts PDF/DOCX/TXT files
  │     ├── GET    /<id>         ← fetch parsed resume text
  │     ├── GET    /list         ← list stored resumes
  │     └── DELETE /<id>         ← remove resume + file
  │
  ├── Blueprint: /api/analysis
  │     ├── POST   /score        ← run AI analysis, return results
  │     └── GET    /history      ← retrieve past analyses
  │
  └── GET /api/health            ← liveness probe for deployment
```

**Flask extensions in use:**

| Extension | Purpose |
|-----------|---------|
| `flask-cors` | Permits cross-origin requests from React (port 3000) to Flask (port 5000) |
| `flask-pymongo` | Provides the `mongo` proxy object for zero-boilerplate MongoDB access |
| `python-dotenv` | Loads `SECRET_KEY`, `MONGO_URI`, and `FLASK_ENV` from the `.env` file |
| `Werkzeug` | `secure_filename()` sanitizes uploaded file names to prevent path traversal attacks |

**Why Flask over Django or FastAPI:**
- Flask's micro-framework design avoids unnecessary overhead for an API-only backend
- Blueprints provide clean separation between resume management and analysis logic
- Minimal configuration reduces setup friction in development

---

## 4. AI / NLP Stack

### 4.1 Transformer-Based Models (Hugging Face)

**Model used:** `all-MiniLM-L6-v2` via `sentence-transformers`

**Role:** Measures **semantic similarity** between the resume and the job description — capturing meaning even when exact words differ.

**How it works:**

```
Resume Text ──────────────────────────────────────┐
                                                   ▼
                                    SentenceTransformer.encode()
                                    (all-MiniLM-L6-v2 model)
                                                   │
                                          Dense Vectors (384-dim)
                                                   │
Job Description Text ─────────────────────────────┘
                                                   ▼
                                    cosine_similarity() [scikit-learn]
                                                   │
                                          Score: 0.0 → 1.0 → scaled to %
```

**Why transformer-based semantic similarity:**
- Traditional keyword matching fails when the resume says "built REST services" and the JD says "API development" — the transformer model understands these are the same
- `all-MiniLM-L6-v2` is optimized for sentence-level tasks and runs efficiently on CPU
- Contributes **25%** of the overall score

### 4.2 spaCy

**Role:** Handles NLP text processing — tokenization, part-of-speech tagging, lemmatization, and keyword extraction.

**Model used:** `en_core_web_sm` (English, small)

**Processing pipeline:**

```
Raw Text Input
      │
      ▼
spacy.load("en_core_web_sm")
      │
      ├── Tokenization     → splits text into individual tokens
      ├── POS Tagging      → labels each token (NOUN, PROPN, ADJ, VERB…)
      ├── Stop Word Filter → removes "the", "and", "is", etc.
      ├── Lemmatization    → normalizes "developing" → "develop"
      └── Keyword Set      → unique, meaningful content words
```

**Keyword overlap scoring:**

```
resume_keywords ∩ jd_keywords
─────────────────────────────  × 100  =  Keyword Match Score
     len(jd_keywords)
```

**Contributes 25%** of the overall score.

### 4.3 Regex-Based Skill Extraction

**Role:** Detects 130+ named technical and soft skills from a curated database using word-boundary regex matching.

```python
pattern = r"\b" + re.escape(skill.lower()) + r"\b"
re.search(pattern, text_lower)
```

Skills are grouped into categories: programming languages, frontend, backend, cloud/DevOps, databases, AI/ML, mobile, methodologies, and soft skills.

**Skill Match Score formula:**

```
len(resume_skills ∩ jd_skills)
──────────────────────────────  × 100  =  Skill Match Score
      len(jd_skills)
```

**Contributes 30%** of the overall score (highest weight — most direct signal for a job match).

### 4.4 Resume Quality Heuristics

**Role:** Evaluates resume structure and content quality independent of the job description.

| Check | Method |
|-------|--------|
| Length | Word count: 200–1000 words = ideal |
| Contact Info | Regex for email format and phone number patterns |
| Action Verbs | Keyword search for 19 strong verbs (developed, led, optimized…) |
| Quantifiable Metrics | Regex for patterns like `40%`, `$2M`, `10+` |
| Section Headers | Presence of: experience, education, skills, projects, summary |

**Contributes 20%** of the overall score.

### 4.5 Composite Scoring

```
Overall Score = (Skill Match × 0.30)
              + (Keyword Match × 0.25)
              + (Semantic Similarity × 0.25)
              + (Quality Assessment × 0.20)
```

---

## 5. Database Layer

### 5.1 MongoDB

**Role:** Primary document store for **resumes** and **analysis records**.

**Why MongoDB for this data:**
- Resume text and parsed content is **variable-length, semi-structured** — a document model is a natural fit
- No fixed schema means uploaded resumes with varying fields (text, metadata, filename) are stored without migration overhead
- Analysis results contain nested arrays (skill lists, suggestions, quality checks) that map directly to BSON documents

**Collections:**

#### `resumes`
```json
{
  "_id": ObjectId,
  "filename": "john_doe_resume.pdf",
  "stored_name": "a3f9e1_john_doe_resume.pdf",
  "text": "John Doe – Senior Software Engineer...",
  "uploaded_at": ISODate
}
```

#### `analyses`
```json
{
  "_id": ObjectId,
  "resume_id": "string",
  "job_description": "We are looking for...",
  "overall_score": 72.5,
  "created_at": ISODate
}
```

**Access pattern:** Flask backend accesses MongoDB via `flask-pymongo`, which exposes the `mongo.db` proxy. File uploads are stored on disk; only parsed text is stored in MongoDB.

### 5.2 PostgreSQL

**Role:** Relational data store for **structured, normalized data** — suitable for user accounts, job posting metadata, subscription/billing records, and audit logs where referential integrity and ACID transactions are required.

**Why PostgreSQL alongside MongoDB:**

| Use Case | MongoDB | PostgreSQL |
|----------|---------|------------|
| Resume documents | ✅ Variable schema | ❌ Rigid columns |
| Analysis results (nested) | ✅ Native nesting | ❌ Requires joins |
| User accounts | ❌ No FK constraints | ✅ Relational integrity |
| Job postings catalog | ❌ No complex queries | ✅ Full SQL power |
| Audit / billing records | ❌ No transactions | ✅ ACID transactions |

**Proposed schema (PostgreSQL):**

```sql
-- Users table
CREATE TABLE users (
    id          SERIAL PRIMARY KEY,
    email       VARCHAR(255) UNIQUE NOT NULL,
    created_at  TIMESTAMP DEFAULT NOW()
);

-- Job postings metadata
CREATE TABLE job_postings (
    id          SERIAL PRIMARY KEY,
    title       VARCHAR(255),
    company     VARCHAR(255),
    description TEXT,
    created_at  TIMESTAMP DEFAULT NOW()
);

-- Audit log
CREATE TABLE analysis_audit (
    id          SERIAL PRIMARY KEY,
    user_id     INTEGER REFERENCES users(id),
    resume_id   VARCHAR(24),
    score       NUMERIC(5,2),
    analyzed_at TIMESTAMP DEFAULT NOW()
);
```

**Connection:** Integrated into Flask via `psycopg2` or `SQLAlchemy` ORM.

---

## 6. Deployment & DevOps

### 6.1 Docker

**Role:** Packages every service (frontend, backend, database) into isolated, reproducible containers so the app runs identically on any machine.

**Container topology:**

```
docker-compose.yml
│
├── Service: mongodb
│     Image: mongo:7
│     Port:  27017:27017
│     Volume: mongo_data:/data/db (persistent)
│
├── Service: backend  (Flask API)
│     Build: ./backend/Dockerfile
│     Port:  5000:5000
│     Env:   FLASK_ENV, MONGO_URI
│     Depends on: mongodb
│
└── Service: frontend  (React)
      Build: ./frontend/Dockerfile
      Port:  3000:3000
      Env:   REACT_APP_API_URL
      Depends on: backend
```

**Why Docker:**
- Eliminates "works on my machine" issues across Windows, macOS, and Linux
- The Python ML environment (PyTorch, SpaCy, Transformers) is complex to reproduce — Docker pins all versions
- Enables one-command startup: `docker-compose up --build`

### 6.2 Cloud Deployment (AWS / Azure / GCP)

The containerized architecture maps directly to cloud-managed services:

#### AWS

| Component | AWS Service |
|-----------|------------|
| React Frontend | S3 Static Website + CloudFront CDN |
| Flask Backend | ECS Fargate (serverless containers) or Elastic Beanstalk |
| MongoDB | Amazon DocumentDB (MongoDB-compatible) or MongoDB Atlas |
| PostgreSQL | Amazon RDS (PostgreSQL) |
| File Uploads | Amazon S3 (replace local `uploads/` folder) |
| Load Balancing | Application Load Balancer (ALB) |
| Secrets | AWS Secrets Manager (replaces `.env`) |

#### Azure

| Component | Azure Service |
|-----------|--------------|
| React Frontend | Azure Static Web Apps |
| Flask Backend | Azure Container Instances or App Service |
| MongoDB | Azure Cosmos DB (MongoDB API) |
| PostgreSQL | Azure Database for PostgreSQL |
| File Uploads | Azure Blob Storage |

#### GCP

| Component | GCP Service |
|-----------|------------|
| React Frontend | Firebase Hosting |
| Flask Backend | Cloud Run (serverless containers) |
| MongoDB | MongoDB Atlas (on GCP) |
| PostgreSQL | Cloud SQL (PostgreSQL) |
| File Uploads | Google Cloud Storage |

**Production architecture on AWS (recommended):**

```
Users
  │  HTTPS
  ▼
CloudFront + S3  (React SPA)
  │  API calls
  ▼
Application Load Balancer
  │
  ▼
ECS Fargate  (Flask + AI models)
  │              │
  ▼              ▼
DocumentDB    RDS PostgreSQL
(MongoDB API) (Users / Audit)
  │
  ▼
S3  (resume file storage)
```

---

## 7. Component Interaction Flow

### Full Request Lifecycle — Resume Analysis

```
1. User uploads PDF / pastes text  (React UI)
        │
        │  multipart/form-data POST /api/resume/upload
        ▼
2. Flask receives file
        │
        ├── Werkzeug sanitizes filename
        ├── File saved to uploads/ (local) or S3 (cloud)
        └── Parser service extracts text
              ├── PDF  → PyPDF2
              ├── DOCX → python-docx
              └── TXT  → plain read
        │
        │  Parsed text stored in MongoDB (resumes collection)
        │  resume_id returned to React
        ▼
3. User pastes Job Description + clicks Analyze  (React UI)
        │
        │  JSON POST /api/analysis/score
        │  { resume_text, job_description }
        ▼
4. Flask routes to AI Analyzer
        │
        ├── SpaCy processes both texts  → keyword sets
        ├── Regex scans both texts      → skill sets
        ├── Sentence-Transformer encodes both texts → embeddings
        ├── Cosine similarity computed  → semantic score
        └── Quality heuristics run      → quality score
        │
        │  Weighted composite score calculated
        │  Suggestions generated
        │  Analysis record stored in MongoDB (analyses collection)
        │
        │  JSON response returned
        ▼
5. React receives analysis result
        │
        ├── ScoreDisplay  ← overall_score
        ├── SkillMatch    ← skill_match { matched, missing, extra }
        ├── KeywordMatch  ← keyword_match { matched, missing }
        ├── Quality       ← quality_assessment { checks }
        └── Suggestions   ← suggestions [ { category, priority, message } ]
```

---

## 8. Technology Selection Rationale

| Decision | Chosen | Alternative Considered | Reason |
|----------|--------|----------------------|--------|
| Frontend framework | React | Vue, Angular | Largest ecosystem; best component libraries for data viz |
| Backend framework | Flask | FastAPI, Django | Lightweight; perfect for an API-only service; simple blueprints |
| NLP library | spaCy | NLTK | SpaCy is production-grade, faster, and has better POS models |
| Semantic model | all-MiniLM-L6-v2 | BERT, GPT | Fast CPU inference; 384-dim embeddings; high accuracy for similarity |
| Document DB | MongoDB | CouchDB, DynamoDB | Best driver support with Flask; flexible schema for resume docs |
| Relational DB | PostgreSQL | MySQL, SQLite | ACID compliance; full-text search; best ORM support in Python |
| Containerization | Docker | Vagrant, bare metal | Industry standard; solves ML environment reproducibility |
| Cloud | AWS/Azure/GCP | Self-hosted | Managed services eliminate infrastructure maintenance; scales on demand |
