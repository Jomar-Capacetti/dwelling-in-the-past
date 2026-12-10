@tool
extends Area2D

enum NPCType {
	BEARD,
	CRAB,
	HAT,
	HIPS,
	IDLE,
	WOMAN,
	CROW,
	FRAME,
	DILE,
	PLAYER
}

@export var npc_type: NPCType = NPCType.BEARD:
	set(value):
		npc_type = value
		_update_visual()

@export var npc_name: String = "Villager"
@export_multiline var dialogue_lines: Array[String] = ["Hello traveler!"]

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var prompt_label: Label = $InteractPrompt # Optional Label above NPC's head (e.g. "[E] Talk")

var player_in_range: bool = false

func _ready() -> void:
	_update_visual()
	if not Engine.is_editor_hint():
		if prompt_label:
			prompt_label.visible = false
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)

func _update_visual() -> void:
	if not is_node_ready() or animated_sprite == null:
		return

	var anim_name: String = NPCType.keys()[npc_type].to_lower() # e.g., VILLAGER -> "villager"
	if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation(anim_name):
		animated_sprite.play(anim_name)
	else:
		push_warning("NPC missing animation in SpriteFrames: " + anim_name)

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if player_in_range and event.is_action_pressed("interact"): # Bind "interact" (e.g. E key) in Input Map
		interact()

func interact() -> void:
	print(npc_name, ": ", dialogue_lines)
	# Hook your dialogue UI box here, e.g.:
	# DialogueManager.start_dialogue(npc_name, dialogue_lines)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.has_method("player"):
		player_in_range = true
		if prompt_label:
			prompt_label.visible = true
		# Face the player automatically
		animated_sprite.flip_h = body.global_position.x < global_position.x

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") or body.has_method("player"):
		player_in_range = false
		if prompt_label:
			prompt_label.visible = false
