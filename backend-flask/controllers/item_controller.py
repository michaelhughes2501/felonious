from flask import jsonify, request

from debug_logging import debug_log
from models.item import ItemModel


def get_all_items():
    items = ItemModel.get_all()
    return jsonify(items), 200


def get_item(item_id):
    item = ItemModel.get_by_id(item_id)
    if not item:
        return jsonify({"error": "Item not found"}), 404
    return jsonify(item), 200


def create_item():
    data = request.get_json()
    debug_log(
        hypothesis_id="H_REQUEST_JSON",
        location="backend-flask/controllers/item_controller.py:create_item",
        message="create_item received JSON",
        data={
            "hasJson": bool(data),
            "hasName": bool(data and data.get("name")),
            "nameLength": len(data.get("name")) if data and data.get("name") else 0,
        },
        run_id="pre-fix",
    )
    if not data or not data.get("name"):
        return jsonify({"error": "name is required"}), 400
    item_id = ItemModel.create(data["name"], data.get("description", ""))
    return jsonify({"id": item_id, "name": data["name"], "description": data.get("description", "")}), 201


def update_item(item_id):
    data = request.get_json()
    debug_log(
        hypothesis_id="H_REQUEST_JSON",
        location="backend-flask/controllers/item_controller.py:update_item",
        message="update_item received JSON",
        data={
            "itemId": item_id,
            "hasJson": bool(data),
            "hasName": bool(data and data.get("name")),
            "nameLength": len(data.get("name")) if data and data.get("name") else 0,
        },
        run_id="pre-fix",
    )
    if not data or not data.get("name"):
        return jsonify({"error": "name is required"}), 400
    affected = ItemModel.update(item_id, data["name"], data.get("description", ""))
    if not affected:
        return jsonify({"error": "Item not found"}), 404
    return jsonify({"id": item_id, "name": data["name"], "description": data.get("description", "")}), 200


def delete_item(item_id):
    affected = ItemModel.delete(item_id)
    if not affected:
        return jsonify({"error": "Item not found"}), 404
    return jsonify({"message": "Item deleted"}), 200
