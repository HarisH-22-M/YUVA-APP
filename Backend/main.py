from flask import Flask, request, jsonify
from flask import Response
from datetime import datetime
import sqlite3
import os
import json
import urllib.request
from urllib.error import HTTPError, URLError
from dotenv import load_dotenv
import requests
from bs4 import BeautifulSoup

DB_PATH = os.path.join(os.path.dirname(__file__), 'app.db')

load_dotenv(os.path.join(os.path.dirname(__file__), '.env'))

app = Flask(__name__)


def get_db_connection():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_db():
    conn = get_db_connection()
    cur = conn.cursor()
    # Users table (minimal for association; in real app, integrate with auth)
    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE,
            display_name TEXT
        )
        """
    )
    # Communities
    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS communities (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            description TEXT,
            created_at TEXT NOT NULL
        )
        """
    )
    # Memberships
    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS community_members (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            community_id INTEGER NOT NULL,
            user_id INTEGER NOT NULL,
            joined_at TEXT NOT NULL,
            UNIQUE(community_id, user_id),
            FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
        """
    )
    # Messages
    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS community_messages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            community_id INTEGER NOT NULL,
            user_id INTEGER NOT NULL,
            content TEXT NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
        """
    )
    conn.commit()
    conn.close()


@app.route('/health', methods=['GET'])
def health() -> Response:
    return jsonify({"status": "ok"})


@app.route('/communities', methods=['GET'])
def list_communities() -> Response:
    conn = get_db_connection()
    rows = conn.execute("SELECT id, name, description, created_at FROM communities ORDER BY created_at DESC").fetchall()
    conn.close()
    return jsonify([dict(r) for r in rows])


@app.route('/communities', methods=['POST'])
def create_community() -> Response:
    payload = request.get_json(silent=True) or {}
    name = (payload.get('name') or '').strip()
    description = (payload.get('description') or '').strip()
    if not name:
        return jsonify({"error": "name is required"}), 400
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO communities (name, description, created_at) VALUES (?, ?, ?)",
            (name, description, datetime.utcnow().isoformat()),
        )
        community_id = cur.lastrowid
        conn.commit()
        conn.close()
        return jsonify({"id": community_id, "name": name, "description": description}), 201
    except sqlite3.IntegrityError:
        return jsonify({"error": "community name already exists"}), 409


@app.route('/communities/<int:community_id>', methods=['GET'])
def get_community(community_id: int) -> Response:
    conn = get_db_connection()
    row = conn.execute(
        "SELECT id, name, description, created_at FROM communities WHERE id = ?",
        (community_id,),
    ).fetchone()
    conn.close()
    if not row:
        return jsonify({"error": "not found"}), 404
    return jsonify(dict(row))


@app.route('/communities/<int:community_id>', methods=['PUT'])
def update_community(community_id: int) -> Response:
    payload = request.get_json(silent=True) or {}
    name = payload.get('name')
    description = payload.get('description')
    if name is None and description is None:
        return jsonify({"error": "nothing to update"}), 400
    conn = get_db_connection()
    cur = conn.cursor()
    row = conn.execute("SELECT id FROM communities WHERE id = ?", (community_id,)).fetchone()
    if not row:
        conn.close()
        return jsonify({"error": "not found"}), 404
    try:
        if name is not None:
            cur.execute("UPDATE communities SET name = ? WHERE id = ?", (name, community_id))
        if description is not None:
            cur.execute("UPDATE communities SET description = ? WHERE id = ?", (description, community_id))
        conn.commit()
        conn.close()
        return jsonify({"success": True})
    except sqlite3.IntegrityError:
        conn.close()
        return jsonify({"error": "community name already exists"}), 409


@app.route('/communities/<int:community_id>', methods=['DELETE'])
def delete_community(community_id: int) -> Response:
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("DELETE FROM communities WHERE id = ?", (community_id,))
    conn.commit()
    conn.close()
    return jsonify({"success": True})


