from flask import Flask, render_template, request, jsonify
import json
import os
from datetime import datetime

app = Flask(__name__)

DATA_FILE = os.path.join(os.path.dirname(__file__), "reports.json")
COMMAND_FILE = os.path.join(os.path.dirname(__file__), "pending_command.json")

def load_reports():
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE, "r") as f:
            return json.load(f)
    return []

def save_reports(reports):
    with open(DATA_FILE, "w") as f:
        json.dump(reports, f, indent=2)

def load_command():
    if os.path.exists(COMMAND_FILE):
        with open(COMMAND_FILE, "r") as f:
            return json.load(f)
    return None

def save_command(cmd):
    with open(COMMAND_FILE, "w") as f:
        json.dump(cmd, f, indent=2)

@app.route("/")
def dashboard():
    reports = load_reports()
    return render_template("index.html", reports=reports)

@app.route("/report", methods=["POST"])
def report():
    data = request.get_data().decode()
    report = {
        "timestamp": datetime.now().isoformat(),
        "data": data
    }
    reports = load_reports()
    reports.append(report)
    save_reports(reports)
    return jsonify({"status": "received"}), 200

@app.route("/command", methods=["POST"])
def send_command():
    cmd = request.json.get("command", "")
    save_command({"command": cmd, "timestamp": datetime.now().isoformat()})
    return jsonify({"status": "command_sent"}), 200

@app.route("/get_command", methods=["GET"])
def get_command():
    cmd = load_command()
    if cmd:
        os.remove(COMMAND_FILE)
        return jsonify({"command": cmd["command"]})
    return jsonify({"command": None})

@app.route("/clear", methods=["POST"])
def clear():
    save_reports([])
    return jsonify({"status": "cleared"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080, debug=True)