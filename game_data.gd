extends Node

var player_name: String = "Anonim"
signal score_changed(new_score: int)
var score: int = 0
var music_enabled: bool = true
var sfx_enabled: bool = true

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	var bus_idx := AudioServer.get_bus_index("Music")
	if bus_idx != -1:
		AudioServer.set_bus_mute(bus_idx, not enabled)

func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	var bus_idx := AudioServer.get_bus_index("SFX")
	if bus_idx != -1:
		AudioServer.set_bus_mute(bus_idx, not enabled)

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func reset_score() -> void:
	score = 0
	score_changed.emit(score)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
