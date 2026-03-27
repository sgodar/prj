"""Flask application factory and entry point."""

import os
from flask import Flask
from flask_cors import CORS
from flask_pymongo import PyMongo
from config import config_map

mongo = PyMongo()


def create_app(config_name=None):
    """Create and configure the Flask application."""
    if config_name is None:
        config_name = os.getenv("FLASK_ENV", "development")

    app = Flask(__name__)
    app.config.from_object(config_map[config_name])

    # Ensure upload folder exists
    os.makedirs(app.config["UPLOAD_FOLDER"], exist_ok=True)

    # Initialize extensions
    CORS(app, resources={r"/api/*": {"origins": "http://localhost:3000"}})
    mongo.init_app(app)

    # Register blueprints
    from routes.resume_routes import resume_bp
    from routes.analysis_routes import analysis_bp

    app.register_blueprint(resume_bp, url_prefix="/api/resume")
    app.register_blueprint(analysis_bp, url_prefix="/api/analysis")

    @app.route("/api/health")
    def health_check():
        return {"status": "ok"}

    return app


if __name__ == "__main__":
    application = create_app()
    application.run(host="0.0.0.0", port=5000, debug=True)
