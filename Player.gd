extends CharacterBody2D

var enemy_inattack_range = false
var enemy_attack_cooldown = true
var health = 100
var player_alive = true
var has_double_jumped = false

var attack_ip = false
const SPEED = 100.0
const JUMP_VELOCITY = -270.0

var has_slide = false
var has_hook = false
var has_jetjump = false
var has_radar = false
var has_amulet = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if is_on_floor():
		has_double_jumped = false
		
	if Input.is_action_just_pressed("jump-up"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif !has_double_jumped:
			velocity.y = JUMP_VELOCITY * 1.2
			has_double_jumped = true
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif !has_double_jumped:
			velocity.y = JUMP_VELOCITY * 1.1
			has_double_jumped = true
	update_health()
	attack()
	if not is_on_floor():
		velocity += get_gravity() * delta
	# Handle jump.
	enemy_attack()
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	#var direction := Input.get_axis("ui_left", "ui_right")
	var direction := Input.get_axis("move-left", "move-right")
	
	#if direction:
		#velocity.x = direction * SPEED
	if direction:
		velocity.x = direction * SPEED
		if is_on_floor():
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
		player_alive = false
		health = 0
		print("ur ded")
		self.queue_free()


func _on_player_hitbox_body_entered(body):
	if body.has_method("enemy"):
		enemy_inattack_range = true
		$regin_timer.stop()

func _on_player_hitbox_body_exited(body):
	if body.has_method("enemy"):
		enemy_inattack_range = false
		$regin_timer.start()
		#$AnimatedSprite2D2.visible = false

func enemy_attack():
	if enemy_inattack_range and enemy_attack_cooldown == true:
		health = health - 15
		enemy_attack_cooldown = false
		$Attack_cooldown.start()
		print("ouch, only",health)
		
func player():
	pass		


func _on_attack_cooldown_timeout() -> void:
	enemy_attack_cooldown = true 

func attack():
	#var dir = current_dir
	
	if Input.is_action_just_pressed("attack"):
		Global.player_current_attack = true
		attack_ip = true
		if enemy_inattack_range:
			$AnimatedSprite2D2.visible = true
			$SwingCycle.start()
			await $SwingCycle.timeout
			$AnimatedSprite2D2.visible = false
		else:
			$AnimatedSprite2D2.visible = true
			$SwingCycle.start()
			await $SwingCycle.timeout
			$AnimatedSprite2D2.visible = false
		$deal_attack_timer.start()
	

func _on_deal_attack_timer_timeout() -> void:
	$deal_attack_timer.stop()
	Global.player_current_attack
	attack_ip = false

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
