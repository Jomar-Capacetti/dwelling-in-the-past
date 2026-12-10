extends CharacterBody2D

enum EnemyType { DRONE, MINION, MAGE, ELITE}

@export var enemy_type = EnemyType.DRONE:
	set(value):
		enemy_type = value
		if is_node_ready ():
			_setup_enemy_stats()

var knockback = Vector2.ZERO
var knockback_timer: float = 0.0
var max_health: int = 100 # [ADDED] Tracks max health per enemy type so HealthBar scales properly
var health: int = 100 # [
var speed = 60
var player_chase = false
var player = null

#var player_inattack_zone = false
var can_take_dmg = true
var is_dead: bool = false
var player_in_hitbox: Node2D = null

func _ready() -> void:
	_setup_enemy_stats()
	
func _setup_enemy_stats():
	max_health = 100 * (enemy_type + 1)
	health = max_health
	if has_node("healthbar"):
		$healthbar.max_value = max_health
		$healthbar.value = health
		$healthbar.visible = false
func _physics_process(delta: float):
	if is_dead:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if knockback_timer > 0.0:
		velocity = knockback
		knockback_timer -= delta
		if knockback_timer <= 0.0:
			knockback = Vector2.ZERO
	
	
	elif player_chase and player:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * speed
		if enemy_type == 0:
			$AnimatedSprite2D.play("AttackDrone")
			$AnimatedSprite2D.flip_h = direction.x > 0
		elif enemy_type == 1:
			$AnimatedSprite2D.play("AttackMinion")
			$AnimatedSprite2D.flip_h = direction.x < 0
		elif enemy_type == 2:
			$AnimatedSprite2D.play("AttackMage")
			$AnimatedSprite2D.flip_h = direction.x < 0
		elif enemy_type == 3:
				$AnimatedSprite2D.play("AttackElite")
				$AnimatedSprite2D.flip_h
	else:
		velocity = Vector2.ZERO
		if enemy_type == 0:
			$AnimatedSprite2D.play("IdleDrone")
		elif enemy_type == 1:
			$AnimatedSprite2D.flip_h
			$AnimatedSprite2D.play("IdleMinion")
		elif enemy_type == 2:
			$AnimatedSprite2D.play("IdleMage")
			$AnimatedSprite2D.flip_h
		elif enemy_type == 3:
				$AnimatedSprite2D.play("IdleElite")
				$AnimatedSprite2D.flip_h
		
	move_and_slide()
	#func _play_if_exists(anim_name: String) -> void:
		#if $AnimatedSprite2D.sprite_frames and $AnimatedSprite2D.sprite_frames.has_animation(anim_name):
			#$AnimatedSprite2D.play(anim_name)
		#else:
			#push_warning("Missing animation in SpriteFrames on " + name + ": '" + anim_name + "'")
	if player_in_hitbox and player_in_hitbox.has_method("take_damage"):
		player_in_hitbox.take_damage(15)
	
	update_health()
			
func _on_detection_area_body_entered(body: Node2D):
	if body.is_in_group("player") or body.has_method("player"):
		player = body
		player_chase = true
		

func _on_detection_area_body_exited(body: Node2D):
	if body == player:
		player = null
		player_chase = false
	
func enemy():
	pass

func take_damage(amount: int, knockback_dir: Vector2 = Vector2.ZERO, knockback_force: float = 150.0, knockback_duration: float = 0.15) -> void:
	if can_take_dmg == true:
		health = health - amount # [CHANGED] Uses projectile's damage amount instead of hardcoded 50
		$take_dmg_cooldown.start()
		can_take_dmg = false
		print("Headshot, enemy = ", health)
		if enemy_type == 0:
			$AnimatedSprite2D.play("DamageDrone")
		elif enemy_type == 1:
			$AnimatedSprite2D.play("DamageMinion")
			$AnimatedSprite2D.flip_h
		elif enemy_type == 2:
			$AnimatedSprite2D.play("DamageMage")
			$AnimatedSprite2D.flip_h
		elif enemy_type == 3:
				$AnimatedSprite2D.play("DamageElite")
				$AnimatedSprite2D.flip_h
		if knockback_dir != Vector2.ZERO: # [ADDED] Applies directional knockback when hit
			apply_knockback(knockback_dir, knockback_force, knockback_duration)
		if health <= 0:
			if enemy_type == 0:
				$AnimatedSprite2D.play("DeathDrone")
			elif enemy_type == 1:
				$AnimatedSprite2D.play("DeathMinion")
				$AnimatedSprite2D.flip_h
			elif enemy_type == 2:
				$AnimatedSprite2D.play("DeathMage")
				$AnimatedSprite2D.flip_h
			
			self.queue_free()
		
func _on_take_dmg_cooldown_timeout() -> void:
	can_take_dmg = true
	
func update_health():
	var healthbar = $healthbar
	healthbar.value = health
	if health >= 100:
		healthbar.visible = false
	else:
		healthbar.visible = true	

func apply_knockback(direction: Vector2, force: float, knockback_duration: float) -> void:
	knockback = direction * force * .5
	knockback_timer = knockback_duration
