class_name EnemyStateChase extends EnemyState

@export var anim_name: String = "run"
@export var follow_speed: float = 80.0
@export var stop_distance: float = 100.0
var chase_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	DogSignals.howled.connect(_on_howled_position)
	
func _on_howled_position(pos: Vector2) -> void:
	if enemy.is_in_bark_area and not enemy.is_master_in_vision:
		chase_position = pos
		
func enter() -> void:
	# 加速动画播放
	enemy.update_animation(anim_name)
	
func physics(_delta: float) -> EnemyState:
	if enemy.master_in_vision != null:
		chase_position = enemy.master_in_vision.global_position
	elif enemy.dog_in_vision != null:
		chase_position = enemy.dog_in_vision.global_position
	
	
	# 2. 检查是否到达目标点（使用导航代理的剩余距离，更准确）
	var distance_to_dog = enemy.global_position.distance_to(chase_position)
	if distance_to_dog <= stop_distance:
		enemy.velocity = Vector2.ZERO
		print("arrive")
		return enemy.state_machine.get_node("EnemyStateIdle") # 到达了就切回待机
		
	# 3. 告诉导航代理目标位置
	enemy.nav_agent.target_position = chase_position
	
	# 4. 获取下一步该走的位置
	var next_path_position = enemy.nav_agent.get_next_path_position()
	
	# 5. 计算方向并移动
	var direction = (next_path_position - enemy.global_position).normalized()
	
	# 防止 direction 为 0 导致速度停住
	if direction != Vector2.ZERO:
		enemy.velocity = direction * follow_speed
		

	return null
	
