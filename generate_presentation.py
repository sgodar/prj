"""Generate a demo presentation (PPTX) for the AI Resume Checker project."""

from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

# ── Colors ──────────────────────────────────────────────────────
DARK_BLUE = RGBColor(0x1E, 0x3A, 0x5F)
BLUE = RGBColor(0x25, 0x63, 0xEB)
LIGHT_BLUE = RGBColor(0xDB, 0xEA, 0xFE)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
BLACK = RGBColor(0x1E, 0x29, 0x3B)
GRAY = RGBColor(0x64, 0x74, 0x8B)
GREEN = RGBColor(0x16, 0xA3, 0x4A)
RED = RGBColor(0xDC, 0x26, 0x26)
AMBER = RGBColor(0xD9, 0x77, 0x06)
LIGHT_GRAY = RGBColor(0xF0, 0xF4, 0xF8)
CARD_BG = RGBColor(0xF8, 0xFA, 0xFC)


def add_bg(slide, color=LIGHT_GRAY):
    """Set slide background color."""
    bg = slide.background
    fill = bg.fill
    fill.solid()
    fill.fore_color.rgb = color


def add_shape_bg(slide, left, top, width, height, color):
    """Add a colored rectangle shape."""
    shape = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, left, top, width, height)
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def set_text(tf, text, size=18, bold=False, color=BLACK, alignment=PP_ALIGN.LEFT):
    """Set the text of a text frame."""
    tf.clear()
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.text = text
    p.font.size = Pt(size)
    p.font.bold = bold
    p.font.color.rgb = color
    p.alignment = alignment
    return p


def add_para(tf, text, size=16, bold=False, color=BLACK, space_before=Pt(6), bullet=False):
    """Add a paragraph to a text frame."""
    p = tf.add_paragraph()
    p.text = text
    p.font.size = Pt(size)
    p.font.bold = bold
    p.font.color.rgb = color
    p.space_before = space_before
    if bullet:
        p.level = 0
    return p


def add_title_bar(slide, title_text, subtitle_text=None):
    """Add a blue title bar at the top of a content slide."""
    bar = add_shape_bg(slide, Inches(0), Inches(0), Inches(13.33), Inches(1.4), DARK_BLUE)
    tf = bar.text_frame
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    tf.margin_left = Inches(0.8)
    set_text(tf, title_text, size=32, bold=True, color=WHITE)
    if subtitle_text:
        add_para(tf, subtitle_text, size=16, color=RGBColor(0xBF, 0xDB, 0xFE))


def add_card(slide, left, top, width, height, title, bullets, title_color=BLUE):
    """Add a card-like rounded rectangle with title and bullet points."""
    card = add_shape_bg(slide, left, top, width, height, WHITE)
    tf = card.text_frame
    tf.word_wrap = True
    tf.margin_left = Inches(0.25)
    tf.margin_right = Inches(0.25)
    tf.margin_top = Inches(0.2)
    set_text(tf, title, size=18, bold=True, color=title_color)
    for b in bullets:
        add_para(tf, f"• {b}", size=13, color=BLACK, space_before=Pt(4))


# ══════════════════════════════════════════════════════════════════
#  BUILD PRESENTATION
# ══════════════════════════════════════════════════════════════════

prs = Presentation()
prs.slide_width = Inches(13.33)
prs.slide_height = Inches(7.5)

# ── SLIDE 1: Title Slide ─────────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])  # blank
add_bg(slide, DARK_BLUE)

# Accent line
add_shape_bg(slide, Inches(5.6), Inches(1.8), Inches(2.2), Inches(0.06), BLUE)

# Title
txBox = slide.shapes.add_textbox(Inches(1.5), Inches(2.1), Inches(10.33), Inches(1.5))
tf = txBox.text_frame
set_text(tf, "AI Resume Checker", size=48, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)
add_para(tf, "Score Your Resume Against Job Descriptions with AI-Powered Analysis",
         size=20, color=RGBColor(0xBF, 0xDB, 0xFE), space_before=Pt(12))
