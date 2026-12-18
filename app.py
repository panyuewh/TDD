import re
import string

from flask import Flask, render_template

app = Flask(__name__)


def valid_username(username):
    return re.fullmatch(r'[A-Za-z0-9]+', username) is not None


def valid_password(password):
    return (
        len(password) >= 6
        and re.search(r'[A-Z]', password) is not None
        and re.search(r'[a-z]', password) is not None
        and re.search(r'[0-9]', password) is not None
        and any(character in string.punctuation for character in password)
    )


@app.get('/')
def register():
    return render_template('register.html')
