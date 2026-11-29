import os
import json
import uuid
import urllib.request
import urllib.error

import pymysql
from flask import Flask, render_template, request, jsonify
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__, static_url_path="/viikko5/static")


def get_db_connection():
    return pymysql.connect(
        host=os.getenv("DB_HOST", "localhost"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        database=os.getenv("DB_NAME", "viikko5"),
        charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor
    )


@app.route("/viikko5/")
def index():
    return render_template("index.html")


@app.route("/viikko5/health")
def health():
    return {"status": "ok"}


@app.route("/viikko5/history", methods=["GET"])
def history():
    conversation_id = request.args.get("conversation_id", "")

    if not conversation_id:
        return jsonify({"messages": []})

    try:
        connection = get_db_connection()

        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT role, content, created_at
                FROM messages
                WHERE conversation_id = %s
                ORDER BY id ASC
                """,
                (conversation_id,)
            )
            messages = cursor.fetchall()

        connection.close()

        for message in messages:
            message["created_at"] = message["created_at"].isoformat()

        return jsonify({"messages": messages})

    except Exception:
        app.logger.exception("History loading failed")
        return jsonify({"error": "Keskusteluhistorian lataaminen epäonnistui"}), 500


@app.route("/viikko5/chat", methods=["POST"])
def chat():
    data = request.get_json(silent=True) or {}
    message = data.get("message", "").strip()
    conversation_id = data.get("conversation_id") or str(uuid.uuid4())

    if not message:
        return jsonify({"error": "Viesti puuttuu"}), 400

    try:
        connection = get_db_connection()

        with connection.cursor() as cursor:
            cursor.execute(
                "INSERT IGNORE INTO conversations (id) VALUES (%s)",
                (conversation_id,)
            )

            cursor.execute(
                """
                SELECT role, content
                FROM messages
                WHERE conversation_id = %s
                ORDER BY id ASC
                """,
                (conversation_id,)
            )
            previous_messages = cursor.fetchall()

            cursor.execute(
                """
                INSERT INTO messages (conversation_id, role, content)
                VALUES (%s, 'user', %s)
                """,
                (conversation_id, message)
            )

        connection.commit()

        ollama_messages = [
            {
                "role": "system",
                "content": "Vastaa aina suomeksi selkeällä ja luonnollisella suomen kielellä."
            }
        ]

        ollama_messages.extend(previous_messages)
        ollama_messages.append({"role": "user", "content": message})

        payload = {
            "model": "gemma3:1b",
            "messages": ollama_messages,
            "stream": False
        }

        req = urllib.request.Request(
            "http://127.0.0.1:11434/api/chat",
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json"}
        )

        with urllib.request.urlopen(req, timeout=120) as response:
            result = json.loads(response.read().decode("utf-8"))

        reply = result["message"]["content"]

        with connection.cursor() as cursor:
            cursor.execute(
                """
                INSERT INTO messages (conversation_id, role, content)
                VALUES (%s, 'assistant', %s)
                """,
                (conversation_id, reply)
            )

        connection.commit()
        connection.close()

        return jsonify({
            "reply": reply,
            "conversation_id": conversation_id
        })

    except Exception:
        app.logger.exception("Chat request failed")

        try:
            connection.close()
        except Exception:
            pass

        return jsonify({"error": "Viestin käsittely epäonnistui"}), 500


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5001)
