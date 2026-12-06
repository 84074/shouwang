class_name MasterStateWalk extends MasterState

@export var anim_name: String = "walk"
@export var state_animation_duration: float = 0.5
@export var state_cycle_min: int = 1
@export var state_cycle_max: int = 3

var _timer: float = 0.0
var _direction: Vector2

func enter() -> void:
	_timer = randi_range(state_cycle_min, state_cycle_max) * state_animation_duration
	_direction = _pick_direction()
	master.velocity = _direction * master.walk_speed
	master.update_animation(anim_name)

func _pick_direction() -> Vector2:
	if master.is_on_wall():
		var n: Vector2 = master.get_wall_normal()
		var best: Vector2 = Master.DIR_4[0]
		var best_dot: float = -INF
		for d in Master.DIR_4:
			var dv: Vector2 = d
			var dot: float = dv.dot(n)
			if dot > best_dot:
				best_dot = dot
				best = dv
		return best
	return Master.DIR_4[randi_range(0, 3)]

func process(_delta: float) -> MasterState:
	_timer -= _delta
	if _timer <= 0.0:
		master.trigger_random_state() # 时间到，随机切下一个状态
		return null
	return null

func physics(_delta: float) -> MasterState:
	if master.is_on_wall():
		master.trigger_random_state() # 撞墙，随机切下一个状态
		return null
	return null
