import React from "react";

const priorityColors = {
  high: "#ef4444",
  medium: "#f59e0b",
  low: "#3b82f6",
};

function Suggestions({ suggestions }) {
  if (!suggestions || suggestions.length === 0) return null;

  return (
    <div className="suggestions-section">
      <h3>💡 Improvement Suggestions</h3>
      <div className="suggestions-list">
        {suggestions.map((s, i) => (
          <div key={i} className="suggestion-card">
            <div className="suggestion-header">
              <span
                className="priority-badge"
                style={{ backgroundColor: priorityColors[s.priority] }}
              >
                {s.priority}
              </span>
              <strong>{s.category}</strong>
            </div>
            <p>{s.message}</p>
          </div>
        ))}
      </div>
    </div>
  );
}

export default Suggestions;
