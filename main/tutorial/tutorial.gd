extends Control

@onready var steps: Array[Control] = [$Step1, $Step2, $Step3, $Step4, $Step5, $Step6]
@onready var continue_button: Button = $ContinueButton
@onready var front_step_button: Button = $FrontStepButton
@onready var start_button: Button = $StartButton

var current_step: int = 0
var is_transitioning: bool = false  # 防止过渡中连点
const FADE_TIME: float = 0.25

func _ready() -> void:
	continue_button.focus_mode = Control.FOCUS_NONE
	front_step_button.focus_mode = Control.FOCUS_NONE
	start_button.focus_mode = Control.FOCUS_NONE
	
	for step in steps:
		step.visible = false
		step.modulate.a = 0.0
	start_button.visible = false
	start_button.modulate.a = 0.0

	steps[current_step].visible = true
	steps[current_step].modulate.a = 1.0
	_update_buttons()

	# === 连信号 ===
	continue_button.pressed.connect(_on_continue_button_pressed)
	front_step_button.pressed.connect(_on_front_step_button_pressed)
	start_button.pressed.connect(_on_start_button_pressed)


func _on_continue_button_pressed() -> void:
	if is_transitioning:
		return
	if current_step < steps.size() - 1:
		await _fade_to_step(current_step + 1)
	else:
		# 最后一步再点继续：显示 StartButton
		await _show_start_button()

func _on_front_step_button_pressed() -> void:
	if is_transitioning:
		return
	if current_step > 0:
		await _fade_to_step(current_step - 1)

# === 淡出当前步、淡入目标步 ===
func _fade_to_step(target: int) -> void:
	is_transitioning = true
	_set_buttons_disabled(true)

	var old_step := steps[current_step]
	var new_step := steps[target]

	# 旧步淡出
	var t1 := create_tween()
	t1.tween_property(old_step, "modulate:a", 0.0, FADE_TIME)
	await t1.finished
	old_step.visible = false

	# 新步淡入
	new_step.visible = true
	new_step.modulate.a = 0.0
	var t2 := create_tween()
	t2.tween_property(new_step, "modulate:a", 1.0, FADE_TIME)
	await t2.finished

	current_step = target

	# === 新增：从最后一步回退时，隐藏 StartButton、恢复 Continue ===
	if start_button.visible:
		var t3 := create_tween()
		t3.tween_property(start_button, "modulate:a", 0.0, FADE_TIME)
		await t3.finished
		start_button.visible = false

	continue_button.visible = true  # 回来时恢复“继续”按钮

	is_transitioning = false
	_set_buttons_disabled(false)
	_update_buttons()

# === 最后一步后淡入 StartButton ===
func _show_start_button() -> void:
	is_transitioning = true
	_set_buttons_disabled(true)

	start_button.visible = true
	start_button.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(start_button, "modulate:a", 1.0, FADE_TIME)
	await t.finished

	# 可选：隐藏继续/上一步按钮，避免干扰
	continue_button.visible = false
	#front_step_button.visible = false

	is_transitioning = false
	_set_buttons_disabled(false)

func _update_buttons() -> void:
	front_step_button.disabled = (current_step == 0)
	continue_button.disabled = false


func _set_buttons_disabled(v: bool) -> void:
	continue_button.disabled = v
	front_step_button.disabled = v
	start_button.disabled = v

# === 留空给你自己写 ===
func _on_start_button_pressed() -> void:
	# 防止重复点击
	start_button.disabled = true
	SceneTransition.change_scene("res://main/level02/level02.tscn")
