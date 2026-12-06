class_name EnemyStateIdle extends EnemyState

@export var anim_name: String = "idle"
@export var state_duration_min: float = 1.0
@export var state_duration_max: float = 3.0

var _timer: float = 0.0

func enter() -> void:
	enemy.velocity = Vector2.ZERO
	_timer = randf_range(state_duration_min, state_duration_max)
	enemy.update_animation(anim_name)

func process(_delta: float) -> EnemyState:
	_timer -= _delta
	if _timer <= 0.0:
		enemy.trigger_random_state()
	return null
