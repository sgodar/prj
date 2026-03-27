"""Resume upload and management routes."""

import os
import uuid
from datetime import datetime, timezone
from flask import Blueprint, request, jsonify, current_app
from werkzeug.utils import secure_filename
from app import mongo
from services.parser import parse_resume

resume_bp = Blueprint("resume", __name__)


def allowed_file(filename):
    """Check if file extension is allowed."""
    return (
        "." in filename
        and filename.rsplit(".", 1)[1].lower()
        in current_app.config["ALLOWED_EXTENSIONS"]
    )


@resume_bp.route("/upload", methods=["POST"])
def upload_resume():
    """Upload and parse a resume file."""
    if "file" not in request.files:
        return jsonify({"error": "No file provided"}), 400

    file = request.files["file"]
    if file.filename == "":
        return jsonify({"error": "No file selected"}), 400

    if not allowed_file(file.filename):
        return jsonify({"error": "File type not allowed. Use PDF, DOCX, or TXT."}), 400

    filename = secure_filename(file.filename)
    unique_name = f"{uuid.uuid4().hex}_{filename}"
    filepath = os.path.join(current_app.config["UPLOAD_FOLDER"], unique_name)
    file.save(filepath)

    try:
        parsed_text = parse_resume(filepath)
    except Exception as e:
        os.remove(filepath)
        return jsonify({"error": f"Failed to parse resume: {str(e)}"}), 500

    resume_doc = {
        "filename": filename,
        "stored_name": unique_name,
        "text": parsed_text,
        "uploaded_at": datetime.now(timezone.utc),
    }
    result = mongo.db.resumes.insert_one(resume_doc)

    return jsonify({
        "message": "Resume uploaded successfully",
        "resume_id": str(result.inserted_id),
        "text_preview": parsed_text[:500],
    }), 201


@resume_bp.route("/<resume_id>", methods=["GET"])
def get_resume(resume_id):
    """Get a stored resume by ID."""
    from bson.objectid import ObjectId

    try:
        resume = mongo.db.resumes.find_one({"_id": ObjectId(resume_id)})
    except Exception:
        return jsonify({"error": "Invalid resume ID"}), 400

    if not resume:
        return jsonify({"error": "Resume not found"}), 404

    return jsonify({
        "resume_id": str(resume["_id"]),
        "filename": resume["filename"],
        "text": resume["text"],
        "uploaded_at": resume["uploaded_at"].isoformat(),
    })


@resume_bp.route("/list", methods=["GET"])
def list_resumes():
    """List all uploaded resumes."""
    resumes = mongo.db.resumes.find({}, {"text": 0}).sort("uploaded_at", -1).limit(50)
    result = []
    for r in resumes:
        result.append({
            "resume_id": str(r["_id"]),
            "filename": r["filename"],
            "uploaded_at": r["uploaded_at"].isoformat(),
        })
    return jsonify(result)


@resume_bp.route("/<resume_id>", methods=["DELETE"])
def delete_resume(resume_id):
    """Delete a resume."""
    from bson.objectid import ObjectId

    try:
        resume = mongo.db.resumes.find_one({"_id": ObjectId(resume_id)})
    except Exception:
        return jsonify({"error": "Invalid resume ID"}), 400

    if not resume:
        return jsonify({"error": "Resume not found"}), 404

    filepath = os.path.join(current_app.config["UPLOAD_FOLDER"], resume["stored_name"])
    if os.path.exists(filepath):
        os.remove(filepath)

    mongo.db.resumes.delete_one({"_id": ObjectId(resume_id)})
    mongo.db.analyses.delete_many({"resume_id": resume_id})

    return jsonify({"message": "Resume deleted"})
