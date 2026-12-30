extends Node2D

@onready var music_toggle: CheckBox = $OptionsWindow/MusicToggle
@onready var sfx_toggle: CheckBox = $OptionsWindow/SFXToggle

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	music_toggle.button_pressed = GameData.music_enabled
	sfx_toggle.button_pressed = GameData.sfx_enabled

	music_toggle.toggled.connect(_on_music_toggled)
	sfx_toggle.toggled.connect(_on_sfx_toggled)

func _on_music_toggled(toggled_on: bool) -> void:
	GameData.set_music_enabled(toggled_on)

func _on_sfx_toggled(toggled_on: bool) -> void:
	GameData.set_sfx_enabled(toggled_on)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_wyjscie_pressed() -> void:
	get_tree().quit()


func _on_graj_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
