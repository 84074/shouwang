class_name MasterStateAway extends MasterState

@export var anim_name: String = "run"
@export var away_speed: float = 100.0
@export var safe_distance: float = 1000.0

# ❌ 删掉这行，不再在这里定义：var away_position: Vector2 = Vector2.ZERO
var escape_target: Vector2 = Vector2.ZERO
var _stuck_timer: float = 0.0
const STUCK_THRESHOLD: float = 0.5

func enter() -> void:
	master.update_animation(anim_name)
	_stuck_timer = 0.0
	# 注意这里用的是 master.away_position
	escape_target = _calculate_escape_target(0.0)

func _calculate_escape_target(angle_offset: float) -> Vector2:
	# 注意这里用的是 master.away_position
	var current_distance = master.global_position.distance_to(master.away_position)
	
	if current_distance >= safe_distance:
		return master.global_position
		
	# 注意这里用的是 master.away_position
	var escape_dir = (master.global_position - master.away_position).normalized()
	if escape_dir == Vector2.ZERO:
		escape_dir = Vector2.RIGHT.rotated(randf_range(0, TAU))
		
	escape_dir = escape_dir.rotated(angle_offset)
	# 注意这里用的是 master.away_position
	var target_pos = master.away_position + escape_dir * safe_distance
	
	var map_rid = master.nav_agent.get_navigation_map()
	return NavigationServer2D.map_get_closest_point(map_rid, target_pos)
	
func physics(_delta: float) -> MasterState:
	print("Away 状态正在执行，目标点：", escape_target, " 当前速度：", master.velocity)
	# ...
	# 注意这里用的是 master.away_position
	var distance_to_sound = master.global_position.distance_to(master.away_position)
	
	if distance_to_sound >= safe_distance - 10.0:
		master.velocity = Vector2.ZERO
		return master.state_machine.get_node("MasterStateIdle")
		
	# ... 后面保持不变 ...
		
	var distance_to_target = master.global_position.distance_to(escape_target)
	if distance_to_target < 30.0:
		master.velocity = Vector2.ZERO
		return master.state_machine.get_node("MasterStateIdle")

	# 导航移动
	master.nav_agent.target_position = escape_target
	var next_path_position = master.nav_agent.get_next_path_position()
	var direction = (next_path_position - master.global_position).normalized()
	
	if direction != Vector2.ZERO:
		master.velocity = direction * away_speed
	else:
		master.velocity = Vector2.ZERO

	# 卡墙检测
	if master.velocity != Vector2.ZERO and master.get_real_velocity().length() < away_speed * 0.1:
		_stuck_timer += _delta
		if _stuck_timer > STUCK_THRESHOLD:
			var random_offset = randf_range(PI / 3.0, PI / 2.0) * (1 if randf() > 0.5 else -1)
			escape_target = _calculate_escape_target(random_offset)
			_stuck_timer = 0.0
	else:
		_stuck_timer = 0.0

	return null