tf.paragraphs[1].alignment = PP_ALIGN.CENTER

# Bottom info
txBox2 = slide.shapes.add_textbox(Inches(1.5), Inches(5.2), Inches(10.33), Inches(1))
tf2 = txBox2.text_frame
set_text(tf2, "Full-Stack Project Demo  |  React · Flask · SpaCy · Transformers · MongoDB",
         size=16, color=RGBColor(0x93, 0xC5, 0xFD), alignment=PP_ALIGN.CENTER)
add_para(tf2, "2026", size=14, color=RGBColor(0x93, 0xC5, 0xFD), space_before=Pt(8))
tf2.paragraphs[1].alignment = PP_ALIGN.CENTER


# ── SLIDE 2: Problem Statement ───────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "The Problem", "Why do we need an AI Resume Checker?")

problems = [
    ("70%+", "of resumes are rejected by ATS\nbefore a human ever reads them"),
    ("Skills Gap", "Candidates often miss critical keywords\nthat match the job description"),
    ("No Feedback", "Job seekers have no way to know\nwhy their resume was rejected"),
    ("Time Wasted", "Manual resume tailoring for each\njob posting is slow and error-prone"),
]
for i, (stat, desc) in enumerate(problems):
    left = Inches(0.6 + i * 3.15)
    card = add_shape_bg(slide, left, Inches(2.0), Inches(2.9), Inches(3.2), WHITE)
    tf = card.text_frame
    tf.word_wrap = True
    tf.margin_left = Inches(0.2)
    tf.margin_top = Inches(0.3)
    set_text(tf, stat, size=30, bold=True, color=BLUE, alignment=PP_ALIGN.CENTER)
    add_para(tf, desc, size=14, color=GRAY, space_before=Pt(12))
    tf.paragraphs[1].alignment = PP_ALIGN.CENTER

# Bottom statement
txBox = slide.shapes.add_textbox(Inches(0.8), Inches(5.6), Inches(11.73), Inches(0.8))
tf = txBox.text_frame
set_text(tf, "Our Solution: An AI-powered tool that instantly scores, analyzes, and improves resumes.",
         size=18, bold=True, color=DARK_BLUE, alignment=PP_ALIGN.CENTER)


# ── SLIDE 3: Solution Overview ────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "Our Solution", "What the AI Resume Checker does")

features = [
    ("📄  Resume Upload", "Upload PDF, DOCX, or TXT files\nor paste resume text directly"),
    ("🎯  Skill Matching", "Compares 130+ skills between\nyour resume and the job description"),
    ("🔑  Keyword Analysis", "NLP-powered extraction of\nimportant keywords and overlap %"),
    ("🧠  Semantic Similarity", "Transformer model measures\nmeaning-level relevance (not just words)"),
    ("✅  Quality Assessment", "Checks contact info, action verbs,\nmetrics, sections, and length"),
    ("💡  Suggestions", "Prioritized, actionable improvements\nto boost your employability"),
]
for i, (title, desc) in enumerate(features):
    col = i % 3
    row = i // 3
    left = Inches(0.6 + col * 4.1)
    top = Inches(1.8 + row * 2.6)
    card = add_shape_bg(slide, left, top, Inches(3.8), Inches(2.2), WHITE)
    tf = card.text_frame
    tf.word_wrap = True
    tf.margin_left = Inches(0.2)
    tf.margin_top = Inches(0.25)
    set_text(tf, title, size=18, bold=True, color=DARK_BLUE)
    add_para(tf, desc, size=13, color=GRAY, space_before=Pt(10))


# ── SLIDE 4: Tech Stack ──────────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "Technology Stack", "Full-stack architecture with AI/NLP integration")

