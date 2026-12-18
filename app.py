from flask import Flask, render_template

app = Flask(__name__)


@app.get('/')
def register():
    return render_template('register.html')
