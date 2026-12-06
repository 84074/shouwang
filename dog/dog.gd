class_name Dog extends CharacterBody2D

signal barked()

@export var bark_pitch_scale: float = 1.6
@export var howl_pitch_scale: float = 0.6 
@export var run_speed := 200.0
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: DogStateMachine = $DogStateMachine 
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

# === 引入四向朝向系统 ===
var cardinal_direction : Vector2 = Vector2.DOWN   # 基准朝向：默认向下
const DIR_4 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]

var move_input := Vector2.ZERO

# === 长按短按判定变量 ===
var is_charging: bool = false
var charge_time: float = 0.0
const THRESHOLD_TIME: float = 0.5 # 0.5秒为界限，超过算长按(howl)，少于算短按(bark)


@onready var stats: Stats = $Stats

func _ready() -> void:
	state_machine.initialize(self)
	# 初始翻转（如果是向右的贴图，且默认向下，无需翻转）
	sprite_2d.flip_h = (cardinal_direction == Vector2.LEFT)
	stats.died.connect(_on_died)
	
	
func _physics_process(_delta: float) -> void:
	move_input = Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	).normalized()
	
	move_and_slide()

# === 新增：鼠标输入监听 ===
func _unhandled_input(event: InputEvent) -> void:
	# 鼠标左键按下
	if event.is_action_pressed("space") and not is_charging:
		is_charging = true
		charge_time = 0.0
		# 按下时立刻停止移动（视你的游戏设计而定，通常发声时不能动）
		velocity = Vector2.ZERO 
		
	# 鼠标左键松开
	elif event.is_action_released("space") and is_charging:
		is_charging = false
		_trigger_bark_or_howl()

# === 新增：计时逻辑（在物理帧或普通帧中计算） ===
func _process(delta: float) -> void:
	if is_charging:
		charge_time += delta

# === 新增：判定并切换状态 ===
func _trigger_bark_or_howl() -> void:
	if charge_time < THRESHOLD_TIME:
		# 短按 -> 切换至 Bark 状态
		state_machine.change_state(state_machine.get_node("DogStateBark"))
	else:
		# 长按 -> 切换至 Howl 状态
		state_machine.change_state(state_machine.get_node("DogStateHowl"))
	
	# 重置计时器
	charge_time = 0.0


# === 计算朝向（完全参考 Player 的逻辑） ===
func set_direction() -> bool:
	if move_input == Vector2.ZERO:
		return false
	
	var direction_id:int = int(round(move_input + cardinal_direction * 0.1).angle() / TAU * DIR_4.size())
	var new_dir = DIR_4[direction_id]
	
	if new_dir == cardinal_direction:
		return false
		
	cardinal_direction = new_dir
	# 只有在左右移动时翻转贴图
	if cardinal_direction == Vector2.LEFT:
		sprite_2d.flip_h = false
	elif cardinal_direction == Vector2.RIGHT:
		sprite_2d.flip_h = true
		
	return true

# === 动画更新（拼接方向后缀） ===
func update_animation(action_name: String, has_directional: bool = true) -> void:
	var anim_name = action_name
	
	# 如果需要方向，先尝试拼接带方向的动画名
	if has_directional:
		var dir_suffix = _get_anim_direction()
		var test_anim = action_name + "_" + dir_suffix
		
		# 关键：检查 AnimationPlayer 里到底有没有这个动画
		if animation_player.has_animation(test_anim):
			anim_name = test_anim

	# 播放最终确定的动画
	if animation_player.current_animation != anim_name and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func _get_anim_direction() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"
	elif cardinal_direction == Vector2.UP:
		return "up"
	else:
		return "side"

func _on_died() -> void:
	print("我死了！")
	# 调用之前写的结算界面函数
	#show_game_over_screen("你被抓住了！")

	
