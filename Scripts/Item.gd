extends Area2D

enum ItemType { SPRINT, JETPACK, GRAPPLE, RADAR, AMULET }

@export var item_type = ItemType.SPRINT
@export var textures: Array[Texture2D] = [] # Drag your 3 sprites here in the Inspector

@onready var sprite: Sprite2D = $ItemSprite


func _on_ready() -> void:
	if item_type < textures.size():
		sprite.texture = textures[item_type]




func _on_body_entered(body: Node2D) -> void:
	print("Whats this?")
	queue_free()
