import re

from flask import Flask, render_template

app = Flask(__name__)


def valid_username(username):
    return re.fullmatch(r'[A-Za-z0-9]+', username) is not None


@app.get('/')
def register():
    return render_template('register.html')
