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
@onready var pause_layer: CanvasLayer = $PauseLayer

var _is_game_over := false
var _score_recorded := false

func _ready() -> void:
	get_tree().paused = false

	if pause_layer != null:
		pause_layer.visible = false
		if pause_layer.has_signal("resume_requested"):
			pause_layer.resume_requested.connect(_on_resume_requested)
		if pause_layer.has_signal("main_menu_requested"):
			pause_layer.main_menu_requested.connect(_on_main_menu_requested)
			
	if player != null:
		player.game_over.connect(_on_player_game_over)
	player_name_label.text = GameData.player_name
	if score_label != null:
		score_label.text = str(GameData.score)
	GameData.score_changed.connect(_on_score_changed)

	spawn_manager.setup(markers, get_tree().current_scene)
	spawn_manager.start_campaign()

func _unhandled_input(event: InputEvent) -> void:
	if _is_game_over:
		return
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	set_paused(not get_tree().paused)

func set_paused(paused: bool) -> void:
	get_tree().paused = paused
	if pause_layer != null:
		pause_layer.visible = paused

func _on_resume_requested() -> void:
	set_paused(false)

func _on_main_menu_requested() -> void:
	get_tree().paused = false
	if spawn_manager != null:
		spawn_manager.stop_campaign()
	GameData.score = 0
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _exit_tree() -> void:
	get_tree().paused = false	
	if spawn_manager != null:
		spawn_manager.stop_campaign()

func _on_score_changed(new_score: int) -> void:
	if not _score_recorded:
		_score_recorded = true
		if HighScoreManager != null:
			HighScoreManager.add_score(GameData.player_name, GameData.score)
	if score_label != null:
		score_label.text = str(new_score)
		
func _on_player_game_over() -> void:
	_is_game_over = true
	get_tree().paused = false
	if pause_layer != null:
		pause_layer.visible = false
	if spawn_manager != null:
		spawn_manager.stop_campaign()
	if game_over_layer != null:
		game_over_layer.show_game_over(GameData.score)
	if HighScoreManager != null:
		HighScoreManager.add_score(GameData.player_name, GameData.score)
