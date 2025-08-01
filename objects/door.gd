class_name Door
extends Node2D

signal on_door_opened

var interaction_bubble: Sprite2D
var interaction_receiver: InteractionReceiver

func _ready() -> void:
	interaction_bubble = get_node("InteractionBubble")
	interaction_receiver = get_node("Interaction Receiver")


func _process(delta: float) -> void:
	var level := get_tree().current_scene as Level
	if (level.key_count > 0):
		interaction_receiver.is_interactable = true
		

func _on_interaction_receiver_area_entered(area: Area2D) -> void:
	var player = area.get_parent() as Player
	if (player is Player):
		var level = player.get_parent() as Level
		if (level.key_count > 0):
			interaction_bubble.visible = true


func _on_interaction_receiver_area_exited(area: Area2D) -> void:
	var player = area.get_parent()
	if (player is Player):
		interaction_bubble.visible = false


func _on_interaction_receiver_interact() -> void:
	var level = get_tree().current_scene as Level
	if (level.key_count > 0):
		on_door_opened.emit()
