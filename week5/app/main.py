import os
import uuid

import pymysql
import requests
from flask import Blueprint, Flask, jsonify, render_template, request, session

bp = Blueprint("week5", __name__, url_prefix="/week5", static_folder="static")


def get_db_connection():
    return pymysql.connect(
        host=os.environ.get("DB_HOST", "127.0.0.1"),
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        database=os.environ["DB_NAME"],
        cursorclass=pymysql.cursors.DictCursor,
        autocommit=True,
    )


def get_or_create_session_id() -> str:
    if "week5_session_id" not in session:
        session["week5_session_id"] = str(uuid.uuid4())
    return session["week5_session_id"]


def fetch_history(session_id: str) -> list[dict]:
    conn = get_db_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "SELECT role, content FROM messages WHERE session_id = %s ORDER BY id ASC",
                (session_id,),
            )
            return list(cursor.fetchall())
    finally:
        conn.close()


def save_message(session_id: str, role: str, content: str) -> None:
    conn = get_db_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "INSERT INTO messages (session_id, role, content) VALUES (%s, %s, %s)",
                (session_id, role, content),
            )
    finally:
        conn.close()


def ask_ollama(history: list[dict]) -> str:
    ollama_url = os.environ.get("OLLAMA_URL", "http://127.0.0.1:11434").rstrip("/")
    model = os.environ.get("OLLAMA_MODEL", "qwen3.5:4b")
    response = requests.post(
        f"{ollama_url}/api/chat",
        json={"model": model, "messages": history, "stream": False},
        timeout=110,
    )
    response.raise_for_status()
    data = response.json()
    return data.get("message", {}).get("content", "")


@bp.get("/")
def index():
    sid = get_or_create_session_id()
    messages = fetch_history(sid)
    return render_template("index.html", messages=messages)


@bp.post("/api/chat")
def chat():
    payload = request.get_json(silent=True) or {}
    user_message = (payload.get("message") or "").strip()
    if not user_message:
        return jsonify({"error": "Message cannot be empty"}), 400

    sid = get_or_create_session_id()
    save_message(sid, "user", user_message)
    history = fetch_history(sid)
    reply = ask_ollama(history)
    save_message(sid, "assistant", reply)
    return jsonify({"reply": reply})


@bp.get("/health")
def health():
    return jsonify(
        {
            "status": "ok",
            "commit": os.environ.get("APP_COMMIT_SHA", "unknown"),
        }
    )


def create_app() -> Flask:
    app = Flask(__name__)
    app.secret_key = os.environ.get("SECRET_KEY", "dev-secret-key")
    app.register_blueprint(bp)
    return app


app = create_app()
