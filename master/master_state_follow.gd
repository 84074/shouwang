class_name MasterStateFollow extends MasterState

@export var anim_name: String = "run"
@export var follow_speed: float = 80.0
@export var stop_distance: float = 30.0
@export var search_duration: float = 0.5

var _search_timer: float = 0.0

func enter() -> void:
	_search_timer = 0.0
	master.update_animation(anim_name)

func physics(_delta: float) -> MasterState:
	var target_pos = master.follow_position
	var distance_to_target = master.global_position.distance_to(target_pos)
	
	if distance_to_target <= stop_distance:
		master.velocity = Vector2.ZERO
		_search_timer += _delta
		
		# 到达目标点找了一小会儿没找到，切回 Idle
		if _search_timer >= search_duration:
			return master.state_machine.get_node("MasterStateIdle")
		return null
		
	master.nav_agent.target_position = target_pos
	var next_path_position = master.nav_agent.get_next_path_position()
	var direction = (next_path_position - master.global_position).normalized()
	
	if direction != Vector2.ZERO:
		master.velocity = direction * follow_speed
		
	return null
