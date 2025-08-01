class_name Skateboard
extends AnimatableBody2D

var turn_around_x := 51
var origin: Vector2

func _ready() -> void:
	origin = position
	movement()
	
	
func movement() -> void:
	var duration := 3.0;
	while true:
		var tween := get_tree().create_tween().tween_property(self, "position", Vector2(origin.x + turn_around_x, position.y), duration)
		await tween.finished
		tween = get_tree().create_tween().tween_property(self, "position", origin, duration)
		await tween.finished
		
func set_turn_around_x(x: float) -> void:
	turn_around_x = x
