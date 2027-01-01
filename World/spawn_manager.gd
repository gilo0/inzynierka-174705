class_name SpawnManager
extends Node

@export var markers: Array[Marker2D] = []
@export var spawn_parent: Node = null

@export var enemy_scene: PackedScene = preload("res://World/Enemies/enemy.tscn")
@export var enemy_2_scene: PackedScene = preload("res://World/Enemies/enemy_2.tscn")
@export var enemy_pinata_scene: PackedScene = preload("res://World/Enemies/enemy_pinata.tscn")
@export var enemy_aimer_scene: PackedScene = preload("res://World/Enemies/enemy_aimer.tscn")
@export var enemy_kamikaze_scene: PackedScene = preload("res://World/Enemies/enemy_kamikaze.tscn")
@export var enemy_boss_scene: PackedScene = preload("res://World/Enemies/enemy_boss.tscn")
@export var powerup_scene = preload("res://World/Enemies/powerup.tscn")

var is_running: bool = false

func setup(p_markers: Array[Marker2D], p_spawn_parent: Node = null) -> void:
	markers = p_markers
	spawn_parent = p_spawn_parent if p_spawn_parent != null else get_tree().current_scene

func spawn_enemy(enemy_type: PackedScene, marker_index: int) -> void:
	if enemy_type == null:
		return
	if marker_index < 0 or marker_index >= markers.size():
		push_warning("SpawnManager: zly indeks markera: %d" % marker_index)
		return

	var marker := markers[marker_index]
	if marker == null:
		return

	var parent := spawn_parent if spawn_parent != null else get_tree().current_scene
	if parent == null:
		return

	var instance := enemy_type.instantiate()
	instance.global_position = marker.global_position
	parent.add_child(instance)

func spawn_on_markers(enemy_type: PackedScene, indices: Array[int]) -> void:
	for idx in indices:
		spawn_enemy(enemy_type, idx)


func wave_intro_duo() -> void:
	spawn_on_markers(enemy_scene, [3, 4])

func wave_scout_line() -> void:
	spawn_on_markers(enemy_scene, [2, 3, 4, 5])

func wave_single_pinata() -> void:
	spawn_enemy(enemy_pinata_scene, 4)

func wave_twin_scouts() -> void:
	spawn_on_markers(enemy_scene, [1, 6])

func wave_first_aimer() -> void:
	spawn_enemy(enemy_aimer_scene, 3)

func wave_enemy2_pair() -> void:
	spawn_on_markers(enemy_2_scene, [2, 5])
	
func wave_enemy2_group_left() -> void:
	spawn_on_markers(enemy_2_scene, [0, 1, 2])
	await _wait(1)
	spawn_on_markers(enemy_2_scene, [1, 2, 3])
	await _wait(1)
	spawn_on_markers(enemy_2_scene, [2, 3, 4])
	
func wave_enemy2_group_right() -> void:
	spawn_on_markers(enemy_2_scene, [0, 1, 2])
	await _wait(1)
	spawn_on_markers(enemy_2_scene, [1, 2, 3])
	await _wait(1)
	spawn_on_markers(enemy_2_scene, [2, 3, 4])

func wave_aimers_pair() -> void:
	spawn_enemy(enemy_aimer_scene, 4)
	await _wait(2.2)
	if not is_running:
		return
	spawn_enemy(enemy_aimer_scene, 3)

func wave_mixed_flank() -> void:
	spawn_on_markers(enemy_2_scene, [1, 6])
	await _wait(1.3)
	if not is_running:
		return
	spawn_enemy(enemy_aimer_scene, 4)


func wave_left_swarm_scouts() -> void:
	for idx in [0, 1, 2, 3, 4]:
		if not is_running:
			return
		spawn_enemy(enemy_scene, idx)
		await _wait(0.18)

func wave_right_swarm_scouts() -> void:
	for idx in [7, 6, 5, 4, 3]:
		if not is_running:
			return
		spawn_enemy(enemy_scene, idx)
		await _wait(0.18)

func wave_pincer_enemy2() -> void:
	spawn_on_markers(enemy_2_scene, [0, 7])
	await _wait(0.55)
	if not is_running:
		return
	spawn_on_markers(enemy_2_scene, [1, 6])
	await _wait(0.55)
	if not is_running:
		return
	spawn_on_markers(enemy_2_scene, [2, 5])

