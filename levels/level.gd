class_name Level
extends Node2D

@export var level_number := 1

const level_complete_scene = preload("res://ui/level_complete_indicator.tscn")
const blip_scene = preload("res://vfx/blip.tscn")
const reverse_blip_scene = preload("res://vfx/reverse_blip.tscn")
const skateboard_scene = preload("res://objects/skateboard.tscn")
const warp_sfx = preload("res://sfx/movement/67_ATB_3.wav")

var player: Player
var camera: Camera2D
var level_gui: LevelGui
var sfx_player: AudioStreamPlayer

var player_spawners: Array[PlayerSpawner] = []
var camera_markers: Array[Marker2D] = []
var current_spawner_idx: int = 0
var selected_item_idx: int = 0
var key_count := 0
var skateboard: Skateboard

func _ready() -> void:
	player = get_node("Player")
	camera = get_node("Camera2D")
	level_gui = get_node("Level GUI")
	sfx_player = get_node("Sfx Player")
	var spawners_container := get_node("World Spawn Points")
	var camera_marker_container := get_node("Camera Targets")
	
	for child in spawners_container.get_children():
		player_spawners.append(child as PlayerSpawner)
	for child in camera_marker_container.get_children():
		camera_markers.append(child as Marker2D)
		
	level_gui.set_selected_item(selected_item_idx)
	
	player.position = player_spawners[current_spawner_idx].position
	player.on_death.connect(on_death)
	player.on_spawn_item.connect(on_spawn_item)
	
func _process(delta: float) -> void:
	if (Input.is_action_just_pressed("world_shift")):
		sfx_player.stream = warp_sfx
		sfx_player.play()
		player.visible = false
		player.process_mode = Node.PROCESS_MODE_DISABLED
		var blip := blip_scene.instantiate()
		blip.position = player.position
		add_child(blip)
		await blip.animation_finished
		blip.queue_free()
	
		current_spawner_idx = (current_spawner_idx + 1) % len(player_spawners)
		player.position = player_spawners[current_spawner_idx].position
		camera.position = camera_markers[current_spawner_idx].position
		
		var reverse_blip := reverse_blip_scene.instantiate()
		reverse_blip.position = player.position
		add_child(reverse_blip)
		await reverse_blip.animation_finished
		reverse_blip.queue_free()
		
		player.visible = true
		player.process_mode = Node.PROCESS_MODE_INHERIT

func on_death() -> void:
	var spawner_position := player_spawners[current_spawner_idx].position
	var blip := reverse_blip_scene.instantiate()
	blip.position = spawner_position
	add_child(blip)
	await blip.animation_finished
	blip.queue_free()
	player.respawn_at_pos(spawner_position)
	
func on_spawn_item() -> void:
	if (selected_item_idx == 0 and player.is_on_floor()):
		spawn_skateboard()

func spawn_skateboard() -> void:
	var direction := 1 if player.sprite.flip_h else 0 # 0 = left, 1 = right
	var spawn_position := player.position - Vector2(16, 0) if direction == 1 else player.position + Vector2(16, 0)
		
	if (skateboard != null):
		var blip := blip_scene.instantiate()
		blip.position = skateboard.position
		skateboard.queue_free()
		add_child(blip)
		blip.animation_finished.connect(func(): blip.queue_free())
		
	var reverse_blip = reverse_blip_scene.instantiate()
	reverse_blip.position = spawn_position
	add_child(reverse_blip)
	await reverse_blip.animation_finished
	reverse_blip.queue_free()
		
	skateboard = skateboard_scene.instantiate()
	skateboard.set_turn_around_x(51 if direction == 0 else -51)
	skateboard.position = spawn_position
	add_child(skateboard)

func _on_chest_opened() -> void:
	key_count += 1


func on_door_opened() -> void:
	player.process_mode = Node.PROCESS_MODE_DISABLED
	var level_complete_indicator = level_complete_scene.instantiate()
	add_child(level_complete_indicator)
	await level_complete_indicator.get_node("AnimationPlayer").animation_finished
	change_level()
	
func change_level() -> void:
	match level_number:
		1:
			var level_2_scene := load("res://levels/level2.tscn") as PackedScene
			get_tree().change_scene_to_packed(level_2_scene)
