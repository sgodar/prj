import React, { useCallback } from "react";
import { useDropzone } from "react-dropzone";
import { uploadResume } from "../api/resumeApi";
import { toast } from "react-toastify";

function ResumeUploader({ resumeText, setResumeText }) {
  const onDrop = useCallback(
    async (acceptedFiles) => {
      const file = acceptedFiles[0];
      if (!file) return;

      const allowed = ["application/pdf", "text/plain",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document"];
      if (!allowed.includes(file.type) && !file.name.match(/\.(pdf|docx|txt)$/i)) {
        toast.error("Please upload a PDF, DOCX, or TXT file.");
        return;
      }

      try {
        const data = await uploadResume(file);
        setResumeText(data.text_preview || "");
        toast.success(`Uploaded: ${file.name}`);
      } catch {
        toast.error("Upload failed. You can paste your resume text instead.");
      }
    },
    [setResumeText]
  );

  const { getRootProps, getInputProps, isDragActive } = useDropzone({
    onDrop,
    accept: {
      "application/pdf": [".pdf"],
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document": [".docx"],
      "text/plain": [".txt"],
    },
    maxFiles: 1,
  });

  return (
    <div className="panel resume-panel">
      <h2>Resume</h2>
      <div
        {...getRootProps()}
        className={`dropzone ${isDragActive ? "dropzone-active" : ""}`}
      >
        <input {...getInputProps()} />
        <div className="dropzone-content">
          <span className="upload-icon">⬆️</span>
          <p>
            {isDragActive
              ? "Drop your resume here..."
              : "Drag & drop your resume (PDF, DOCX, TXT)"}
          </p>
          <span className="dropzone-hint">or click to browse</span>
        </div>
      </div>
      <div className="divider">
        <span>OR paste your resume text</span>
      </div>
      <textarea
        className="text-input"
        value={resumeText}
        onChange={(e) => setResumeText(e.target.value)}
        placeholder="Paste your resume content here..."
        rows={12}
      />
    </div>
  );
}

export default ResumeUploader;