stacks = [
    ("Frontend", BLUE, [
        "React.js 18 – Component-based SPA",
        "HTML5 / CSS3 – Responsive design",
        "Axios – HTTP client for API calls",
        "React-Dropzone – Drag & drop uploads",
        "React-Toastify – Notifications",
    ]),
    ("Backend", GREEN, [
        "Python 3.11 – Core language",
        "Flask – REST API framework",
        "Flask-CORS – Cross-origin support",
        "Flask-PyMongo – MongoDB connector",
        "Gunicorn – Production WSGI server",
    ]),
    ("AI / NLP", RGBColor(0x7C, 0x3A, 0xED), [
        "SpaCy – Tokenization & keyword extraction",
        "Sentence-Transformers – Semantic similarity",
        "all-MiniLM-L6-v2 – Transformer model",
        "scikit-learn – Cosine similarity",
        "PyPDF2 / python-docx – File parsing",
    ]),
    ("Database & DevOps", AMBER, [
        "MongoDB – Document storage (resumes)",
        "PostgreSQL – Relational data (users)",
        "Docker – Containerization",
        "Docker Compose – Multi-service orchestration",
        "AWS / Azure / GCP – Cloud deployment",
    ]),
]

for i, (title, color, items) in enumerate(stacks):
    left = Inches(0.4 + i * 3.2)
    add_card(slide, left, Inches(1.8), Inches(3.0), Inches(4.6), title, items, title_color=color)


# ── SLIDE 5: Architecture Diagram ────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "System Architecture", "How components interact")

# Client tier
add_shape_bg(slide, Inches(4.2), Inches(1.8), Inches(5.0), Inches(0.9), BLUE)
t = slide.shapes[-1].text_frame
t.vertical_anchor = MSO_ANCHOR.MIDDLE
t.margin_left = Inches(0.2)
set_text(t, "  React.js Frontend  (port 3000)", size=16, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)

# Arrow 1
a1 = slide.shapes.add_shape(MSO_SHAPE.DOWN_ARROW, Inches(6.4), Inches(2.75), Inches(0.5), Inches(0.55))
a1.fill.solid(); a1.fill.fore_color.rgb = GRAY; a1.line.fill.background()
txb = slide.shapes.add_textbox(Inches(7.1), Inches(2.8), Inches(2), Inches(0.4))
set_text(txb.text_frame, "REST / JSON", size=11, color=GRAY)

# Application tier
add_shape_bg(slide, Inches(2.5), Inches(3.4), Inches(8.3), Inches(1.6), DARK_BLUE)
t2 = slide.shapes[-1].text_frame
t2.vertical_anchor = MSO_ANCHOR.MIDDLE
t2.margin_left = Inches(0.3)
set_text(t2, "  Flask REST API  (port 5000)", size=16, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)
add_para(t2, "SpaCy  ·  Sentence-Transformers  ·  scikit-learn  ·  PyPDF2", size=13,
         color=RGBColor(0x93, 0xC5, 0xFD), space_before=Pt(4))
t2.paragraphs[1].alignment = PP_ALIGN.CENTER

# Arrow 2
a2 = slide.shapes.add_shape(MSO_SHAPE.DOWN_ARROW, Inches(6.4), Inches(5.1), Inches(0.5), Inches(0.55))
a2.fill.solid(); a2.fill.fore_color.rgb = GRAY; a2.line.fill.background()

# Data tier – MongoDB
add_shape_bg(slide, Inches(2.8), Inches(5.8), Inches(3.5), Inches(0.9), GREEN)
t3 = slide.shapes[-1].text_frame
t3.vertical_anchor = MSO_ANCHOR.MIDDLE
t3.margin_left = Inches(0.2)
set_text(t3, "  MongoDB  (port 27017)", size=15, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)

# Data tier – PostgreSQL
add_shape_bg(slide, Inches(7.0), Inches(5.8), Inches(3.5), Inches(0.9), AMBER)
t4 = slide.shapes[-1].text_frame
t4.vertical_anchor = MSO_ANCHOR.MIDDLE
t4.margin_left = Inches(0.2)
set_text(t4, "  PostgreSQL  (port 5432)", size=15, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)


# ── SLIDE 6: AI Scoring Methodology ──────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "AI Scoring Methodology", "How the overall score is calculated")

