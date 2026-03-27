import React from "react";

function SkillMatch({ data }) {
  return (
    <div className="card skill-match-card">
      <h3>
        Skill Match
        <span className="card-score">{data.score}%</span>
      </h3>

      {data.matched.length > 0 && (
        <div className="skill-group">
          <h4 className="match-label matched">✅ Matched Skills</h4>
          <div className="tag-list">
            {data.matched.map((s) => (
              <span key={s} className="tag tag-green">{s}</span>
            ))}
          </div>
        </div>
      )}

      {data.missing.length > 0 && (
        <div className="skill-group">
          <h4 className="match-label missing">❌ Missing Skills</h4>
          <div className="tag-list">
            {data.missing.map((s) => (
              <span key={s} className="tag tag-red">{s}</span>
            ))}
          </div>
        </div>
      )}

      {data.extra.length > 0 && (
        <div className="skill-group">
          <h4 className="match-label extra">➕ Extra Skills</h4>
          <div className="tag-list">
            {data.extra.map((s) => (
              <span key={s} className="tag tag-blue">{s}</span>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}

export default SkillMatch;
