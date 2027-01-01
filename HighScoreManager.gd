extends Node

const SAVE_PATH := "user://highscores.json"
const MAX_ENTRIES := 10

var entries: Array[Dictionary] = []

func _ready() -> void:
	load_scores()

func add_score(player_name: String, score: int) -> void:
	if score <= 0:
		return

	_sort_and_trim()

	if entries.size() >= MAX_ENTRIES:
		var lowest_score := int(entries[-1].get("score", 0))
		if score <= lowest_score:
			return

	var clean_name := player_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "Anonim"

	entries.append({
		"name": clean_name,
		"score": score
	})

	_sort_and_trim()
	save_scores()

func _sort_and_trim() -> void:
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)

func save_scores() -> void:
	_sort_and_trim()
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Nie udało się otworzyć pliku do zapisu: " + SAVE_PATH)
		return
	file.store_string(JSON.stringify(entries, "\t"))
	file.close()

func load_scores() -> void:
	entries.clear()
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if parsed is Array:
		for item in parsed:
			if item is Dictionary:
				entries.append({
					"name": str(item.get("name", "PILOT")),
					"score": int(item.get("score", 0))
				})
		_sort_and_trim()
