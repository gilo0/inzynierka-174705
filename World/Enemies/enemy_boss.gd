class_name Boss
extends CharacterBody2D

signal boss_defeated

@export var health : float = 250.0
@export var current_health : float

@export var arena_y : float = 160.0
@export var entry_speed_y : float = 100.0
@export var patrol_speed_x : float = 130.0
@export var min_x : float = 180.0
@export var max_x : float = 1480.0

@export var shoot_cooldown : float = 1
@export var fan_bullet_count : int = 9
@export var fan_spread_deg : float = 65.0
@export var bullet_speed : float = 320.0
@export var score_value : int = 2500

@export var death_shake_strength : float = 25.0
@export var death_shake_duration : float = 3
@export var death_shake_frequency : float = 32.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer : Timer = $Timer
@onready var explosion : GPUParticles2D = $Explosion

var bullet_scene : PackedScene = preload("res://World/Enemies/enemy_bullet.tscn")
var patrol_dir : float = 1.0
var is_entering : bool = true
var is_dead : bool = false

func _ready() -> void:
	animated_sprite.play("idle")
	add_to_group("enemy")
	current_health = health
	patrol_dir = -1.0 if randf() < 0.5 else 1.0

	if timer != null:
		timer.wait_time = shoot_cooldown
		if not timer.timeout.is_connected(_on_timer_timeout):
			timer.timeout.connect(_on_timer_timeout)
		timer.stop()

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if is_entering:
		global_position.y = move_toward(global_position.y, arena_y, entry_speed_y * delta)
		if is_equal_approx(global_position.y, arena_y):
			is_entering = false
			if timer != null:
				timer.start()
		return

	global_position.y = arena_y
	global_position.x += patrol_dir * patrol_speed_x * delta

	if global_position.x >= max_x:
		global_position.x = max_x
		patrol_dir = -1.0
	elif global_position.x <= min_x:
		global_position.x = min_x
		patrol_dir = 1.0

	var collision := move_and_collide(Vector2(patrol_dir * patrol_speed_x * delta, 0.0))
	if collision != null:
		var collider := collision.get_collider()
		if collider is Player:
			collider.death()
			take_damage(5.0)

func take_damage(damage: float) -> void:
	if is_dead:
		return
	current_health -= damage
	if current_health <= 0.0:
		current_health = 0.0
		death()
	else:
		shake_sprite()

func death() -> void:
	if is_dead:
		return
	is_dead = true

	if timer != null:
		timer.stop()

	collision_layer = 0
	collision_mask = 0
	GameData.add_score(score_value)
	boss_defeated.emit()

	var parent := get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	_trigger_death_screen_shake(parent)

	if explosion != null:
		explosion.reparent(parent)
		explosion.add_to_group("explosion")
		explosion.emitting = true
		var particle_lifetime := explosion.lifetime + 3.0
		get_tree().create_timer(particle_lifetime).timeout.connect(func() -> void:
			if is_instance_valid(explosion):
				explosion.queue_free()
		)

	queue_free()

func _trigger_death_screen_shake(host: Node) -> void:
	if host == null:
		return

	var cam := get_viewport().get_camera_2d()
	var target: Node2D = cam if cam != null else (host as Node2D)
	if target == null:
		return

	var base_offset := cam.offset if cam != null else target.position
	var steps := maxi(int(death_shake_duration * death_shake_frequency), 4)
	var step_time := death_shake_duration / float(steps)

	var tween := host.create_tween()
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_ease(Tween.EASE_OUT)

	for i in range(steps):
		var decay := pow(1.0 - (float(i) / float(steps)), 1.6)
		var sign_x := -1.0 if (i % 2 == 0) else 1.0
		var amp := death_shake_strength * randf_range(0.75, 1.15) * decay
		var target_pos := base_offset + Vector2(sign_x * amp, 0.0)

		if cam != null:
			tween.tween_property(cam, "offset", target_pos, step_time)
		else:
			tween.tween_property(target, "position", target_pos, step_time)

	if cam != null:
		tween.tween_property(cam, "offset", base_offset, step_time)
	else:
		tween.tween_property(target, "position", base_offset, step_time)

func _on_timer_timeout() -> void:
	if is_dead or is_entering or bullet_scene == null:
		return
	_fire_fan_pattern()

func _fire_fan_pattern() -> void:
	var parent := get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	var origin := global_position + Vector2(0.0, 156.0)
	var count := maxi(fan_bullet_count, 1)
	var half_spread := deg_to_rad(fan_spread_deg * 0.5)

	for i in range(count):
		var t := 0.5 if count == 1 else float(i) / float(count - 1)
		var angle: float = lerp(-half_spread, half_spread, t)
		var dir := Vector2.DOWN.rotated(angle).normalized()

		var instance := bullet_scene.instantiate()
		parent.add_child(instance)
		instance.global_position = origin
		instance.add_to_group("enemy_bullet")

		if "direction" in instance:
			instance.direction = dir
		if "speed" in instance:
			instance.speed = bullet_speed
		if instance is Node2D:
			instance.rotation = dir.angle() - PI * 0.5

var _hit_tween: Tween
func shake_sprite() -> void:
	var visual: CanvasItem = animated_sprite
	if visual == null or not is_instance_valid(visual):
		return

	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()

	visual.modulate = Color(2.2, 2.2, 2.2, 1.0)
	_hit_tween = create_tween()
	_hit_tween.tween_interval(0.08)
	_hit_tween.tween_callback(func() -> void:
		if is_instance_valid(visual):
			visual.modulate = Color.WHITE
	)
	
