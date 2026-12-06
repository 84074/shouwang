class_name MasterStateMachine extends Node

var states: Array[MasterState]
var prev_state: MasterState
var current_state: MasterState

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED

func _process(_delta: float) -> void:
	change_state(current_state.process(_delta))

func _physics_process(_delta: float) -> void:
	change_state(current_state.physics(_delta))

func initialize(_master: Master) -> void:
	states = []
	for c in get_children():
		if c is MasterState:
			states.append(c)

	for s in states:
		s.master = _master
		s.state_machine = self
		s.init()

	if states.size() > 0:
		change_state(states[0])
		process_mode = Node.PROCESS_MODE_INHERIT

func change_state(new_state: MasterState) -> void:
	if new_state == null || new_state == current_state:
		return
	if current_state:
		current_state.exit()
	prev_state = current_state
	current_state = new_state
	current_state.enter()

func get_state(state_name: String) -> MasterState:
	var search_key = state_name.to_lower().replace(" ", "")
	
	for s in states:
		# 1. 匹配节点名（比如节点叫 "MasterStateWalk"）
		if s.name.to_lower().replace(" ", "").contains(search_key):
			return s
			
		# 2. 匹配类名（比如脚本里写了 class_name MasterStateWalk）
		var script = s.get_script()
		if script:
			var c_name = script.get_global_name().to_lower().replace(" ", "")
			if c_name.contains(search_key):
				return s
				
	return null
