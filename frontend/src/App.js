import React, { useState } from "react";
import { ToastContainer, toast } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import Header from "./components/Header";
import ResumeUploader from "./components/ResumeUploader";
import JobDescriptionInput from "./components/JobDescriptionInput";
import ScoreDisplay from "./components/ScoreDisplay";
import SkillMatch from "./components/SkillMatch";
import KeywordMatch from "./components/KeywordMatch";
import Suggestions from "./components/Suggestions";
import QualityAssessment from "./components/QualityAssessment";
import { analyzeResume } from "./api/resumeApi";
import "./styles/App.css";

function App() {
  const [resumeText, setResumeText] = useState("");
  const [jobDescription, setJobDescription] = useState("");
  const [analysisResult, setAnalysisResult] = useState(null);
  const [loading, setLoading] = useState(false);

  const handleAnalyze = async () => {
    if (!resumeText.trim()) {
      toast.error("Please upload a resume or paste resume text.");
      return;
    }
    if (!jobDescription.trim()) {
      toast.error("Please enter a job description.");
      return;
    }

    setLoading(true);
    try {
      const result = await analyzeResume(resumeText, jobDescription);
      setAnalysisResult(result);
      toast.success("Analysis complete!");
    } catch (err) {
      toast.error(err.response?.data?.error || "Analysis failed. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  const handleReset = () => {
    setResumeText("");
    setJobDescription("");
    setAnalysisResult(null);
  };

  return (
    <div className="app">
      <Header />
      <main className="main-content">
        {!analysisResult ? (
          <div className="input-section">
            <div className="input-panels">
              <ResumeUploader
                resumeText={resumeText}
                setResumeText={setResumeText}
              />
              <JobDescriptionInput
                jobDescription={jobDescription}
                setJobDescription={setJobDescription}
              />
            </div>
            <button
              className="analyze-btn"
              onClick={handleAnalyze}
              disabled={loading}
            >
              {loading ? (
                <span className="spinner" />
              ) : (
                "Analyze Resume"
              )}
            </button>
          </div>
        ) : (
          <div className="results-section">
            <ScoreDisplay score={analysisResult.overall_score} />
            <div className="results-grid">
              <SkillMatch data={analysisResult.skill_match} />
              <KeywordMatch data={analysisResult.keyword_match} />
              <QualityAssessment data={analysisResult.quality_assessment} />
            </div>
            <Suggestions suggestions={analysisResult.suggestions} />
            <button className="reset-btn" onClick={handleReset}>
              Analyze Another Resume
            </button>
          </div>
        )}
      </main>
      <ToastContainer position="bottom-right" autoClose={3000} />
    </div>
  );
}

export default App;
