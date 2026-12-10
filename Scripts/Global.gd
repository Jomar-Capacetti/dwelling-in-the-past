extends Node

var player_current_attack = false

var has_slide = false
var has_jetjump = false
var has_hook = false
var has_radar = false
var has_amulet = false

var checkpoint_position: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false


func set_checkpoint(spawn_pos: Vector2) -> void:
	checkpoint_position = spawn_pos
	has_checkpoint = true
