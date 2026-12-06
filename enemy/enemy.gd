class_name Enemy extends CharacterBody2D

signal direction_changed(new_direction: Vector2)

const DIR_4: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
var cardinal_direction : Vector2 = Vector2.DOWN   # 基准朝向：默认向下

var is_in_bark_area: bool = false
var is_in_howl_area: bool = false

var last_master_pos: Vector2 = Vector2.ZERO # 记录主人最后出现的位置
var last_dog_pos: Vector2 = Vector2.ZERO # 记录主人最后出现的位置
var master_in_vision: Node2D = null              # 主人是否在视野内
var dog_in_vision: Node2D = null

@export var walk_speed: float = 40.0
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var state_machine: EnemyStateMachine = $EnemyStateMachine
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var vision_area: Area2D = $VisionArea 
@onready var attack_area: Area2D = %AttackArea
var attack_target: Node2D = null # 当前进入攻击范围的目标
var in_attack_range: bool = false



func _ready() -> void:
	###动画
	state_machine.initialize(self)
	DogSignals.howled.connect(_on_howled)
	DogSignals.enemy_in_howl_area.connect(_on_enemy_in_howl_area)
	vision_area.target_entered.connect(_on_vision_target_entered)
	vision_area.target_exited.connect(_on_vision_target_exited)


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
	var states := ["EnemyStateWalk",  "EnemyStateIdle", "EnemyStateWalk"]
	var picked = states.pick_random()
	change_state_by_name(picked)	

func change_state_by_name(state_name: String) -> void:
	var target_state: EnemyState = null
	for s in state_machine.states:
		# 通过类名或节点名匹配状态
		if s.name.to_lower() == state_name.to_lower() or s.get_script().get_global_name().to_lower().contains(state_name.to_lower()):
			target_state = s
			break
			
	if target_state:
		state_machine.change_state(target_state)
	else:
		push_warning("找不到状态: " + state_name)


func _on_howled(pos: Vector2) -> void:
	if is_in_howl_area:
		change_state_by_name("chase")
	pass

	
func _on_enemy_in_howl_area(is_in: bool) -> void:
	is_in_howl_area = is_in
	
func _on_vision_target_entered(target: Node2D) -> void:
	if target is Master:
		master_in_vision = target
		# 如果在视野内，并且当前没有在逃跑，就可以切换到 Chase (追逐) 或警戒状态
		change_state_by_name("EnemyStateChase")
	if target is Dog:
		dog_in_vision = target
		change_state_by_name("EnemyStateChase")


func _on_vision_target_exited(target: Node2D) -> void:
	if target is Master:
		master_in_vision = null
		last_master_pos = target.global_position
		# 如果在视野内，并且当前没有在逃跑，就可以切换到 Chase (追逐) 或警戒状态
		state_machine.get_state("EnemyStateChase").chase_position = last_master_pos
	if target is Dog:
		dog_in_vision = null
		last_dog_pos = target.global_position
		# 既然离开了视野，狗应该去他最后消失的地方找找
		state_machine.get_state("EnemyStateChase").chase_position = last_dog_pos

# === 新增：攻击范围信号处理 ===
func _on_attack_target_entered(target: Node2D) -> void:
	if target is Master:
		attack_target = target
		in_attack_range = true
		# 优先攻击主人：如果主人进来了，立刻打断当前状态去攻击
		if state_machine.current_state.name != "EnemyStateAttack":
			change_state_by_name("EnemyStateAttack")
	elif target is Dog:
		# 只有当没有主人在范围内时，才把狗作为目标
		if attack_target == null:
			attack_target = target
			in_attack_range = true
			if state_machine.current_state.name != "EnemyStateAttack":
				change_state_by_name("EnemyStateAttack")

func _on_attack_target_exited(target: Node2D) -> void:
	if target == attack_target:
		attack_target = null
		in_attack_range = false
		# 如果目标离开了攻击范围，切回追逐状态
		if state_machine.current_state.name == "EnemyStateAttack":
			change_state_by_name("EnemyStateChase")
