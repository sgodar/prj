import React from "react";
import { CircularProgressbar, buildStyles } from "react-circular-progressbar";
import "react-circular-progressbar/dist/styles.css";

function getScoreColor(score) {
  if (score >= 75) return "#22c55e";
  if (score >= 50) return "#f59e0b";
  return "#ef4444";
}

function getScoreLabel(score) {
  if (score >= 80) return "Excellent Match";
  if (score >= 65) return "Good Match";
  if (score >= 45) return "Moderate Match";
  return "Needs Improvement";
}

function ScoreDisplay({ score }) {
  const color = getScoreColor(score);
  return (
    <div className="score-display">
      <div className="score-circle">
        <CircularProgressbar
          value={score}
          text={`${score}%`}
          styles={buildStyles({
            textSize: "20px",
            textColor: color,
            pathColor: color,
            trailColor: "#e5e7eb",
            pathTransitionDuration: 1.5,
          })}
        />
      </div>
      <div className="score-info">
        <h2>Overall Score</h2>
        <span className="score-label" style={{ color }}>
          {getScoreLabel(score)}
        </span>
        <p className="score-desc">
          Based on skill matching, keyword overlap, semantic similarity,
          and resume quality analysis.
        </p>
      </div>
    </div>
  );
}

export default ScoreDisplay;