scores = [
    ("Skill Match", "30%", "Regex-based extraction of 130+ tech/soft skills.\nMatched ÷ Required × 100", BLUE),
    ("Keyword Overlap", "25%", "SpaCy NLP keyword extraction.\nResume ∩ JD keywords ÷ JD keywords × 100", GREEN),
    ("Semantic Similarity", "25%", "Sentence-Transformer encodes both texts.\nCosine similarity between 384-dim vectors.", RGBColor(0x7C, 0x3A, 0xED)),
    ("Resume Quality", "20%", "Heuristic checks: length, contact info,\naction verbs, metrics, section headers.", AMBER),
]

for i, (name, weight, desc, color) in enumerate(scores):
    left = Inches(0.4 + i * 3.2)
    card = add_shape_bg(slide, left, Inches(1.8), Inches(3.0), Inches(3.0), WHITE)

    # Color bar at top of card
    add_shape_bg(slide, left, Inches(1.8), Inches(3.0), Inches(0.08), color)

    tf = card.text_frame
    tf.word_wrap = True
    tf.margin_left = Inches(0.2)
    tf.margin_top = Inches(0.25)
    set_text(tf, name, size=18, bold=True, color=color)
    add_para(tf, f"Weight: {weight}", size=22, bold=True, color=BLACK, space_before=Pt(8))
    add_para(tf, desc, size=12, color=GRAY, space_before=Pt(10))

# Formula box
formula_box = add_shape_bg(slide, Inches(1.5), Inches(5.2), Inches(10.33), Inches(1.3), DARK_BLUE)
tf = formula_box.text_frame
tf.vertical_anchor = MSO_ANCHOR.MIDDLE
tf.margin_left = Inches(0.3)
set_text(tf, "Overall Score  =  (Skill × 0.30)  +  (Keywords × 0.25)  +  (Semantic × 0.25)  +  (Quality × 0.20)",
         size=20, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)


# ── SLIDE 7: API Endpoints ───────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "REST API Endpoints", "Flask backend API reference")

endpoints = [
    ("POST", "/api/resume/upload", "Upload a resume file (PDF/DOCX/TXT)"),
    ("GET", "/api/resume/<id>", "Get a parsed resume by ID"),
    ("GET", "/api/resume/list", "List all uploaded resumes"),
    ("DELETE", "/api/resume/<id>", "Delete a resume and its file"),
    ("POST", "/api/analysis/score", "Score resume against job description"),
    ("GET", "/api/analysis/history", "View past analysis results"),
    ("GET", "/api/health", "Health check / liveness probe"),
]

# Table header
header_y = Inches(1.8)
add_shape_bg(slide, Inches(0.8), header_y, Inches(1.5), Inches(0.5), DARK_BLUE)
t = slide.shapes[-1].text_frame; t.vertical_anchor = MSO_ANCHOR.MIDDLE; t.margin_left = Inches(0.15)
set_text(t, "Method", size=14, bold=True, color=WHITE)

add_shape_bg(slide, Inches(2.3), header_y, Inches(4.0), Inches(0.5), DARK_BLUE)
t = slide.shapes[-1].text_frame; t.vertical_anchor = MSO_ANCHOR.MIDDLE; t.margin_left = Inches(0.15)
set_text(t, "Endpoint", size=14, bold=True, color=WHITE)

add_shape_bg(slide, Inches(6.3), header_y, Inches(6.2), Inches(0.5), DARK_BLUE)
t = slide.shapes[-1].text_frame; t.vertical_anchor = MSO_ANCHOR.MIDDLE; t.margin_left = Inches(0.15)
set_text(t, "Description", size=14, bold=True, color=WHITE)