func wave_left_kamikaze_swarm() -> void:
	for idx in [0, 1, 2, 3, 4, 5]:
		if not is_running:
			return
		spawn_enemy(enemy_kamikaze_scene, idx)
		await _wait(0.14)

func wave_right_kamikaze_swarm() -> void:
	for idx in [7, 6, 5, 4, 3, 2]:
		if not is_running:
			return
		spawn_enemy(enemy_kamikaze_scene, idx)
		await _wait(0.14)

func wave_alternating_side_swarm() -> void:
	var order := [0, 7, 1, 6, 2, 5, 3, 4]
	for idx in order:
		if not is_running:
			return
		spawn_enemy(enemy_kamikaze_scene, idx)
		await _wait(0.15)

func wave_side_aimers_and_swarm() -> void:
	spawn_on_markers(enemy_aimer_scene, [0, 7])
	await _wait(0.6)
	if not is_running:
		return
	await wave_left_kamikaze_swarm()
	await _wait(0.6)
	if not is_running:
		return
	await wave_right_kamikaze_swarm()

func wave_full_front_swarm() -> void:
	spawn_on_markers(enemy_scene, [0, 1, 2, 3, 4, 5, 6, 7])
	await _wait(1.0)
	if not is_running:
		return
	spawn_on_markers(enemy_2_scene, [0, 1, 2, 5, 6, 7])
	await _wait(1.0)
	if not is_running:
		return
	spawn_on_markers(enemy_aimer_scene, [1, 3, 4, 6])

func wave_kamikaze_row() -> void:
	for i in range(markers.size()):
		if not is_running:
			return
		spawn_enemy(enemy_kamikaze_scene, i)

func wave_bullet_hell_wall() -> void:
	for burst in range(3):
		if not is_running:
			return
		spawn_on_markers(enemy_scene, [0, 1, 2, 3, 4, 5, 6, 7])
		await _wait(0.45)
		if not is_running:
			return
		spawn_on_markers(enemy_2_scene, [1, 3, 4, 6])
		await _wait(0.65)

func wave_crossfire_swarm() -> void:
	var left_to_right := [0, 1, 2, 3, 4, 5, 6, 7]
	var right_to_left := [7, 6, 5, 4, 3, 2, 1, 0]
	for i in range(markers.size()):
		if not is_running:
			return
		spawn_enemy(enemy_kamikaze_scene, left_to_right[i])
		spawn_enemy(enemy_scene, right_to_left[i])
		await _wait(0.14)
	await _wait(0.5)
	if not is_running:
		return
	spawn_on_markers(enemy_aimer_scene, [0, 2, 5, 7])

func wave_endgame_apocalypse() -> void:
	spawn_enemy(enemy_pinata_scene, 4)
	for i in range(5):
		if not is_running:
			return
		await wave_alternating_side_swarm()
		spawn_on_markers(enemy_2_scene, [0, 3, 4, 7])
		await _wait(0.55)
		if not is_running:
			return
		spawn_on_markers(enemy_aimer_scene, [1, 6])
		await _wait(0.55)
		
func wave_bosswave() -> void:
	spawn_enemy(enemy_boss_scene, 4)
	await _wait(0.55)
	while true:
		spawn_on_markers(enemy_kamikaze_scene, [0,1,2,3,4,5,6,7])
		if randi_range(1, 4) == 4:
			print("powerup!")
			var instance = powerup_scene.instantiate()
			get_tree().root.add_child(instance)
			var rand_marker := randi_range(0, 7)
			instance.position = markers[rand_marker].global_position
		await _wait(7)

func start_campaign() -> void:
	is_running = true


	#await _wait(1.0)
	#if not is_running:
		#return
	#wave_intro_duo()
#
	#await _wait(3.5)
	if not is_running:
		return
	wave_single_pinata()
#
	#await _wait(4.0)
	#if not is_running:
		#return
	#wave_enemy2_pair()
	#
	#await _wait(4.0)
	#if not is_running:
		#return
	#await wave_aimers_pair()
	#
	await _wait(3.5)
	if not is_running:
		return
	wave_single_pinata()
	
	
	
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(1.0)
	wave_scout_line()
	await _wait(4.0)
	if not is_running:
		return
	await wave_bosswave()


func stop_campaign() -> void:
	is_running = false

func _wait(seconds: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(seconds).timeout