# Membership endpoints (basic: create user if not exists by email)
def get_or_create_user(email: str, display_name: str | None) -> int:
    conn = get_db_connection()
    cur = conn.cursor()
    user = cur.execute("SELECT id FROM users WHERE email = ?", (email,)).fetchone()
    if user:
        uid = user[0]
    else:
        cur.execute(
            "INSERT INTO users (email, display_name) VALUES (?, ?)",
            (email, display_name or None),
        )
        uid = cur.lastrowid
        conn.commit()
    conn.close()
    return uid


@app.route('/communities/<int:community_id>/members', methods=['POST'])
def join_community(community_id: int) -> Response:
    payload = request.get_json(silent=True) or {}
    email = (payload.get('email') or '').strip()
    display_name = (payload.get('displayName') or '').strip() or None
    if not email:
        return jsonify({"error": "email is required"}), 400
    user_id = get_or_create_user(email, display_name)
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute(
            "INSERT OR IGNORE INTO community_members (community_id, user_id, joined_at) VALUES (?, ?, ?)",
            (community_id, user_id, datetime.utcnow().isoformat()),
        )
        conn.commit()
        conn.close()
        return jsonify({"success": True})
    except sqlite3.IntegrityError:
        return jsonify({"error": "invalid community or user"}), 400


@app.route('/communities/<int:community_id>/members', methods=['GET'])
def list_members(community_id: int) -> Response:
    conn = get_db_connection()
    rows = conn.execute(
        """
        SELECT u.id, u.email, u.display_name, m.joined_at
        FROM community_members m
        JOIN users u ON u.id = m.user_id
        WHERE m.community_id = ?
        ORDER BY m.joined_at ASC
        """,
        (community_id,),
    ).fetchall()
    conn.close()
    return jsonify([dict(r) for r in rows])


@app.route('/communities/<int:community_id>/messages', methods=['GET'])
def list_messages(community_id: int) -> Response:
    conn = get_db_connection()
    rows = conn.execute(
        """
        SELECT m.id, m.content, m.created_at, u.email AS user_email, u.display_name AS user_display_name
        FROM community_messages m
        JOIN users u ON u.id = m.user_id
        WHERE m.community_id = ?
        ORDER BY m.created_at ASC
        """,
        (community_id,),
    ).fetchall()
    conn.close()
    return jsonify([dict(r) for r in rows])


@app.route('/communities/<int:community_id>/messages', methods=['POST'])
def post_message(community_id: int) -> Response:
    payload = request.get_json(silent=True) or {}
    email = (payload.get('email') or '').strip()
    display_name = (payload.get('displayName') or '').strip() or None
    content = (payload.get('content') or '').strip()
    if not email or not content:
        return jsonify({"error": "email and content are required"}), 400
    user_id = get_or_create_user(email, display_name)
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute(
        "INSERT INTO community_messages (community_id, user_id, content, created_at) VALUES (?, ?, ?, ?)",
        (community_id, user_id, content, datetime.utcnow().isoformat()),
    )
    conn.commit()
    conn.close()
    return jsonify({"success": True})


# ------------------------ Chatbot (Hugging Face) -------------------------
HF_API_TOKEN = os.getenv('huggingfacehub_api_token') or os.getenv('HUGGINGFACEHUB_API_TOKEN')
HF_MODEL = os.getenv('huggingface_model') or 'mistralai/Mistral-7B-Instruct-v0.2'


def hf_inference(prompt: str) -> str:
    if not HF_API_TOKEN:
        return 'HuggingFace API token not configured on server.'
    url = f'https://api-inference.huggingface.co/models/{HF_MODEL}'
    data = json.dumps({
        "inputs": prompt,
        "parameters": {"max_new_tokens": 256, "temperature": 0.3}
    }).encode('utf-8')
    req = urllib.request.Request(url, data=data, method='POST')
    req.add_header('Authorization', f'Bearer {HF_API_TOKEN}')
    req.add_header('Content-Type', 'application/json')
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            body = resp.read().decode('utf-8')
            try:
                parsed = json.loads(body)
                # Text generation returns a list with {'generated_text': '...'}
                if isinstance(parsed, list) and parsed and isinstance(parsed[0], dict):
                    gen = parsed[0].get('generated_text')
                    if isinstance(gen, str):
                        return gen
                # Some models return {'generated_text': '...'} directly
                if isinstance(parsed, dict) and 'generated_text' in parsed:
                    return str(parsed['generated_text'])
                # Fallback raw
                return body[:2000]
            except json.JSONDecodeError:
                return body[:2000]
    except (HTTPError, URLError) as e:
        return f'Chat service error: {e}'


