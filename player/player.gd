class_name Player
extends CharacterBody2D

enum PlayerState { WAVING, MOVABLE }

signal on_death
signal on_spawn_item
signal on_world_shift
signal on_wave_finished

@export var max_speed: float = 6.0
@export var acceleration: float = 2.0
@export var deceleration: float = 12.0
@export var jump_strength: float = 200.0;
@export var input_enabled: bool = false;

const jump_sfx = preload("res://sfx/movement/jump.wav")

var state := PlayerState.WAVING
var xd: float
var sprite: AnimatedSprite2D
var interaction_caster: Area2D
var sfx_player: AudioStreamPlayer


func _ready() -> void:
	sprite = get_node("AnimatedSprite2D")
	interaction_caster = get_node("Interaction Caster")
	sfx_player = get_node("Sfx Player")


func _process(delta: float) -> void:
	match state:
		PlayerState.WAVING:
			apply_gravity(delta)
			move_and_slide()
			if sprite.is_playing():
				return
			
			on_wave_finished.emit()
			sprite.animation = "idle"
			sprite.play()
			state = PlayerState.MOVABLE
			return
		PlayerState.MOVABLE:
			# movement
			process_movement(delta)
			process_jump()
			apply_gravity(delta)
			move_and_slide()
			
			process_interactions()
			check_kill_plane()
			check_for_item_spawn()


func process_movement(delta: float) -> void:
	if !input_enabled: return
	
	xd = Input.get_axis("move_left", "move_right")
	if (xd == 0):
		if (velocity.x > 0):
			velocity.x = max(velocity.x - deceleration * delta, 0)
		else:
			velocity.x = min(velocity.x + deceleration * delta, 0)
	else:
		if (xd > 0):
			velocity.x = min(velocity.x + xd * acceleration * delta, max_speed);
		else:
			velocity.x = max(velocity.x + xd * acceleration * delta, -max_speed)
	check_for_animation_change()


func process_jump() -> void:
	if !input_enabled or is_overlapping_interactable_object():
		return
	if (Input.is_action_just_pressed("jump") and is_on_floor()):
		sfx_player.stream = jump_sfx
		sfx_player.play()
		velocity.y = -jump_strength


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


func check_for_animation_change() -> void:
	if (xd < 0):
		sprite.flip_h = true
	elif (xd > 0):
		sprite.flip_h = false

	if (xd != 0 and sprite.animation != "walk"):
		sprite.animation = "walk"
		sprite.play()
	elif (xd == 0 and sprite.animation != "idle"):
		sprite.animation = "idle"
		sprite.play()


func is_overlapping_interactable_object() -> bool:
	var areas := interaction_caster.get_overlapping_areas()
	if (areas.any(func(area): return area is InteractionReceiver and area.is_interactable)):
		return true
	return false


func process_interactions() -> void:
	if (!Input.is_action_just_pressed("interact")):
		return
		
	var areas := interaction_caster.get_overlapping_areas()
	for area in areas:
		if (area is InteractionReceiver):
			area.on_interact.emit()


func check_kill_plane() -> void:
	var areas := interaction_caster.get_overlapping_areas()
	for area in areas:
		if (area is KillPlane):
			on_death.emit()


func check_for_item_spawn() -> void:
	if (Input.is_action_just_pressed("spawn_item")):
		on_spawn_item.emit()
		

func respawn_at_pos(pos: Vector2):
	velocity = Vector2.ZERO
	state = PlayerState.WAVING
	position = pos
	sprite.animation = "wave"
	sprite.play()
	pass
