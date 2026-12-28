class_name BulletManager
extends Node2D

@export var twin_spacing := 14.0
@export var spread_angle_deg := 15.0
@export var player: Node
@export var rotate_body := true

var bullet_scene = load("res://Player/bullet.tscn")

func fire() -> void:
	if bullet_scene == null:
		push_warning("BulletManager: brak bullet_scene.")
		return

	var level: int = player.weapon_level
	var origin := global_position + Vector2(0, -25)

	match level:
		1: #pojedynczy
			_spawn_bullet(origin, Vector2.UP, 1)
		2: #podwójny - obok siebie
			_spawn_bullet(origin + Vector2(-twin_spacing * 0.5, 0), Vector2.UP, 2)
			_spawn_bullet(origin + Vector2(twin_spacing * 0.5, 0), Vector2.UP, 2)
		3: #potrójny - wachlarz
			for deg in [-spread_angle_deg, 0.0, spread_angle_deg]:
				_spawn_bullet(origin, Vector2.UP.rotated(deg_to_rad(deg)), 3)
		4: #potrójny wachlarz z podwójnym w środku
			for deg in [-spread_angle_deg, spread_angle_deg]:
				_spawn_bullet(origin + Vector2(-twin_spacing * 0.5, 0), Vector2.UP, 4)
				_spawn_bullet(origin + Vector2(twin_spacing * 0.5, 0), Vector2.UP, 4)
				_spawn_bullet(origin, Vector2.UP.rotated(deg_to_rad(deg)), 4)

func _spawn_bullet(spawn_pos: Vector2, dir: Vector2, level: int) -> void:
	var bullet := bullet_scene.instantiate() as Bullet
	if bullet == null:
		push_warning("BulletManager: instancja nie jest typu Bullet.")
		return

	match level:
		1:
			bullet.damage = 1.0
			bullet.speed = 1000.0
		2:
			bullet.damage = 2.0
			bullet.speed = 1150.0
		3:
			bullet.damage = 3.0
			bullet.speed = 1300.0
		_:
			bullet.damage = 4.0
			bullet.speed = 1450.0

	bullet.position = spawn_pos
	bullet.direction = dir.normalized()

	var visual_rotation := bullet.direction.angle() + PI * 0.5
	if rotate_body:
		bullet.rotation = visual_rotation
	elif bullet.sprite_2d != null:
		bullet.sprite_2d.rotation = visual_rotation

	get_tree().root.add_child(bullet)