@app.route('/chat', methods=['POST'])
def chat() -> Response:
    payload = request.get_json(silent=True) or {}
    prompt = (payload.get('prompt') or '').strip()
    user_email = (payload.get('userEmail') or '').strip()
    user_name = (payload.get('userName') or '').strip()
    if not prompt:
        return jsonify({"error": "prompt is required"}), 400

    persona = (
        "You are a helpful, concise personal assistant for the app. "
        "Personalize responses for the user when details are provided. "
        f"User email: {user_email or 'unknown'}. User name: {user_name or 'friend'}.\n\n"
        "Answer clearly in under 180 words.\n\n"
        f"User: {prompt}\nAssistant:"
    )
    reply = hf_inference(persona)
    return jsonify({"reply": reply})


# ---------------------- TN Startup Funds Scraper ------------------------
def _parse_dates(text: str) -> dict:
    text_lower = (text or '').lower()
    start_date = None
    end_date = None
    # Very light heuristic parsing; real sites differ widely
    # You can enhance this with regex for dd-mm-yyyy etc.
    return {"start_date": start_date, "end_date": end_date}


def _clean(s: str | None) -> str:
    return ' '.join((s or '').split())


def scrape_tn_startup_funds() -> list[dict]:
    candidates = [
        # Official StartupTN and Tamil Nadu government pages (examples)
        'https://startuptn.in/schemes',
        'https://www.startuptn.in/schemes',
        'https://www.startuptn.in/',
        'https://msme.tn.gov.in/en/schemes',
    ]
    headers = {
        'User-Agent': 'Mozilla/5.0 (compatible; HackathonBot/1.0)'
    }
    results: list[dict] = []
    for url in candidates:
        try:
            r = requests.get(url, headers=headers, timeout=15)
            if r.status_code != 200 or not r.text:
                continue
            soup = BeautifulSoup(r.text, 'html.parser')
            # Heuristics: look for scheme cards/sections
            sections = soup.select('section, div.card, div.scheme, div.views-row, li, article')
            seen = set()
            for sec in sections:
                title_el = sec.find(['h1', 'h2', 'h3', 'h4'])
                if not title_el:
                    continue
                title = _clean(title_el.get_text(' ', strip=True))
                if not title or title in seen:
                    continue
                body_text = _clean(sec.get_text(' ', strip=True))
                if len(body_text) < 60:
                    continue
                # Filter out obviously irrelevant sections
                if not any(k in body_text.lower() for k in ['scheme', 'fund', 'startup', 'grant', 'seed']):
                    continue
                seen.add(title)

                # Documents list heuristics
                docs = []
                for ul in sec.find_all('ul'):
                    items = [_clean(li.get_text(' ', strip=True)) for li in ul.find_all('li')]
                    items = [i for i in items if i]
                    # Consider likely document lists if they contain words like proof, certificate, document
                    if any(w in ' '.join(items).lower() for w in ['document', 'certificate', 'proof', 'id', 'registration']):
                        docs.extend(items)

                # How to apply heuristics
                how_to_apply = None
                for a in sec.find_all('a', href=True):
                    txt = _clean(a.get_text(' ', strip=True)).lower()
                    if any(w in txt for w in ['apply', 'application', 'portal']):
                        how_to_apply = a['href']
                        break

                dates = _parse_dates(body_text)
                results.append({
                    'title': title,
                    'description': body_text[:1200],
                    'documents_needed': docs[:20],
                    'how_to_apply': how_to_apply,
                    'start_date': dates['start_date'],
                    'end_date': dates['end_date'],
                    'source_url': url,
                })
            if results:
                break
        except Exception:
            continue
    return results


@app.route('/funds/tn-startup', methods=['GET'])
def tn_startup_funds() -> Response:
    data = scrape_tn_startup_funds()
    if not data:
        return jsonify({"message": "No data found at this time."}), 200
    return jsonify(data)

if __name__ == '__main__':
    init_db()
    app.run(debug=True,host='0.0.0.0',port=5000)