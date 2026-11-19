class_name Bullet
extends CharacterBody2D

@onready var sprite_2d = $Sprite2D
@onready var visible_notifier = $VisibleNotifier
@onready var death_timer = $DeathTimer as Timer

@export var direction : Vector2 = Vector2.UP
@export var speed : float = 1000.0
@export var damage : float = 1.0

func _physics_process(delta):
	move(delta)
	var collision = move_and_collide(direction * speed * delta)
	if collision:
		var collider = collision.get_collider()
		if collider is Enemy:
			collider.take_damage(damage)
		queue_free()

	
func move(delta):
	move_and_collide(direction * speed * delta)

func _on_visible_notifier_screen_exited() -> void:
	queue_free()
