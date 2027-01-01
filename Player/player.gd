class_name Player
extends CharacterBody2D

@onready var axis = Vector2.ZERO
@onready var bullet_manager: Node = $BulletManager
@onready var powerup_particles = $PowerupParticles
@onready var sprite_2d: Sprite2D = $Sprite2D

@export var sprite_idle: Texture2D
@export var sprite_fly_left: Texture2D
@export var sprite_fly_right: Texture2D

@export var max_speed = 670
@export var acceleration = 99999
@export var friction = 99999
@export var life : int
@export var life_counter : Label
@export var upgrade_counter : Label
@export var weapon_level: int = 1

@export var death_shake_strength : float = 26.0
@export var death_shake_duration : float = 0.45
@export var death_shake_frequency : float = 34.0

const shoot_sound: AudioStream = preload("res://Sound/SFX/player_shoot.mp3")
const death_sound: AudioStream = preload("res://Sound/SFX/player_death.wav")
const powerup_sound: AudioStream = preload("res://Sound/SFX/powerup.mp3")

signal game_over

var is_dying : bool = false

var bullet_scene = load("res://Player/bullet.tscn")
var enemy_scene = load("res://World/Enemies/enemy_2.tscn")
var explosion_scene = load("res://explosion.tscn")

func _ready():
	life_counter.text = str(life)
	upgrade_counter.text = str(weapon_level)
	bullet_manager.player = self

func _physics_process(delta):
	if is_dying:
		return
	move(delta)
	shoot()

func get_input_axis():
	axis.x = int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left"))
	axis.y = int(Input.is_action_pressed("move_down")) - int(Input.is_action_pressed("move_up"))
	
	return axis.normalized()
	
func move(delta):
	axis = get_input_axis()
	_update_flight_sprite(axis.x)
	
	if axis == Vector2.ZERO:
		apply_friction(friction * delta)
	else:
		apply_movement(axis * acceleration * delta)
		
	move_and_slide()
	
func apply_friction(amount):
	if velocity.length() > amount:
		velocity -= velocity.normalized() * amount
	else:
		velocity = Vector2.ZERO

func apply_movement(accel):
	velocity += accel
	velocity = velocity.limit_length(max_speed)
	
func shoot():
	if Input.is_action_just_pressed("shoot"):
		bullet_manager.fire()
		_play_shoot_sound()

func death():
	if is_dying:
		return
	is_dying = true

	var host := get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	_trigger_death_screen_shake(host)
	_play_death_sound()
	var instance = explosion_scene.instantiate()
	instance.global_position = global_position
	instance.add_to_group("explosion")
	$Sprite2D.visible = false
	set_collision_layer_value(1, false)
	host.add_child(instance)
	instance.emitting = true
	var particle_lifetime = instance.lifetime + 2
	var timer_node = get_tree().create_timer(particle_lifetime)
	timer_node.timeout.connect(func() -> void:
		if is_instance_valid(instance):
			instance.queue_free()
	)
	
	if weapon_level > 1:
		weapon_level -= 1
	life = life - 1
	life_counter.text = str(life)
	upgrade_counter.text = str(weapon_level)
	if life < 0:
		await get_tree().create_timer(3, true).timeout
		if is_inside_tree():
			game_over.emit()
		return
	timer_node.timeout.connect(spawn)

func _trigger_death_screen_shake(host: Node) -> void:
	if host == null or not is_instance_valid(host):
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
		
func spawn():
	global_position = Vector2(837, 894)
	is_dying = false
	$Sprite2D.visible = true
	$AnimationPlayer.current_animation = "blink"
	var timer_node = get_tree().create_timer(3)
	timer_node.timeout.connect(invincibility_disable)
	
func invincibility_disable():
	$AnimationPlayer.current_animation = "idle"
	$CollisionShape2D.disabled = false
	set_collision_layer_value(1, true)
	
func powerup():
	_play_powerup_sound()
	powerup_particles.restart()
	weapon_level += 1
	upgrade_counter.text = str(weapon_level)
	
func _update_flight_sprite(dir_x: float) -> void:
	if sprite_2d == null:
		return

	var target_texture := sprite_idle
	if dir_x < 0.0 and sprite_fly_left != null:
		target_texture = sprite_fly_left
	elif dir_x > 0.0 and sprite_fly_right != null:
		target_texture = sprite_fly_right

	if target_texture != null and sprite_2d.texture != target_texture:
		sprite_2d.texture = target_texture
		
func _play_shoot_sound() -> void:
	var stream: AudioStream = shoot_sound
	if stream == null:
		return
	var host := get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = &"SFX"
	player.global_position = global_position
	player.pitch_scale = randf_range(0.9, 1.06)
	host.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
	
func _play_death_sound() -> void:
	var stream: AudioStream = death_sound
	if stream == null:
		return
	var host := get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = &"SFX"
	player.global_position = global_position
	player.pitch_scale = randf_range(0.9, 1.06)
	host.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
	
func _play_powerup_sound() -> void:
	var stream: AudioStream = powerup_sound
	if stream == null:
		return
	var host := get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.bus = &"SFX"
	player.global_position = global_position
	player.pitch_scale = randf_range(0.9, 1.06)
	host.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
