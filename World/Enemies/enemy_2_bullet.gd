class_name Enemy_2_Bullet
extends CharacterBody2D

@onready var sprite_2d = $Sprite2D
@onready var visible_notifier = $VisibleNotifier
@onready var death_timer = $Timer as Timer
@onready var player = get_node("../World/Player")

@export var direction : Vector2 = Vector2.DOWN
@export var speed : float = 150.0

@export var cp_mult: float = 10
var cp: float

func _ready():
	cp = global_position.x
	pass

func _physics_process(delta):
	move(delta)
	var collision = move_and_collide(direction * speed * delta)
	if collision:
		var collider = collision.get_collider()
		if collider is Player:
			collider.death()
			queue_free()
		if collider is not EnemyBullet or Bullet:
			queue_free()
		

	
func move(delta):
	move_and_collide(direction * speed * delta)

func _on_visible_notifier_screen_exited() -> void:
	queue_free()
