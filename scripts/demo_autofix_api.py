"""Exemple volontairement vulnérable pour la démo CodeQL + Copilot Autofix. Ne pas utiliser en production."""
import os
import sqlite3

from flask import Flask, request

app = Flask(__name__)


@app.route("/clients")
def clients():
    nom = request.args.get("nom", "")
    conn = sqlite3.connect("clients.db")
    return str(conn.execute("SELECT * FROM clients WHERE nom = '%s'" % nom).fetchall())


@app.route("/ping")
def ping():
    hote = request.args.get("hote", "localhost")
    return str(os.system("ping -c 1 " + hote))
