class_name DogStateBark extends DogState

func enter() -> void:
	dog.velocity = Vector2.ZERO
	# 播放不带方向的 bark 动画
	dog.update_animation("bark", false) 
	# 如果你的 bark 音效不是在动画里播放的，可以在这里调用 dog.bark()
	DogSignals.bark(dog.global_position)
	
	# 假设你的 bark 动画播放完后会发出 finished 信号
	if not dog.animation_player.animation_finished.is_connected(_on_anim_finished):
		dog.animation_player.animation_finished.connect(_on_anim_finished)

func exit() -> void:
	if dog.animation_player.animation_finished.is_connected(_on_anim_finished):
		dog.animation_player.animation_finished.disconnect(_on_anim_finished)

func process(_delta: float) -> DogState:
	return null

# 动画播放完后自动回到 Idle 状态
func _on_anim_finished(anim_name: String) -> void:
	if anim_name == "bark":
		dog.state_machine.change_state(dog.state_machine.get_node("DogStateIdle"))
