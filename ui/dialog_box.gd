class_name DialogBox
extends CanvasLayer

var label: Label

func _ready() -> void:
	label = get_node("NinePatchRect/HBoxContainer/MarginContainer/Label")

func set_text(text: String) -> void:
	label.text = text
