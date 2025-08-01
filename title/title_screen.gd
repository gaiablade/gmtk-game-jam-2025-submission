class_name TitleScreen
extends CanvasLayer

const level_1 = preload("res://levels/level1.tscn")

var color_rect: ColorRect

func _ready() -> void:
	color_rect = get_node("ColorRect")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("start_game"):
		await fade_out()
		get_tree().change_scene_to_packed(level_1)

func fade_out() -> void:
	var tween := get_tree().create_tween().tween_property(color_rect, "color", Color(0, 0, 0, 1), 1.0)
	await tween.finished
