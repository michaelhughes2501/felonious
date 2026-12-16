import os

from dotenv import load_dotenv
from flask import Flask, jsonify
from flask_cors import CORS

from debug_logging import debug_log

load_dotenv()

app = Flask(__name__)
CORS(app)

from routes import register_routes

register_routes(app)
debug_log(
    hypothesis_id="H_ROUTES",
    location="backend-flask/app.py:register_routes",
    message="Flask routes registered",
    data={},
    run_id="pre-fix",
)


@app.route("/api/health")
def health():
    return jsonify({"message": "Flask backend is running"})


if __name__ == "__main__":
    debug_log(
        hypothesis_id="H_STARTUP",
        location="backend-flask/app.py:__main__",
        message="Starting Flask server",
        data={},
        run_id="pre-fix",
    )
    # Debug mode exposes the Werkzeug debugger (remote code execution if reachable),
    # so it is opt-in: FLASK_DEBUG=1 for local development only.
    app.run(
        debug=os.getenv("FLASK_DEBUG", "0").lower() in ("1", "true"),
        host=os.getenv("HOST", "127.0.0.1"),
        port=int(os.getenv("PORT", "5000")),
    )
