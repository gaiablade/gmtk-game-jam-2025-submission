class_name IntroCutscene
extends Node

enum IntroSceneState {
	PLAYER_WALKING,
	PLAYER_WAVING, 
	PLAYER_DIALOG_1, 
	PLAYER_THINKING, 
	PLAYER_DIALOG_2,
	PLAYER_SHOWING_ARTIFACT,
	PLAYER_DIALOG_3,
	DONE
}

const thought_bubble_scene := preload("res://objects/thought_bubble.tscn")
const dialog_box_scene := preload("res://ui/dialog_box.tscn")
const dialog1: Array[String] = [
	"Finally! I've reached the entrance to the labyrinth.",
	"I'm sure the treasure must be around here somewhere...",
	"Oh look! A treasure chest!",
	"But how do I get to it..."
]
const dialog2: Array[String] = [
	"Oh! I nearly forgot!"
]
const dialog3: Array[String] = [
	"The note on this strange artifact...",
	"\"Press [Q] to shift into alternate versions of a room...\"",
	"I'm not sure what that means, but I guess I'll try..."
]

var state := IntroSceneState.PLAYER_WALKING
var level: Level
var player: Player
var dialog_box: DialogBox
var dialog_idx = 0
var thought_bubble: AnimatedSprite2D
var world_1_spawn: Marker2D

func _ready() -> void:
	level = get_tree().current_scene as Level
	await level.ready
	
	world_1_spawn = level.get_node("World Spawn Points/World 1 Spawn")
	dialog_box = dialog_box_scene.instantiate()
	dialog_box.visible = false
	level.add_child(dialog_box)
	
	player = level.player
	player.input_enabled = false
	player.position = level.get_node("Entrance").position + Vector2(8, 0)
	
	
func _process(delta: float) -> void:
	match state:
		IntroSceneState.PLAYER_WALKING:
			if player.position.x < world_1_spawn.position.x:
				player.velocity.x = 10
				player.xd = 1
				player.check_for_animation_change()
				player.move_and_slide()
			else:
				player.velocity.x = 0
				player.xd = 0
				player.check_for_animation_change()
				change_state(IntroSceneState.PLAYER_WAVING)
		IntroSceneState.PLAYER_WAVING:
			pass
		IntroSceneState.PLAYER_DIALOG_1:
			if Input.is_action_just_pressed("proceed_dialog"):
				proceed_dialog(dialog1)
		IntroSceneState.PLAYER_DIALOG_2:
			if Input.is_action_just_pressed("proceed_dialog"):
				proceed_dialog(dialog2)
		IntroSceneState.PLAYER_DIALOG_3:
			if Input.is_action_just_pressed("proceed_dialog"):
				proceed_dialog(dialog3)


func change_state(new_state: IntroSceneState) -> void:
	match new_state:
		IntroSceneState.PLAYER_WAVING:
			player.sprite.animation = "wave"
			player.sprite.play()
			player.sprite.animation_finished.connect(func(): change_state(IntroSceneState.PLAYER_DIALOG_1))
		IntroSceneState.PLAYER_DIALOG_1:
			display_dialog_box(dialog1)
		IntroSceneState.PLAYER_THINKING:
			dialog_box.visible = false
			display_thought_bubble()
		IntroSceneState.PLAYER_DIALOG_2:
			dialog_idx = 0
			thought_bubble.queue_free()
			display_dialog_box(dialog2)
		IntroSceneState.PLAYER_SHOWING_ARTIFACT:
			dialog_box.visible = false
			player.sprite.animation = "show_artifact"
			player.sprite.play()
			player.sprite.animation_finished.disconnect(player.sprite.animation_finished.get_connections()[0]["callable"])
			player.sprite.animation_finished.connect(func (): change_state(state + 1))
		IntroSceneState.PLAYER_DIALOG_3:
			dialog_idx = 0
			display_dialog_box(dialog3)
		IntroSceneState.DONE:
			remove_self()
	state = new_state


func display_dialog_box(dialog: Array[String]) -> void:
	dialog_box.set_text(dialog[dialog_idx])
	dialog_box.visible = true
	
	
func display_thought_bubble() -> void:
	thought_bubble = thought_bubble_scene.instantiate()
	thought_bubble.position = player.position - Vector2(0, 16)
	level.add_child(thought_bubble)
	thought_bubble.animation_finished.connect(func (): change_state(IntroSceneState.PLAYER_DIALOG_2))
	
	
func proceed_dialog(dialog: Array[String]) -> void:
	dialog_idx += 1
	if dialog_idx >= len(dialog):
		change_state(state + 1)
	else:
		dialog_box.set_text(dialog[dialog_idx])


func remove_self() -> void:
	player.input_enabled = true
	dialog_box.queue_free()
	self.queue_free()
