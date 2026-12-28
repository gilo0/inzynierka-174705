extends Node2D

var enemy = load("res://World/Enemies/enemy.tscn")
var enemy_2 = load("res://World/Enemies/enemy_2.tscn")
var enemy_pinata = load("res://World/Enemies/enemy_pinata.tscn")
@onready var markers: Array[Marker2D] = [
	$marker1, $marker2, $marker3, $marker4,
	$marker5, $marker6, $marker7, $marker8,
]
@onready var timer = $Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	for i in [3, 4, 5, 6]:
		spawn(enemy, markers[i - 1])
	await get_tree().create_timer(2.0).timeout
	spawn(enemy_pinata, markers[4])
	await get_tree().create_timer(3.0).timeout
	spawn(enemy_pinata, markers[4])
	await get_tree().create_timer(3.0).timeout
	spawn(enemy_pinata, markers[4])
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	await get_tree().create_timer(25.0).timeout
	spawn(enemy_pinata, markers.pick_random())
	
func spawn(enemytype, marker):
	var instance = enemytype.instantiate()
	instance.global_position = marker.global_position
	get_tree().current_scene.add_child(instance)
