class_name Stats extends Node

signal died # 死亡信号

@export var hp : int = 3
var invulnerable : bool = false

func _take_damage(hit_box: HitBox):
	if invulnerable: return
	
	hp -= hit_box.damage
	print("玩家受伤！剩余 HP: ", hp)
	
	# 触发镜头震动
	CameraFeedback.shake_camera(0.5) 
	
	if hp <= 0:
		died.emit() # 广播死亡
