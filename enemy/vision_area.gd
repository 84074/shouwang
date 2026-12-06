extends Area2D

signal target_entered(target: Node2D)
signal target_exited(target: Node2D)

func _ready() -> void:
	_connect_signals()
	var p = get_parent()
	if p is Enemy:
		p.direction_changed.connect(_on_direction_change)
	
func _connect_signals() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Master or body is Dog:
		target_entered.emit(body) # 发出进入信号
		
	
func _on_body_exited(body: Node2D) -> void:
	if body is Master or body is Dog:
		target_exited.emit(body) # 发出离开信号
	
func _on_direction_change(new_direction : Vector2) -> void:
	rotation = new_direction.angle() 
