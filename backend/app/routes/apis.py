from app import app
from flask import Blueprint

apis_bp = Blueprint("apis", __name__)

@apis_bp.route("/add_item", methods=["POST"])
def add_item():
    data = request.get_json()
    return {"message": "Item received", "item": data}