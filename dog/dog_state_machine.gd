class_name DogStateMachine extends Node

var states: Dictionary = {} # 改用字典存，方便按名字查找
var prev_state: DogState
var current_state: DogState

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED

func _process(_delta: float) -> void:
	change_state(current_state.process(_delta))

func _physics_process(_delta: float) -> void:
	change_state(current_state.physics(_delta))

func initialize(_dog: Dog) -> void:
	states.clear()
	for c in get_children():
		if c is DogState:
			# 用类名（例如 "DogStateIdle"）作为键
			states[c.get_script().get_global_name()] = c 
			c.dog = _dog
			c.state_machine = self
			c.init()
			
	if states.size() > 0:
		# 默认进入第一个状态（通常是 Idle）
		change_state(states.values()[0])
		process_mode = Node.PROCESS_MODE_INHERIT

# 增加一个按名字切换的快捷方法
func transition_to(state_name: String) -> void:
	if states.has(state_name):
		change_state(states[state_name])
	else:
		push_warning("状态不存在: " + state_name)

func change_state(new_state: DogState) -> void:
	if new_state == null || new_state == current_state:
		return
	if current_state:
		current_state.exit()
	prev_state = current_state
	current_state = new_state
	current_state.enter()
