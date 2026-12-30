extends CanvasLayer

@onready var score_label: Label = $Panel/ScoreLabel
@onready var restart_button: Button = $Panel/Restart
@onready var menu_button: Button = $Panel/MainMenu

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func show_game_over(final_score: int) -> void:
	if score_label != null:
		score_label.text = "Wynik: %d" % final_score
	visible = true
	get_tree().paused = true

func _on_restart_pressed() -> void:
	get_tree().paused = false
	GameData.score = 0
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	GameData.score = 0
	_cleanup_world_entities()
	get_tree().change_scene_to_file("res://main_menu.tscn")
	

func _cleanup_world_entities() -> void:
	for group_name in ["bullet", "enemy_bullet", "explosion", "powerup"]:
		for node in get_tree().get_nodes_in_group(group_name):
			if is_instance_valid(node):
				node.queue_free()
