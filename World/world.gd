extends Node2D

@onready var markers: Array[Marker2D] = [
	$marker1, $marker2, $marker3, $marker4,
	$marker5, $marker6, $marker7, $marker8,
]
@onready var spawn_manager: SpawnManager = $SpawnManager
@onready var player_name_label: Label = $"UI background/PlayerName"
@onready var score_label: Label = $"UI background/Score"
@onready var player: Player = $Player
@onready var game_over_layer: CanvasLayer = $GameOverLayer

func _ready() -> void:
	if player != null:
		player.game_over.connect(_on_player_game_over)
	player_name_label.text = GameData.player_name
	if score_label != null:
		score_label.text = str(GameData.score)
	GameData.score_changed.connect(_on_score_changed)

	spawn_manager.setup(markers, get_tree().current_scene)
	spawn_manager.start_campaign()

func _exit_tree() -> void:
	if spawn_manager != null:
		spawn_manager.stop_campaign()

func _on_score_changed(new_score: int) -> void:
	if score_label != null:
		score_label.text = str(new_score)
		
func _on_player_game_over() -> void:
	if spawn_manager != null:
		spawn_manager.stop_campaign()
	if game_over_layer != null:
		game_over_layer.show_game_over(GameData.score)
