class_name HurtBox extends Area2D

var stats: Stats

func _ready() -> void:
	# 自动去父节点（玩家）找 Stats 组件
	stats = get_parent().get_node_or_null("Stats")

# 当敌人的 HitBox 扫过来时会调用这个
func take_damage(hit_box: HitBox) -> void:
	if stats:
		stats._take_damage(hit_box)
