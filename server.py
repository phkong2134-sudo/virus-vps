from flask import Flask, render_template, request, jsonify
import json
import os
from datetime import datetime

app = Flask(__name__)

DATA_FILE = os.path.join(os.path.dirname(__file__), "reports.json")

def load_reports():
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE, "r") as f:
            return json.load(f)
    return []

def save_reports(reports):
    with open(DATA_FILE, "w") as f:
        json.dump(reports, f, indent=2)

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

@app.route("/clear", methods=["POST"])
def clear():
    save_reports([])
    return jsonify({"status": "cleared"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080, debug=True)