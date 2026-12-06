class_name HitBox extends Area2D

signal did_damage

@export var damage:int = 1

func _ready() -> void:
	# 只监听 area_entered 信号
	area_entered.connect(_on_area_entered)
	
	# 如果你不需要攻击框跟着敌人旋转，下面这两行可以删掉
	var p = get_parent()
	if p is Enemy:
		p.direction_changed.connect(_on_direction_change)

func _on_direction_change(new_direction : Vector2) -> void:
	rotation = new_direction.angle() 

func _on_area_entered(area: Area2D):
	# 如果碰到了受击框（HurtBox）
	if area is HurtBox:
		did_damage.emit()
		# 把伤害打给受击框
		area.take_damage(self)
