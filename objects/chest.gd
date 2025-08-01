class_name Chest
extends Node2D

signal on_opened

var sprite: Sprite2D
var interaction_bubble: Sprite2D
var animation_player: AnimationPlayer
var interaction_receiver: InteractionReceiver

func _ready() -> void:
	sprite = get_node("Sprite2D")
	interaction_bubble = get_node("InteractionBubble")
	animation_player = get_node("AnimationPlayer")
	interaction_receiver = get_node("Interaction Receiver")
	
	(sprite.texture as AtlasTexture).region = Rect2(0, 0, 16, 16)
	interaction_receiver.is_interactable = true


func _on_interaction_receiver_area_entered(area: Area2D) -> void:
	if (interaction_receiver.is_interactable and area.get_parent() is Player):
		interaction_bubble.visible = true


func _on_interaction_receiver_area_exited(area: Area2D) -> void:
	if (area.get_parent() is Player):
		interaction_bubble.visible = false


func _on_interact() -> void:
	if (!interaction_receiver.is_interactable):
		return
		
	(sprite.texture as AtlasTexture).region = Rect2(16, 0, 16, 16)
	animation_player.play("key_get")
	
	interaction_receiver.is_interactable = false
	interaction_bubble.visible = false
	
	on_opened.emit()
