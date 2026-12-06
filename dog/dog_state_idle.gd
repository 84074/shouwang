class_name DogStateIdle extends DogState

func enter() -> void:
	dog.velocity = Vector2.ZERO
	dog.update_animation("idle")

func physics(_delta: float) -> DogState:
	# 有输入就切换到行走
	if dog.move_input != Vector2.ZERO:
		return dog.state_machine.get_node("DogStateRun")
	return null
