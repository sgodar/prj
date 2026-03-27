import axios from "axios";

const API_BASE = process.env.REACT_APP_API_URL || "http://localhost:5000/api";

const api = axios.create({
  baseURL: API_BASE,
  headers: { "Content-Type": "application/json" },
});

/**
 * Upload a resume file and get parsed text back.
 */
export async function uploadResume(file) {
  const formData = new FormData();
  formData.append("file", file);
  const response = await api.post("/resume/upload", formData, {
    headers: { "Content-Type": "multipart/form-data" },
  });
  return response.data;
}

/**
 * Analyze resume text against a job description.
 */
export async function analyzeResume(resumeText, jobDescription, resumeId = null) {
  const response = await api.post("/analysis/score", {
    resume_text: resumeText,
    job_description: jobDescription,
    resume_id: resumeId,
  });
  return response.data;
}
