extends Node2D

@onready var name_input: LineEdit = $GrajWindow/PlayerName
@onready var options_button: TextureButton = $Buttons/Opcje
@onready var highscores_button: TextureButton = $Buttons/HalaSlawy

func _ready() -> void:
	options_button.pressed.connect(_on_opcje_pressed)
	highscores_button.pressed.connect(_on_hala_slawy_pressed)

func _on_wyjscie_pressed() -> void:
	get_tree().quit()


func _on_rozpocznij_gre_pressed() -> void:
	var entered := name_input.text.strip_edges()
	GameData.player_name = entered if entered != "" else "Anonim"
	get_tree().change_scene_to_file("res://World/world.tscn")



func _on_opcje_pressed() -> void:
	print("KLIK")
	get_tree().change_scene_to_file("res://options.tscn")


func _on_hala_slawy_pressed() -> void:
	get_tree().change_scene_to_file("res://high_scores.tscn")
