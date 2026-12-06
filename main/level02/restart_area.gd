class_name restartArea extends Area2D

# 记录当前在区域内的目标
var current_bodies: Array[Node2D] = []

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	# 只关心 Master 和 Dog
	if body is Master or body is Dog:
		if not current_bodies.has(body):
			current_bodies.append(body)
			
		# 如果集合里同时有了 Master 和 Dog，立刻跳转
		if _has_both():
			_go_to_retry()

func _on_body_exited(body: Node2D) -> void:
	# 离开时从集合里移除
	if current_bodies.has(body):
		current_bodies.remove_at(current_bodies.find(body))

# 检查是否同时包含主人和狗
func _has_both() -> bool:
	var has_master = false
	var has_dog = false
	for b in current_bodies:
		if b is Master: has_master = true
		if b is Dog: has_dog = true
	return has_master and has_dog

func _go_to_retry() -> void:
	# 防止重复触发（比如一帧内触发多次）
	set_deferred("monitoring", false)
	
	# 解除可能存在的暂停状态（很重要！）
	get_tree().paused = false
	
	# 切换场景
	get_tree().change_scene_to_file("res://main/retry/retry.tscn")
