class_name Player
extends CharacterBody2D

@onready var axis = Vector2.ZERO
@onready var bullet_manager: Node = $BulletManager
@onready var powerup_particles = $PowerupParticles

@export var max_speed = 670
@export var acceleration = 99999
@export var friction = 99999
@export var life : int
@export var life_counter : Label
@export var upgrade_counter : Label
@export var weapon_level: int = 1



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
		print("kaput")
		bullet_manager.fire()
		
	
func death():
	print("ala moje zycie")
	var instance = explosion_scene.instantiate()
	instance.position = global_position
	$Sprite2D.visible = false
	set_collision_layer_value(1, false)
	is_dying = true
	get_tree().root.add_child(instance)
	instance.emitting = true
	var particle_lifetime = instance.lifetime+2
	var timer_node = get_tree().create_timer(particle_lifetime)
	timer_node.timeout.connect(instance.queue_free)
	timer_node.timeout.connect(spawn)
	if weapon_level > 1:
		weapon_level -= 1
	life = life-1
	life_counter.text = str(life)
	upgrade_counter.text = str(weapon_level)
	
func spawn():
	global_position = Vector2(837, 894)
	is_dying = false
	$Sprite2D.visible = true
	$AnimationPlayer.current_animation="blink"
	var timer_node = get_tree().create_timer(3)
	timer_node.timeout.connect(invincibility_disable)
	
func invincibility_disable():
	$AnimationPlayer.current_animation="idle"
	$CollisionShape2D.disabled = false
	set_collision_layer_value(1, true)
	
func powerup():
	powerup_particles.restart()
	weapon_level += 1
	upgrade_counter.text = str(weapon_level)
	
	
	
