import React from "react";

function JobDescriptionInput({ jobDescription, setJobDescription }) {
  return (
    <div className="panel jd-panel">
      <h2>Job Description</h2>
      <p className="panel-hint">
        Paste the full job description you want to match against
      </p>
      <textarea
        className="text-input"
        value={jobDescription}
        onChange={(e) => setJobDescription(e.target.value)}
        placeholder="Paste the job description here..."
        rows={18}
      />
    </div>
  );
}

export default JobDescriptionInput;
