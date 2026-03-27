import React from "react";

function QualityAssessment({ data }) {
  const { checks, score } = data;
  return (
    <div className="card quality-card">
      <h3>
        Resume Quality
        <span className="card-score">{score}%</span>
      </h3>
      <ul className="quality-list">
        {Object.entries(checks).map(([key, check]) => (
          <li key={key} className={`quality-item ${check.pass ? "pass" : "fail"}`}>
            <span className="quality-icon">{check.pass ? "✅" : "⚠️"}</span>
            <div>
              <strong>{key.replace(/_/g, " ").replace(/\b\w/g, (c) => c.toUpperCase())}</strong>
              <p>{check.detail}</p>
            </div>
          </li>
        ))}
      </ul>
    </div>
  );
}

export default QualityAssessment;
