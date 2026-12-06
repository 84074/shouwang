extends Area2D

signal target_entered(target: Node2D)
signal target_exited(target: Node2D)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# 如果你的 Enemy 发出了 direction_changed 信号，这里可以连上
	var p = get_parent()
	if p is Enemy:
		p.direction_changed.connect(_on_direction_change)
	
func _on_body_entered(body: Node2D) -> void:
	if body is Master or body is Dog:
		target_entered.emit(body)

func _on_body_exited(body: Node2D) -> void:
	if body is Master or body is Dog:
		target_exited.emit(body)
	
func _on_direction_change(new_direction : Vector2) -> void:
	# 根据角色方向旋转攻击范围
	rotation = new_direction.angle()
