class_name DogStateRun extends DogState

func enter() -> void:
	dog.update_animation("run")

func physics(_delta: float) -> DogState:
	# 没有输入了，切回待机
	if dog.move_input == Vector2.ZERO:
		return dog.state_machine.get_node("DogStateIdle")
	
	# 设置速度
	dog.velocity = dog.move_input * dog.run_speed
	
	# 尝试更新朝向并刷新动画（如果方向变了，重新播放对应方向的动画）
	if dog.set_direction():
		dog.update_animation("run")
	
	return null
