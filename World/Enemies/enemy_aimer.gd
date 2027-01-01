class_name EnemyAimer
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

@export var speed_x : float = 30.0
@export var amplitude : float = 5.0
@export var speed_y : float = 20.0
@export var score_value: int = 150

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer = $Timer
@onready var explosion = $Explosion

var time_elapsed : float = 0.0
var phase_offset : float = 0.0
var bullet_scene = load("res://World/Enemies/enemy_bullet.tscn")
var start_x : float
var is_dead : bool = false

func _ready() -> void:
	animated_sprite.play("idle")
	timer.wait_time = 2.0 # cooldown strzalu
	current_health = health
	start_x = global_position.x
	phase_offset = randf_range(0.0, TAU)

func _process(delta: float) -> void:
	time_elapsed += delta
	global_position.x = start_x + sin(time_elapsed * (speed_x / 50.0) + phase_offset) * amplitude
	global_position.y += speed_y * delta

	if global_position.y > 1100:
		queue_free()

	var collision = move_and_collide(Vector2.DOWN * speed_x * delta)
	if collision:
		var collider = collision.get_collider()
		if collider is Player:
			collider.death()
			take_damage(5)

func take_damage(damage: float) -> void:
	if is_dead:
		return
	current_health -= damage
	if current_health <= 0:
		death()
	else:
		shake_sprite()

func death() -> void:
	if is_dead:
		return
	is_dead = true
	collision_layer = 0
	collision_mask = 0
	GameData.add_score(score_value)
	explosion.reparent(get_tree().current_scene)
	explosion.emitting = true
	var particle_lifetime = explosion.lifetime + 1.0
	var timer_node = get_tree().create_timer(particle_lifetime)
	timer_node.timeout.connect(explosion.queue_free)
	_play_suffer_sound()
	queue_free()

func _on_timer_timeout() -> void:
	if is_dead:
		return

	var player := _find_player()
	if player == null:
		return

	var spawn_pos := global_position + Vector2(0, 50)
	var direction := (player.global_position - spawn_pos).normalized()

	var instance = bullet_scene.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.global_position = spawn_pos
	instance.direction = direction
	instance.rotation = direction.angle() - PI / 2.0

func _find_player() -> Player:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0 and players[0] is Player:
		return players[0]

	return _find_player_recursive(get_tree().current_scene)

func _find_player_recursive(node: Node) -> Player:
	if node == null:
		return null
	if node is Player:
		return node
	for child in node.get_children():
		var found := _find_player_recursive(child)
		if found != null:
			return found
	return null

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
