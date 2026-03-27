import React from "react";

function KeywordMatch({ data }) {
  return (
    <div className="card keyword-match-card">
      <h3>
        Keyword Match
        <span className="card-score">{data.score}%</span>
      </h3>

      {data.matched.length > 0 && (
        <div className="skill-group">
          <h4 className="match-label matched">✅ Matched Keywords</h4>
          <div className="tag-list">
            {data.matched.slice(0, 20).map((k) => (
              <span key={k} className="tag tag-green">{k}</span>
            ))}
          </div>
        </div>
      )}

      {data.missing.length > 0 && (
        <div className="skill-group">
          <h4 className="match-label missing">❌ Missing Keywords</h4>
          <div className="tag-list">
            {data.missing.slice(0, 15).map((k) => (
              <span key={k} className="tag tag-red">{k}</span>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}

export default KeywordMatch;
