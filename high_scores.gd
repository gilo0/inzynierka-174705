extends Node2D

@onready var options_button: TextureButton = $Buttons/Opcje
@onready var highscores_label: RichTextLabel = $HighscoreWindow/HighScoreContainer/HighScores

func _ready() -> void:
#	options_button.pressed.connect(_on_opcje_pressed)
	highscores_label.bbcode_enabled = true
	_refresh_highscores()

func _refresh_highscores() -> void:
	if HighScoreManager == null or HighScoreManager.entries.is_empty():
		highscores_label.text = "[center][font_size=26]Brak zapisanych wyników.[/font_size][/center]"
		return

	var bbcode := "[table=3]"
	bbcode += "[cell][b]#   [/b][/cell][cell][b]Gracz           [/b][/cell][cell][right][b]   Wynik[/b][/right][/cell]"

	for i in range(HighScoreManager.entries.size()):
		var entry := HighScoreManager.entries[i]
		var rank := i + 1
		var player_name := str(entry.get("name", "Anonim")).replace("[", "[lb]")
		var score := int(entry.get("score", 0))

		bbcode += "[cell]%d.   [/cell]" % rank
		bbcode += "[cell]%s   [/cell]" % player_name
		bbcode += "[cell][right]   %d[/right][/cell]" % score

	bbcode += "[/table]"
	highscores_label.text = bbcode

func _on_wyjscie_pressed() -> void:
	get_tree().quit()

func _on_opcje_pressed() -> void:
	print("KLIK")
	get_tree().change_scene_to_file("res://options.tscn")


func _on_graj_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
