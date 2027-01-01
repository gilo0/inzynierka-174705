extends CanvasLayer

signal resume_requested
signal main_menu_requested

@onready var resume_button: Button = $Panel/Resume
@onready var main_menu_button: Button = $Panel/MainMenu

func _ready() -> void:
	visible = false
	resume_button.pressed.connect(func() -> void:
		resume_requested.emit()
	)
	main_menu_button.pressed.connect(func() -> void:
		main_menu_requested.emit()
	)
