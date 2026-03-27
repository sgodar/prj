import React from "react";

function Header() {
  return (
    <header className="header">
      <div className="header-inner">
        <h1>
          <span className="logo-icon">📄</span> AI Resume Checker
        </h1>
        <p className="tagline">
          Score your resume against any job description with AI-powered analysis
        </p>
      </div>
    </header>
  );
}

export default Header;