for i, (method, path, desc) in enumerate(endpoints):
    y = Inches(2.35 + i * 0.6)
    bg = WHITE if i % 2 == 0 else CARD_BG
    m_color = GREEN if method == "GET" else BLUE if method == "POST" else RED

    add_shape_bg(slide, Inches(0.8), y, Inches(1.5), Inches(0.5), bg)
    t = slide.shapes[-1].text_frame; t.vertical_anchor = MSO_ANCHOR.MIDDLE; t.margin_left = Inches(0.15)
    set_text(t, method, size=13, bold=True, color=m_color)

    add_shape_bg(slide, Inches(2.3), y, Inches(4.0), Inches(0.5), bg)
    t = slide.shapes[-1].text_frame; t.vertical_anchor = MSO_ANCHOR.MIDDLE; t.margin_left = Inches(0.15)
    set_text(t, path, size=13, color=BLACK)

    add_shape_bg(slide, Inches(6.3), y, Inches(6.2), Inches(0.5), bg)
    t = slide.shapes[-1].text_frame; t.vertical_anchor = MSO_ANCHOR.MIDDLE; t.margin_left = Inches(0.15)
    set_text(t, desc, size=13, color=GRAY)


# ── SLIDE 8: Demo Walkthrough ────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "Live Demo Walkthrough", "Step-by-step user flow")

steps = [
    ("Step 1", "Upload Resume", "Drag & drop PDF/DOCX file\nor paste resume text directly\ninto the left panel."),
    ("Step 2", "Enter Job Description", "Paste the full job description\nfrom the target position\ninto the right panel."),
    ("Step 3", "Click Analyze", "AI processes both texts —\nSpaCy extracts keywords,\nTransformer computes similarity."),
    ("Step 4", "View Results", "See overall score, matched\nand missing skills, keyword\noverlap, and quality checks."),
    ("Step 5", "Read Suggestions", "Get prioritized, actionable\nimprovements to boost\nyour resume score."),
]

for i, (step, title, desc) in enumerate(steps):
    left = Inches(0.3 + i * 2.6)
    # Step number circle
    circle = slide.shapes.add_shape(MSO_SHAPE.OVAL, left + Inches(0.85), Inches(1.8), Inches(0.7), Inches(0.7))
    circle.fill.solid(); circle.fill.fore_color.rgb = BLUE; circle.line.fill.background()
    ct = circle.text_frame
    ct.vertical_anchor = MSO_ANCHOR.MIDDLE
    set_text(ct, str(i + 1), size=22, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)

    # Card below
    card = add_shape_bg(slide, left, Inches(2.7), Inches(2.4), Inches(3.5), WHITE)
    tf = card.text_frame
    tf.word_wrap = True
    tf.margin_left = Inches(0.15)
    tf.margin_top = Inches(0.2)
    set_text(tf, title, size=16, bold=True, color=DARK_BLUE, alignment=PP_ALIGN.CENTER)
    add_para(tf, desc, size=12, color=GRAY, space_before=Pt(10))
    tf.paragraphs[1].alignment = PP_ALIGN.CENTER


# ── SLIDE 9: Sample Output ───────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "Sample Analysis Output", "What the user sees after clicking Analyze")

# Overall Score card
score_card = add_shape_bg(slide, Inches(0.5), Inches(1.8), Inches(3.8), Inches(2.3), WHITE)
tf = score_card.text_frame
tf.word_wrap = True
tf.margin_left = Inches(0.25)
tf.margin_top = Inches(0.2)
set_text(tf, "Overall Score", size=20, bold=True, color=DARK_BLUE)
add_para(tf, "72.5%", size=48, bold=True, color=GREEN, space_before=Pt(6))
add_para(tf, "Good Match", size=16, bold=True, color=GREEN, space_before=Pt(2))

# Skill Match card
skill_card = add_shape_bg(slide, Inches(4.6), Inches(1.8), Inches(4.0), Inches(2.3), WHITE)
tf = skill_card.text_frame
tf.word_wrap = True; tf.margin_left = Inches(0.2); tf.margin_top = Inches(0.15)
set_text(tf, "Skill Match — 66.7%", size=16, bold=True, color=BLUE)
add_para(tf, "✅ Matched: python, flask, git, react", size=12, color=GREEN, space_before=Pt(6))
add_para(tf, "❌ Missing: docker, aws, kubernetes", size=12, color=RED, space_before=Pt(4))
add_para(tf, "➕ Extra: angular, vue, svelte", size=12, color=BLUE, space_before=Pt(4))

