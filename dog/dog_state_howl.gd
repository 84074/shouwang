class_name DogStateHowl extends DogState

func enter() -> void:
	dog.velocity = Vector2.ZERO
	dog.update_animation("howl", false) 
	
	DogSignals.howl(dog.global_position)
	SceneTransition.dog_barked()
	
	if not dog.animation_player.animation_finished.is_connected(_on_anim_finished):
		dog.animation_player.animation_finished.connect(_on_anim_finished)

func exit() -> void:
	if dog.animation_player.animation_finished.is_connected(_on_anim_finished):
		dog.animation_player.animation_finished.disconnect(_on_anim_finished)

func process(_delta: float) -> DogState:
	return null

func _on_anim_finished(anim_name: String) -> void:
	if anim_name == "howl":
		dog.state_machine.change_state(dog.state_machine.get_node("DogStateIdle"))
