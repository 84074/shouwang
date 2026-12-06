extends Control
@onready var pause_button: Button = $PauseButton

func _ready() -> void:
	pause_button.pressed.connect(_on_pause_button_pressed)
	
func _on_pause_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main/start/start_menu.tscn")
