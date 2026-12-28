class_name Powerup
extends CharacterBody2D

@onready var sprite_2d = $Sprite2D
@onready var visible_notifier = $VisibleNotifier

@export var direction : Vector2 = Vector2.DOWN
@export var speed : float = 50.0


func _physics_process(delta):
	var collision = move_and_collide(direction.normalized() * speed * delta)
	if collision:
		var collider = collision.get_collider()
		if collider and collider.has_method("powerup"):
			collider.powerup()
		queue_free()
func _on_visible_notifier_screen_exited() -> void:
	queue_free()
