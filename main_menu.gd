extends Node2D

@onready var name_input: LineEdit = $GrajWindow/PlayerName
@onready var options_button: TextureButton = $Buttons/Opcje

func _ready() -> void:
	options_button.pressed.connect(_on_opcje_pressed)

func _on_wyjscie_pressed() -> void:
	get_tree().quit()


func _on_rozpocznij_gre_pressed() -> void:
	var entered := name_input.text.strip_edges()
	GameData.player_name = entered if entered != "" else "Gracz"
	get_tree().change_scene_to_file("res://World/world.tscn")



func _on_opcje_pressed() -> void:
	print("KLIK")
	get_tree().change_scene_to_file("res://options.tscn")
