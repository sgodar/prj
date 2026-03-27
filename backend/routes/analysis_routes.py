"""Analysis routes – score resume against job description."""

from datetime import datetime, timezone
from flask import Blueprint, request, jsonify
from app import mongo
from services.analyzer import ResumeAnalyzer

analysis_bp = Blueprint("analysis", __name__)
analyzer = ResumeAnalyzer()


@analysis_bp.route("/score", methods=["POST"])
def score_resume():
    """Score a resume against a job description and return feedback."""
    data = request.get_json()
    if not data:
        return jsonify({"error": "JSON body required"}), 400

    resume_text = data.get("resume_text", "").strip()
    job_description = data.get("job_description", "").strip()
    resume_id = data.get("resume_id")

    # If resume_id provided, fetch text from DB
    if resume_id and not resume_text:
        from bson.objectid import ObjectId
        try:
            resume = mongo.db.resumes.find_one({"_id": ObjectId(resume_id)})
            if resume:
                resume_text = resume["text"]
        except Exception:
            pass

    if not resume_text:
        return jsonify({"error": "Resume text is required"}), 400
    if not job_description:
        return jsonify({"error": "Job description is required"}), 400

    result = analyzer.analyze(resume_text, job_description)

    # Persist analysis record
    analysis_doc = {
        "resume_id": resume_id,
        "job_description": job_description[:2000],
        "overall_score": result["overall_score"],
        "created_at": datetime.now(timezone.utc),
    }
    mongo.db.analyses.insert_one(analysis_doc)

    return jsonify(result)


@analysis_bp.route("/history", methods=["GET"])
def analysis_history():
    """Return recent analysis history."""
    analyses = (
        mongo.db.analyses.find()
        .sort("created_at", -1)
        .limit(20)
    )
    result = []
    for a in analyses:
        result.append({
            "analysis_id": str(a["_id"]),
            "resume_id": a.get("resume_id"),
            "overall_score": a["overall_score"],
            "created_at": a["created_at"].isoformat(),
        })
    return jsonify(result)
