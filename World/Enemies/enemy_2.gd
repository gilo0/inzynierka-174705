class_name Enemy_2
extends CharacterBody2D

@export var health : float = 3.0
@export var current_health : float

@export var speed_x : float = 30.0
@export var amplitude : float = 15.0
@export var speed_y : float = 45.0 
@export var score_value: int = 200

@onready var sprite_2d = $Sprite2D
@onready var timer = $Timer
@onready var explosion = $Explosion

var time_elapsed : float = 0.0
var phase_offset : float = 0.0
var bullet_scene = load("res://World/Enemies/enemy_2_bullet.tscn")
var start_x : float
var bullet_rotation : float = -0.5
var adding : bool = true
var is_dead : bool = false

func _ready() -> void:
	timer.wait_time = 1.5 #cooldown strzalu
	current_health = health
	start_x = global_position.x
	phase_offset = randf_range(0.0, TAU) #losowe miejsce na sinusoidzie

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

	queue_free()
	
func _on_timer_timeout() -> void:
	for i in range(0,3):
		var instance = bullet_scene.instantiate()
		get_tree().root.add_child(instance)
		instance.position = global_position + Vector2(0, +50)
		instance.direction = instance.direction.rotated(bullet_rotation)
		if bullet_rotation == 0.5:
			bullet_rotation = -0.5
		else:
			bullet_rotation += 0.5
			
func shake_sprite() -> void:
	sprite_2d.modulate = Color(2.2, 2.2, 2.2, 1.0)
	get_tree().create_timer(0.08).timeout.connect(func() -> void:
		if is_instance_valid(sprite_2d):
			sprite_2d.modulate = Color.WHITE
	)
		
	
