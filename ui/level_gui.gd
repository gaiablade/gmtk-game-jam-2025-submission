class_name LevelGui
extends CanvasLayer

var key_count := 0
var keys_label: Label
var item_slots: Array[TextureRect] = []

func _ready() -> void:
	keys_label = get_node("Control/Keys Label")
	
	var item_slots_vbox_container = get_node("Control/Item Slots")
	for child in item_slots_vbox_container.get_children():
		item_slots.append(child as TextureRect)

func set_selected_item(idx: int) -> void:
	var item_slot = item_slots[idx]
	var texture = item_slot.texture as AtlasTexture
	texture.region = Rect2(16, 0, 16, 16)

func on_key_get() -> void:
	key_count += 1
	keys_label.text = "KEYS: %s" % key_count
