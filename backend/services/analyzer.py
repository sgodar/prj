"""Core AI/NLP Resume Analyzer.

Uses SpaCy for NER and keyword extraction,
Sentence-Transformers for semantic similarity scoring,
and rule-based heuristics for actionable improvement suggestions.
"""

import re
import spacy
from sklearn.metrics.pairwise import cosine_similarity
from sentence_transformers import SentenceTransformer


class ResumeAnalyzer:
    """Analyze resumes against job descriptions using NLP."""

    def __init__(self):
        # Load SpaCy model (small English model)
        try:
            self.nlp = spacy.load("en_core_web_sm")
        except OSError:
            from spacy.cli import download
            download("en_core_web_sm")
            self.nlp = spacy.load("en_core_web_sm")

        # Load sentence transformer for semantic matching
        self.sentence_model = SentenceTransformer("all-MiniLM-L6-v2")

        # Common technical skills for keyword matching
        self.tech_skills = self._load_skill_database()

    # ------------------------------------------------------------------
    # Public API
    # ------------------------------------------------------------------

    def analyze(self, resume_text: str, job_description: str) -> dict:
        """Run full analysis and return structured results."""
        resume_doc = self.nlp(resume_text.lower())
        jd_doc = self.nlp(job_description.lower())

        # 1. Extract keywords
        resume_keywords = self._extract_keywords(resume_doc)
        jd_keywords = self._extract_keywords(jd_doc)

        # 2. Skill matching
        resume_skills = self._extract_skills(resume_text)
        jd_skills = self._extract_skills(job_description)
        skill_match = self._compute_skill_match(resume_skills, jd_skills)

        # 3. Keyword overlap
        keyword_match = self._compute_keyword_overlap(resume_keywords, jd_keywords)

        # 4. Semantic similarity via sentence embeddings
        semantic_score = self._compute_semantic_similarity(resume_text, job_description)

        # 5. Resume quality checks
        quality = self._assess_quality(resume_text)

        # 6. Composite score (weighted)
        overall_score = round(
            skill_match["score"] * 0.30
            + keyword_match["score"] * 0.25
            + semantic_score * 0.25
            + quality["score"] * 0.20,
            1,
        )

        # 7. Generate improvement suggestions
        suggestions = self._generate_suggestions(
            resume_text, resume_skills, jd_skills,
            resume_keywords, jd_keywords, quality,
        )

        return {
            "overall_score": overall_score,
            "skill_match": skill_match,
            "keyword_match": keyword_match,
            "semantic_similarity": round(semantic_score, 1),
            "quality_assessment": quality,
            "suggestions": suggestions,
            "extracted_resume_skills": sorted(resume_skills),
            "extracted_jd_skills": sorted(jd_skills),
        }

    # ------------------------------------------------------------------
    # Keyword extraction
    # ------------------------------------------------------------------

    def _extract_keywords(self, doc) -> set:
        """Extract meaningful keywords (nouns, proper nouns, adjectives)."""
        stop_words = self.nlp.Defaults.stop_words
        keywords = set()
        for token in doc:
            if (
                token.pos_ in ("NOUN", "PROPN", "ADJ")
                and not token.is_stop
                and not token.is_punct
                and len(token.text) > 2
                and token.text not in stop_words
            ):
                keywords.add(token.lemma_)
        return keywords

    # ------------------------------------------------------------------
    # Skill extraction & matching
    # ------------------------------------------------------------------

    def _extract_skills(self, text: str) -> set:
        """Extract known skills from text using the skill database."""
        text_lower = text.lower()
        found = set()
        for skill in self.tech_skills:
            pattern = r"\b" + re.escape(skill.lower()) + r"\b"
            if re.search(pattern, text_lower):
                found.add(skill.lower())
        return found

    def _compute_skill_match(self, resume_skills: set, jd_skills: set) -> dict:
        if not jd_skills:
            return {"score": 50.0, "matched": [], "missing": [], "extra": sorted(resume_skills)}

        matched = resume_skills & jd_skills
        missing = jd_skills - resume_skills
        extra = resume_skills - jd_skills
        score = (len(matched) / len(jd_skills)) * 100 if jd_skills else 0

        return {
            "score": round(min(score, 100), 1),
            "matched": sorted(matched),
            "missing": sorted(missing),
            "extra": sorted(extra),
        }

    # ------------------------------------------------------------------
    # Keyword overlap
    # ------------------------------------------------------------------

    def _compute_keyword_overlap(self, resume_kw: set, jd_kw: set) -> dict:
        if not jd_kw:
            return {"score": 50.0, "matched": [], "missing": []}

        matched = resume_kw & jd_kw
        missing = jd_kw - resume_kw
        score = (len(matched) / len(jd_kw)) * 100

        return {
            "score": round(min(score, 100), 1),
            "matched": sorted(matched),
            "missing": sorted(list(missing)[:20]),  # cap at 20 for readability
        }

    # ------------------------------------------------------------------
    # Semantic similarity
    # ------------------------------------------------------------------

    def _compute_semantic_similarity(self, resume: str, jd: str) -> float:
        """Compute cosine similarity between sentence embeddings."""
        embeddings = self.sentence_model.encode([resume[:5000], jd[:5000]])
        sim = cosine_similarity([embeddings[0]], [embeddings[1]])[0][0]
        return float(max(0, min(sim * 100, 100)))

    # ------------------------------------------------------------------
    # Quality assessment
    # ------------------------------------------------------------------

    def _assess_quality(self, text: str) -> dict:
        """Heuristic resume quality checks."""
        checks = {}
        word_count = len(text.split())

        # Length check
        if 200 <= word_count <= 1000:
            checks["length"] = {"pass": True, "detail": f"{word_count} words (good)"}
        elif word_count < 200:
            checks["length"] = {"pass": False, "detail": f"{word_count} words (too short)"}
        else:
            checks["length"] = {"pass": False, "detail": f"{word_count} words (consider trimming)"}

        # Contact info
        has_email = bool(re.search(r"[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}", text))
        has_phone = bool(re.search(r"[\+]?[\d\s\-\(\)]{7,15}", text))
        checks["contact_info"] = {
            "pass": has_email and has_phone,
            "detail": f"Email: {'found' if has_email else 'missing'}, Phone: {'found' if has_phone else 'missing'}",
        }

        # Action verbs
        action_verbs = [
            "achieved", "built", "created", "delivered", "designed",
            "developed", "engineered", "implemented", "improved", "increased",
            "launched", "led", "managed", "optimized", "reduced",
            "resolved", "scaled", "streamlined", "transformed",
        ]
        text_lower = text.lower()
        found_verbs = [v for v in action_verbs if v in text_lower]
        checks["action_verbs"] = {
            "pass": len(found_verbs) >= 3,
            "detail": f"Found {len(found_verbs)} action verbs",
            "examples": found_verbs[:10],
        }

        # Quantifiable achievements
        has_numbers = len(re.findall(r"\d+%|\$\d+|\d+\+", text)) >= 2
        checks["quantifiable"] = {
            "pass": has_numbers,
            "detail": "Contains measurable achievements" if has_numbers else "Add numbers/metrics to highlight impact",
        }

        # Section headers
        common_sections = ["experience", "education", "skills", "projects", "summary", "objective"]
        found_sections = [s for s in common_sections if s in text_lower]
        checks["sections"] = {
            "pass": len(found_sections) >= 3,
            "detail": f"Sections found: {', '.join(found_sections)}",
        }

        passed = sum(1 for c in checks.values() if c["pass"])
        total = len(checks)
        score = (passed / total) * 100

        return {"score": round(score, 1), "checks": checks}

    # ------------------------------------------------------------------
    # Improvement suggestions
    # ------------------------------------------------------------------

    def _generate_suggestions(
        self, resume_text, resume_skills, jd_skills,
        resume_kw, jd_kw, quality,
    ) -> list:
        """Generate actionable improvement suggestions."""
        suggestions = []

        # Missing skills
        missing_skills = jd_skills - resume_skills
        if missing_skills:
            top_missing = sorted(missing_skills)[:8]
            suggestions.append({
                "category": "Missing Skills",
                "priority": "high",
                "message": f"Add these in-demand skills if you have experience with them: {', '.join(top_missing)}",
            })

        # Missing keywords
        missing_kw = jd_kw - resume_kw
        if len(missing_kw) > 5:
            top_kw = sorted(missing_kw)[:8]
            suggestions.append({
                "category": "Keyword Optimization",
                "priority": "medium",
                "message": f"Consider incorporating these keywords: {', '.join(top_kw)}",
            })

        # Quality-based suggestions
        checks = quality["checks"]
        if not checks.get("contact_info", {}).get("pass"):
            suggestions.append({
                "category": "Contact Information",
                "priority": "high",
                "message": "Ensure your email address and phone number are clearly listed.",
            })

        if not checks.get("action_verbs", {}).get("pass"):
            suggestions.append({
                "category": "Action Verbs",
                "priority": "medium",
                "message": "Use strong action verbs (e.g., 'developed', 'implemented', 'optimized') to describe your achievements.",
            })

        if not checks.get("quantifiable", {}).get("pass"):
            suggestions.append({
                "category": "Quantifiable Achievements",
                "priority": "high",
                "message": "Add metrics and numbers (e.g., 'Reduced load time by 40%', 'Managed team of 5') to demonstrate impact.",
            })

        if not checks.get("length", {}).get("pass"):
            word_count = len(resume_text.split())
            if word_count < 200:
                suggestions.append({
                    "category": "Resume Length",
                    "priority": "medium",
                    "message": "Your resume seems too short. Expand on your experience, projects, and skills.",
                })
            else:
                suggestions.append({
                    "category": "Resume Length",
                    "priority": "low",
                    "message": "Your resume is lengthy. Focus on the most relevant experiences and keep it to 1-2 pages.",
                })

        if not checks.get("sections", {}).get("pass"):
            suggestions.append({
                "category": "Resume Structure",
                "priority": "medium",
                "message": "Add clear section headers: Summary, Experience, Education, Skills, and Projects.",
            })

        # ATS optimization
        suggestions.append({
            "category": "ATS Optimization",
            "priority": "low",
            "message": "Use a clean format without tables, images, or unusual fonts to pass Applicant Tracking Systems.",
        })

        return suggestions

    # ------------------------------------------------------------------
    # Skill database
    # ------------------------------------------------------------------

    @staticmethod
    def _load_skill_database() -> list:
        """Return a comprehensive list of technical and soft skills."""
        return [
            # Programming languages
            "Python", "JavaScript", "TypeScript", "Java", "C++", "C#", "Go", "Rust",
            "Ruby", "PHP", "Swift", "Kotlin", "Scala", "R", "MATLAB", "Perl", "Lua",
            "Dart", "Elixir", "Haskell", "SQL", "HTML", "CSS", "Bash", "Shell",
            # Frontend
            "React", "Angular", "Vue", "Svelte", "Next.js", "Nuxt", "jQuery",
            "Bootstrap", "Tailwind CSS", "Material UI", "Redux", "Webpack", "Vite",
            # Backend
            "Node.js", "Express", "Django", "Flask", "FastAPI", "Spring Boot",
            "ASP.NET", "Ruby on Rails", "Laravel", "NestJS", "GraphQL", "REST API",
            # Databases
            "PostgreSQL", "MySQL", "MongoDB", "Redis", "SQLite", "Cassandra",
            "DynamoDB", "Elasticsearch", "Firebase", "Oracle", "SQL Server",
            # Cloud & DevOps
            "AWS", "Azure", "GCP", "Docker", "Kubernetes", "Terraform",
            "Jenkins", "GitHub Actions", "CI/CD", "Ansible", "Nginx", "Linux",
            # Data & AI/ML
            "Machine Learning", "Deep Learning", "NLP", "Computer Vision",
            "TensorFlow", "PyTorch", "Scikit-learn", "Pandas", "NumPy",
            "Keras", "OpenCV", "SpaCy", "Hugging Face", "LLM", "GPT",
            "Data Analysis", "Data Science", "Data Engineering", "ETL",
            "Apache Spark", "Hadoop", "Airflow", "Power BI", "Tableau",
            # Mobile
            "React Native", "Flutter", "iOS", "Android", "SwiftUI",
            # Tools
            "Git", "GitHub", "GitLab", "Jira", "Confluence", "Figma",
            "VS Code", "Postman", "Swagger",
            # Methodologies
            "Agile", "Scrum", "Kanban", "TDD", "BDD", "Microservices",
            "Design Patterns", "System Design", "Object-Oriented",
            # Soft skills
            "Leadership", "Communication", "Problem Solving", "Teamwork",
            "Project Management", "Critical Thinking", "Time Management",
            "Collaboration", "Mentoring", "Presentation",
            # Security
            "Cybersecurity", "OWASP", "Penetration Testing", "Encryption",
            "OAuth", "JWT", "SSL/TLS",
        ]
