extends Control

@onready var restart_button: Button = $VBoxContainer/RestartButton
@onready var back_button: Button = $VBoxContainer/BackButton

# 在这里填入你要跳转的场景路径
const RESTART_SCENE_PATH :String = "res://main/level02/level02.tscn"
const BACK_SCENE_PATH := "res://main/start/start_menu.tscn"

func _ready() -> void:
	# 连接按钮信号
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)
	if back_button:
		back_button.pressed.connect(_on_back_pressed)

func _on_restart_pressed() -> void:
	if RESTART_SCENE_PATH.is_empty():
		push_warning("没有设置重开场景路径！")
		return
	
	# 切换场景
	get_tree().change_scene_to_file(RESTART_SCENE_PATH)

func _on_back_pressed() -> void:
	if BACK_SCENE_PATH.is_empty():
		push_warning("没有设置返回场景路径！")
		return
		
	# 切换场景
	get_tree().change_scene_to_file(BACK_SCENE_PATH)

func show_retry() -> void:
	show()
