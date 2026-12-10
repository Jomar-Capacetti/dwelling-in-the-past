extends CharacterBody2D

var enemies_in_range: Array[Node2D] = []
var enemy_attack_cooldown = true
var health = 100
var player_alive = true
var has_double_jumped = false
@onready var animated_sprite: AnimatedSprite2D = $SpriteAnimation

@export var projectile_scene: PackedScene
@export var muzzle_offset_x: float = 14.0
@onready var muzzle: Marker2D = $Muzzle

var attack_ip = false
var SPEED = 100.0
const JUMP_VELOCITY = -400.0
@export var wall_jump_force := Vector2(260.0, -340.0)
@export var wall_slide_speed := 100.0

@onready var wall_check_left: RayCast2D = $WallCheckLeft
@onready var wall_check_right: RayCast2D = $WallCheckRight


func _ready() -> void:
	animated_sprite.animation_finished.connect(_on_sprite_animation_finished)
	if Global.has_checkpoint:
		global_position = Global.checkpoint_position

# [ADDED] Place the callback right below _ready(), also at column 1
func _on_sprite_animation_finished() -> void:
	if animated_sprite.animation == "Blast":
		attack_ip = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		has_double_jumped = false
	var on_jumpable_wall := wall_check_left.is_colliding() or wall_check_right.is_colliding()
		
	if Global.has_hook and on_jumpable_wall:
		if velocity.y > wall_slide_speed:
			velocity.y = wall_slide_speed
		if Input.is_action_just_pressed("jump-up"):
			var wall_normal := 1.0 if wall_check_left.is_colliding() else -1.0
			velocity.x = wall_normal * wall_jump_force.x
			velocity.y = wall_jump_force.y
			print("double jump")
		if Input.is_action_just_pressed("ui_accept"):
			var wall_normal := 1.0 if wall_check_left.is_colliding() else -1.0
			velocity.x = wall_normal * wall_jump_force.x
			velocity.y = wall_jump_force.y
			print("double jump")
			
	if Input.is_action_just_pressed("ui_accept") and Global.has_jetjump == true:
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif !has_double_jumped:
			velocity.y = JUMP_VELOCITY * 1.1
			has_double_jumped = true
	if Input.is_action_just_pressed("jump-up"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif Global.has_hook and on_jumpable_wall:
			var wall_normal := 1.0 if wall_check_left.is_colliding() else -1.0
			velocity.x = wall_normal * wall_jump_force.x
			velocity.y = wall_jump_force.y
			has_double_jumped = false
		elif not has_double_jumped and Global.has_jetjump:
			velocity.y = JUMP_VELOCITY * 1.2
			has_double_jumped = true
			print("Double Jump!")
		else:
			print("Cant jump twice...right?")
	
	update_health()
	attack()
	
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	#var direction := Input.get_axis("ui_left", "ui_right")
	var direction := Input.get_axis("move-left", "move-right")
	
	if Input.is_action_pressed("Sprint") and Global.has_slide == true:
		SPEED = 200
	else:
		SPEED = 100
	
	if direction:
		if direction < 0:
			animated_sprite.flip_h = true
			muzzle.position.x = -abs(muzzle_offset_x)
		elif direction > 0:
			animated_sprite.flip_h = false
			muzzle.position.x = abs(muzzle_offset_x)
		velocity.x = direction * SPEED
		if not attack_ip:
			if is_on_floor():
				if Input.is_action_pressed("Sprint") and Global.has_slide == true:
					$SpriteAnimation.play("Sprint")
				else:
					$SpriteAnimation.play("Walk")
			#$Walk.visible = true
			#$AnimatedSprite2D.visible = false
			#$Jump.visible = false
			else:
				$SpriteAnimation.play("Jump")
			#$Walk.visible = false
			#$AnimatedSprite2D.visible = false
			#$Jump.visible = true
	else:
		velocity.x = move_toward(velocity.x, 0.2, SPEED)
		if not attack_ip:
			if is_on_floor():
				$SpriteAnimation.play("Idle")
				#$Walk.visible = false
				#$Idle.visible = true
				#$Jump.visible = false
			else:
				$SpriteAnimation.play("Jump")
				#$Walk.visible = false
				#$Jump.visible = true
				#$AnimatedSprite2D.visible = false
	
	move_and_slide()
	if health <= 0:
		if Global.has_checkpoint:
			health = 100
			velocity = Vector2.ZERO
			global_position = Global.checkpoint_position
			print("Respawned at checkpoint!")
		else:
			player_alive = false
			health = 0
			print("ur ded")
			get_tree().call_deferred("reload_current_scene")


func _on_player_hitbox_body_entered(body):
	if body.has_method("enemy"):
		enemies_in_range.append(body)
		$regin_timer.stop()
		take_damage(15)
		print("hitbox entered")
func _on_player_hitbox_body_exited(body):
	if body.has_method("enemy"):
		enemies_in_range.erase(body)
		if enemies_in_range.is_empty():
			pass
			$regin_timer.start()
		#$AnimatedSprite2D2.visible = false

		
func player():
	pass		


func _on_attack_cooldown_timeout() -> void:
	enemy_attack_cooldown = true 
	if not enemies_in_range.is_empty():
		take_damage(15)
	
func attack():
	#var dir = current_dir
	
	if Input.is_action_just_pressed("attack") and not attack_ip:
		if projectile_scene == null:
				push_warning("Projectile scene not assigned on Player!")
				return
		#Global.player_current_attack = true
		attack_ip = true
		$SpriteAnimation.play("Blast")
		
		await get_tree().create_timer(0.25).timeout
		
		if not is_inside_tree() or not player_alive:
			return
		var proj = projectile_scene.instantiate()
		proj.global_position = muzzle.global_position
		var shoot_dir := Vector2.LEFT if animated_sprite.flip_h else Vector2.RIGHT
		proj.direction = shoot_dir
		if proj.has_node("Sprite2D"):
			proj.get_node("Sprite2D").flip_h = animated_sprite.flip_h
		get_tree().current_scene.add_child(proj)
		print("pew")
		#$deal_attack_timer.start()
	
func take_damage(amount: int) -> void:
	if enemy_attack_cooldown:
		health = health - amount
		enemy_attack_cooldown = false
		$Attack_cooldown.start()
		$regin_timer.stop()
		print("ouch, only ", health)

func update_health():
	var healthbar = $HealthBar
	healthbar.value = health
	if health >= 100:
		healthbar.visible = false
	else:
		healthbar.visible = true	
		
func _on_regin_timer_timeout():
	if health < 100:
		health = health + 5
		if health > 100:
			health = 100
	if health <= 0:
		health = 0
