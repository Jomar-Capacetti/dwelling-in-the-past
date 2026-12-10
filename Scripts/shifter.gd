extends Area2D

# [REMOVED] @export_file("*.tscn") var target_scene_path (all Shifters are on the same map)
# [REMOVED] @export var target_spawn_marker: String (replaced by direct Node2D reference below)
@export var destination_marker: Node2D # [CHANGED] Drag the target Marker2D from your map directly into this Inspector slot
@export var require_interact: bool = false # Set true if player must press "interact" (E) instead of walking in
@export var sets_checkpoint_on_arrival: bool = true # Saves the arrival spot as the player's new respawn point

var player_in_shifter: Node2D = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if require_interact and player_in_shifter and event.is_action_pressed("interact"):
		_trigger_shift(player_in_shifter)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.has_method("player"):
		player_in_shifter = body
		if not require_interact:
			_trigger_shift(body)

func _on_body_exited(body: Node2D) -> void:
	if body == player_in_shifter:
		player_in_shifter = null

func _trigger_shift(player: Node2D) -> void:
	# [CHANGED] Simplified to only move the player to destination_marker on the current map
	if destination_marker == null:
		push_warning("Shifter has no destination_marker assigned: " + name)
		return

	player.global_position = destination_marker.global_position
	player.velocity = Vector2.ZERO

	if sets_checkpoint_on_arrival:
		Global.set_checkpoint(destination_marker.global_position)
