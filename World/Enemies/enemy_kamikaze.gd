class_name EnemyKamikaze
extends CharacterBody2D

const suffer_sounds: Array[AudioStream] = [
	preload("res://Sound/SFX/enemy_suffer1.wav"),
	preload("res://Sound/SFX/enemy_suffer2.wav"),
	preload("res://Sound/SFX/enemy_suffer3.wav"),
	preload("res://Sound/SFX/enemy_suffer4.wav"),
	preload("res://Sound/SFX/enemy_suffer5.wav"),
]

@export var health : float = 2.0
@export var current_health : float

@export var speed_y : float = 300.0
@export var score_value: int = 100

@onready var sprite_2d = $Sprite2D
@onready var timer = $Timer
@onready var explosion = $Explosion

var is_dead : bool = false

func _ready() -> void:
	current_health = health
	if timer != null:
		timer.stop()

func _process(delta: float) -> void:
	global_position.y += speed_y * delta

	if global_position.y > 1100:
		queue_free()

	var collision = move_and_collide(Vector2.DOWN * speed_y * delta)
	if collision:
		var collider = collision.get_collider()
		if collider is Player:
			collider.death()
			take_damage(5)
	
	
func take_damage(damage):
	if is_dead:
		return
	current_health -= damage
	if current_health <= 0:
		death()
	else:
		shake_sprite()

func death():
	if is_dead:
		return
	is_dead = true
	collision_layer = 0
	collision_mask = 0
	GameData.add_score(score_value)
	explosion.reparent(get_tree().current_scene)
	explosion.emitting = true
	var particle_lifetime = explosion.lifetime+1
	var timer_node = get_tree().create_timer(particle_lifetime)
	timer_node.timeout.connect(explosion.queue_free)
	_play_suffer_sound()
	queue_free()



func shake_sprite() -> void:
	sprite_2d.modulate = Color(2.2, 2.2, 2.2, 1.0)
	get_tree().create_timer(0.08).timeout.connect(func() -> void:
		if is_instance_valid(sprite_2d):
			sprite_2d.modulate = Color.WHITE
	)

func _play_suffer_sound() -> void:
	if suffer_sounds.is_empty():
		return

	var stream: AudioStream = suffer_sounds.pick_random()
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
