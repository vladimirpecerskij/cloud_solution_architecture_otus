import os
import socket
from flask import Flask, jsonify, request

app = Flask(__name__)
VERSION = os.environ.get("APP_VERSION", "v2.0 (Updated)")
todos = ["Проверить сбой ВМ", "Проверить сбой приложения", "Проверить отключение зоны"]

@app.route("/")
def index():
    return jsonify({
        "app": "OTUS TodoList",
        "version": VERSION,
        "instance": socket.gethostname(),
        "tasks": todos
    })

@app.route("/health")
def health():
    return "OK", 200

@app.route("/crash")
def crash():
    os._exit(1)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
