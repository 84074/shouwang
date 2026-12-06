extends Node
signal barked(pos: Vector2)
signal howled(pos: Vector2)

signal master_in_bark_area(is_in_area: bool)
signal master_in_howl_area(is_in_area: bool)
signal enemy_in_bark_area(is_in_area: bool)
signal enemy_in_howl_area(is_in_area: bool)

func set_master_in_bark_area(is_in_area: bool) -> void:
	master_in_bark_area.emit(is_in_area)
	enemy_in_bark_area.emit(is_in_area)
	pass

func set_master_in_howl_area(is_in_area: bool) -> void:
	master_in_howl_area.emit(is_in_area)
	pass

func set_enemy_in_howl_area(is_in_area: bool) -> void:
	enemy_in_howl_area.emit(is_in_area)
	pass


func bark(pos: Vector2) -> void:
	barked.emit(pos)
	pass
	
func howl(pos: Vector2) -> void:
	howled.emit(pos)
	pass