# Keyword + Quality
kw_card = add_shape_bg(slide, Inches(8.9), Inches(1.8), Inches(4.0), Inches(2.3), WHITE)
tf = kw_card.text_frame
tf.word_wrap = True; tf.margin_left = Inches(0.2); tf.margin_top = Inches(0.15)
set_text(tf, "Keyword Match — 58.3%", size=16, bold=True, color=GREEN)
add_para(tf, "✅ development, api, testing, design", size=12, color=GREEN, space_before=Pt(6))
add_para(tf, "❌ deployment, monitoring, ci/cd", size=12, color=RED, space_before=Pt(4))
add_para(tf, "", size=6, color=BLACK)
add_para(tf, "Semantic Similarity: 74.2%", size=13, bold=True, color=RGBColor(0x7C, 0x3A, 0xED), space_before=Pt(4))

# Suggestions card
sug_card = add_shape_bg(slide, Inches(0.5), Inches(4.4), Inches(12.4), Inches(2.6), WHITE)
tf = sug_card.text_frame
tf.word_wrap = True; tf.margin_left = Inches(0.3); tf.margin_top = Inches(0.2)
set_text(tf, "💡 Improvement Suggestions", size=18, bold=True, color=DARK_BLUE)
suggestions = [
    ("[HIGH]  Missing Skills — Add docker, aws, kubernetes if you have experience.",
     RED),
    ("[HIGH]  Quantifiable Achievements — Add metrics like 'Reduced load time by 40%'.",
     RED),
    ("[MEDIUM]  Keyword Optimization — Incorporate: deployment, monitoring, ci/cd.",
     AMBER),
    ("[MEDIUM]  Action Verbs — Use strong verbs: developed, optimized, engineered.",
     AMBER),
    ("[LOW]  ATS Optimization — Use clean format without tables or images.",
     BLUE),
]
for text, color in suggestions:
    add_para(tf, text, size=12, color=color, space_before=Pt(4))


# ── SLIDE 10: Project Structure ───────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "Project Structure", "Clean separation of concerns")

# Left – Backend
be_card = add_shape_bg(slide, Inches(0.5), Inches(1.8), Inches(6.0), Inches(5.2), WHITE)
tf = be_card.text_frame
tf.word_wrap = True; tf.margin_left = Inches(0.3); tf.margin_top = Inches(0.2)
set_text(tf, "Backend  (Python / Flask)", size=18, bold=True, color=DARK_BLUE)
backend_tree = """backend/
├── app.py                ← Flask app factory
├── config.py             ← Environment config
├── requirements.txt     ← Python dependencies
├── Dockerfile
├── routes/
│   ├── resume_routes.py  ← Upload, CRUD endpoints
│   └── analysis_routes.py ← Scoring API
└── services/
    ├── parser.py          ← PDF/DOCX/TXT parser
    └── analyzer.py        ← Core AI/NLP engine"""
add_para(tf, backend_tree, size=11, color=BLACK, space_before=Pt(8))

# Right – Frontend
fe_card = add_shape_bg(slide, Inches(6.8), Inches(1.8), Inches(6.0), Inches(5.2), WHITE)
tf = fe_card.text_frame
tf.word_wrap = True; tf.margin_left = Inches(0.3); tf.margin_top = Inches(0.2)
set_text(tf, "Frontend  (React)", size=18, bold=True, color=BLUE)
frontend_tree = """frontend/
├── package.json
├── Dockerfile
├── public/
│   └── index.html
└── src/
    ├── App.js              ← Root component
    ├── index.js             ← Entry point
    ├── api/
    │   └── resumeApi.js    ← Axios API client
    ├── components/
    │   ├── Header.js
    │   ├── ResumeUploader.js
    │   ├── JobDescriptionInput.js
    │   ├── ScoreDisplay.js
    │   ├── SkillMatch.js
    │   ├── KeywordMatch.js
    │   ├── QualityAssessment.js
    │   └── Suggestions.js
    └── styles/
        ├── index.css  &  App.css"""
add_para(tf, frontend_tree, size=11, color=BLACK, space_before=Pt(8))


