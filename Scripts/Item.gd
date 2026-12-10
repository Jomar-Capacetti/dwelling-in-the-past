extends Area2D

enum ItemType { SPRINT, JETPACK, GRAPPLE, RADAR, AMULET }

@export var item_type = ItemType.SPRINT:
	set(value):
		item_type = value
		_update_sprite()
@export var textures: Array[Texture2D] = [] # Drag your 3 sprites here in the Inspector

@onready var sprite: Sprite2D = $ItemSprite



func _ready() -> void:
	if item_type < textures.size():
		sprite.texture = textures[item_type]

func _update_sprite() -> void:
	# Prevent errors in @tool mode before @onready nodes are ready
	if not is_node_ready():
		return
	if item_type >= 0 and item_type < textures.size():
		sprite.texture = textures[item_type]


func _on_body_entered(body: Node2D) -> void:
	if item_type == 0:
		Global.has_slide = true
		print("Sprint Unlocked")
	elif item_type == 1:
		Global.has_jetjump = true
		print("Jet jump Unlocked")
	elif item_type == 2:
		Global.has_hook = true
		print("Grappling Unlocked")
	elif item_type == 3:
		Global.has_radar = true
		print("Radar Unlocked")
	elif item_type == 4:
		Global.has_amulet = true
		print("Amulet Unlocked")
	queue_free()
