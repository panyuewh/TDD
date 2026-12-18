import re
import string

from flask import Flask, render_template, request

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


@app.route('/', methods=['GET', 'POST'])
def register():
    username = ''
    errors = {}
    success = False
    if request.method == 'POST':
        username = request.form.get('username', '')
        password = request.form.get('password', '')
        if not valid_username(username):
            errors['username'] = 'Use only ASCII letters and numbers.'
        if not valid_password(password):
            errors['password'] = 'Password must meet all five requirements.'
        success = not errors
    return render_template(
        'register.html', username=username, errors=errors, success=success
    ), 400 if errors else 200
