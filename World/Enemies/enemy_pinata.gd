class_name EnemyPinata
extends CharacterBody2D

@export var health : float = 5.0
@export var current_health : float

@export var speed_x : float = 40.0
@export var amplitude : float = 300.0
@export var speed_y : float = 10.0 

@onready var sprite_2d = $Sprite2D
@onready var timer = $Timer
@onready var explosion = $Explosion

var powerup_scene = load("res://World/Enemies/powerup.tscn")

var start_x : float
var adding : bool = true

func _ready() -> void:
	timer.wait_time = 1.5
	current_health = health
	start_x = global_position.x

func _process(delta: float) -> void:
	var time = Time.get_ticks_msec() / 1000.0
	global_position.x = start_x + sin(time * (speed_x / 50.0)) * amplitude
	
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
	current_health -= damage
	print("ouch")
	if current_health <= 0:
		death()

func death():
	explosion.reparent(get_tree().current_scene)
	explosion.emitting = true
	var particle_lifetime = explosion.lifetime+1
	var timer_node = get_tree().create_timer(particle_lifetime)
	var instance = powerup_scene.instantiate()
	get_tree().root.add_child(instance)
	instance.position = global_position + Vector2(0, +50)
	timer_node.timeout.connect(explosion.queue_free)

	queue_free()
	
		
	
