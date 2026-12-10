extends Area2D


@export var speed: float = 400.0
@export var damage: int = 50
@export var knockback_force: float = 180.0

var direction: Vector2 = Vector2.RIGHT

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	# Ignore the player who fired the shot
	if body.is_in_group("player") or body.has_method("player"):
		return

	# Deal damage and knockback if the body is an enemy
	if body.has_method("take_damage"):
		body.take_damage(damage, direction, knockback_force)

	# Destroy the projectile when it hits an enemy or a TileMap wall
	queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