# ── SLIDE 11: Setup & Deployment ─────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "Setup & Deployment", "Getting started on Windows")

# Docker method
add_card(slide, Inches(0.5), Inches(1.8), Inches(5.8), Inches(2.3),
         "Option A: Docker (Recommended)", [
             "Install Docker Desktop for Windows",
             "Run: docker-compose up --build",
             "Opens MongoDB + Flask + React automatically",
             "Access at http://localhost:3000",
         ], title_color=BLUE)

# Manual method
add_card(slide, Inches(7.0), Inches(1.8), Inches(5.8), Inches(2.3),
         "Option B: Manual Setup", [
             "Install Python 3.10+, Node.js 18+, MongoDB",
             "Run: SETUP.bat (automated installer)",
             "Or follow WINDOWS-SETUP-MANUAL.md",
             "Start with: START-APP.bat",
         ], title_color=GREEN)

# Batch files
add_card(slide, Inches(0.5), Inches(4.5), Inches(12.3), Inches(2.3),
         "Included Batch Files for Windows", [
             "SETUP.bat — One-time automated setup: creates venv, installs pip & npm packages, downloads SpaCy model",
             "START-APP.bat — One-click launch: starts MongoDB, Flask backend, React frontend, opens browser",
             "STOP-APP.bat — Stops all running services (kills Python and Node processes)",
         ], title_color=DARK_BLUE)


# ── SLIDE 12: Future Enhancements ────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide)
add_title_bar(slide, "Future Enhancements", "Roadmap for v2.0")

enhancements = [
    ("🤖  LLM Integration", [
        "GPT/Claude-powered rewrite suggestions",
        "Auto-generate tailored resume bullet points",
        "Context-aware section recommendations",
    ]),
    ("👤  User Accounts", [
        "Authentication with JWT/OAuth",
        "Save multiple resumes per profile",
        "Track improvement over time",
    ]),
    ("📊  Advanced Analytics", [
        "Industry benchmarking dashboards",
        "Trend analysis across job markets",
        "Salary prediction from skill match",
    ]),
    ("🌐  Extended Platform", [
        "LinkedIn profile import",
        "Browser extension for job boards",
        "Mobile app (React Native)",
    ]),
]

for i, (title, items) in enumerate(enhancements):
    col = i % 4
    left = Inches(0.3 + col * 3.2)
    add_card(slide, left, Inches(1.8), Inches(3.0), Inches(4.0), title, items, title_color=DARK_BLUE)


# ── SLIDE 13: Thank You ──────────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_bg(slide, DARK_BLUE)

add_shape_bg(slide, Inches(5.6), Inches(2.2), Inches(2.2), Inches(0.06), BLUE)

txBox = slide.shapes.add_textbox(Inches(1.5), Inches(2.5), Inches(10.33), Inches(2.0))
tf = txBox.text_frame
set_text(tf, "Thank You!", size=52, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER)
add_para(tf, "Questions & Live Demo", size=24, color=RGBColor(0xBF, 0xDB, 0xFE), space_before=Pt(16))
tf.paragraphs[1].alignment = PP_ALIGN.CENTER

txBox2 = slide.shapes.add_textbox(Inches(2.5), Inches(5.0), Inches(8.33), Inches(1.0))
tf2 = txBox2.text_frame
set_text(tf2, "Backend: http://localhost:5000/api/health    |    Frontend: http://localhost:3000",
         size=14, color=RGBColor(0x93, 0xC5, 0xFD), alignment=PP_ALIGN.CENTER)
add_para(tf2, "React  ·  Flask  ·  SpaCy  ·  Transformers  ·  MongoDB  ·  PostgreSQL  ·  Docker",
         size=13, color=RGBColor(0x93, 0xC5, 0xFD), space_before=Pt(8))
tf2.paragraphs[1].alignment = PP_ALIGN.CENTER


# ── SAVE ──────────────────────────────────────────────────────────
output_path = "AI_Resume_Checker_Demo.pptx"
prs.save(output_path)
print(f"Presentation saved: {output_path}")
print(f"Total slides: {len(prs.slides)}")
