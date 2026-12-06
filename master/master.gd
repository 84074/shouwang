class_name Master extends CharacterBody2D

signal direction_changed(new_direction: Vector2)

const DIR_4: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
var cardinal_direction : Vector2 = Vector2.DOWN   # 基准朝向：默认向下

var is_in_bark_area: bool = false
var is_in_howl_area: bool = false

var away_position: Vector2 = Vector2.ZERO
var is_following: bool = false
var follow_position: Vector2 = Vector2.ZERO

@export var walk_speed: float = 40.0
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: MasterStateMachine = $MasterStateMachine
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var vision_area: Area2D = $VisionArea


func _ready() -> void:
	###动画
	state_machine.initialize(self)
	DogSignals.barked.connect(_on_barked)
	DogSignals.howled.connect(_on_howled)
	DogSignals.master_in_bark_area.connect(_on_master_in_bark_area)
	DogSignals.master_in_howl_area.connect(_on_master_in_howl_area)
	vision_area.target_entered.connect(_on_vision_target_entered)

func _physics_process(_delta: float) -> void:
	# 1. 获取当前速度方向
	var current_dir := velocity.normalized()
	
	# 2. 如果正在移动，更新 cardinal_direction
	if current_dir != Vector2.ZERO:
		# 找一个最接近当前移动方向的 4 向方向
		var direction_id: int = int(round(current_dir + cardinal_direction * 0.1).angle() / TAU * DIR_4.size())
		var new_dir = DIR_4[direction_id]
		
		# 如果方向变了，更新朝向并重播当前动画
		if new_dir != cardinal_direction:
			cardinal_direction = new_dir
			
			# 根据基准方向左右翻转
			if cardinal_direction == Vector2.LEFT:
				sprite_2d.flip_h = true
			elif cardinal_direction == Vector2.RIGHT:
				sprite_2d.flip_h = false
			
			direction_changed.emit(cardinal_direction)
			
			# 如果当前状态不是静止，重新调用状态机刷新动画
			# 假设你当前播放的动画名去掉了 _down / _side 后缀，可以重新获取
			if state_machine.current_state:
				var current_state_name = state_machine.current_state.anim_name
				if current_state_name:
					update_animation(current_state_name)

	move_and_slide()

func update_animation(state: String) -> void:
	var anim_name = state + "_" + _get_anim_direction()
	if animation_player.current_animation != anim_name:
		animation_player.play(anim_name)

func _get_anim_direction() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"
	elif cardinal_direction == Vector2.UP:
		return "up"
	else:
		return "side"
	
func trigger_random_state() -> void:
	# 权重设计：idle 和 walk 最常见，run 偶尔，bark 最少
	var states := ["MasterStateWalk",  "MasterStateIdle"]
	var picked = states.pick_random()
	change_state_by_name(picked)	

func change_state_by_name(state_name: String) -> void:
	var target_state: MasterState = null
	for s in state_machine.states:
		# 通过类名或节点名匹配状态
		if s.name.to_lower() == state_name.to_lower() or s.get_script().get_global_name().to_lower().contains(state_name.to_lower()):
			target_state = s
			break
			
	if target_state:
		state_machine.change_state(target_state)
	else:
		push_warning("找不到状态: " + state_name)

func _on_barked(pos: Vector2) -> void:
	if is_in_bark_area:
		follow_position = pos
		# 狗叫绝对优先：哪怕在 Away 逃跑，也要强制切回 Follow 状态
		if state_machine.current_state.name != "MasterStateFollow":
			change_state_by_name("MasterStateFollow")

func _on_howled(pos: Vector2) -> void:
	if is_in_howl_area:
		away_position = pos
		# 狗嚎优先：听到嚎叫，打断包括 Follow 在内的所有状态，强制切去 Away
		if state_machine.current_state.name != "MasterStateAway":
			change_state_by_name("MasterStateAway")

func _on_master_in_bark_area(is_in: bool) -> void:
	is_in_bark_area = is_in
	
func _on_master_in_howl_area(is_in: bool) -> void:
	is_in_howl_area = is_in

func _on_vision_target_entered(target: Node2D) -> void:
	# 看到人（或狗）了，触发逃离
	# 先把危险源坐标存在 Master 本体上
	away_position = target.global_position
	
	# 然后调用状态切换，Away 脚本的 enter() 会自动去读 master.away_position
	change_state_by_name("MasterStateAway")

# 给 Follow 状态提供一个手动解锁的接口
func stop_following() -> void:
	is_following = false
