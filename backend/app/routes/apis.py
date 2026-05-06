from app import app
from flask import Blueprint

apis_bp = Blueprint("apis", __name__)

@app.route("/")
def hello():
    return "Hello, Flask"
