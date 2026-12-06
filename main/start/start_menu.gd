extends Control

@onready var start_button: Button = $VBoxContainer/StartButton
@onready var exit_button: Button = $VBoxContainer/ExitButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_button_pressed)
	exit_button.pressed.connect(_on_exit_button_pressed) # 👈 绑定退出信号

func _on_start_button_pressed() -> void:
	SceneTransition.change_scene("res://main/tutorial/tutorial.tscn")

# 👇 退出游戏逻辑
func _on_exit_button_pressed() -> void:
	# 防手滑确认弹窗（可选，如果你希望直接退出，直接写 get_tree().quit() 即可）
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = "确定要退出游戏吗？"
	dialog.confirmed.connect(func(): get_tree().quit())
	add_child(dialog)
	dialog.popup_centered()
