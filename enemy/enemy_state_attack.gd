class_name EnemyStateAttack extends EnemyState

@export var anim_name: String = "attack"
@export var attack_lunge_speed: float = 150.0 
@export var lunge_duration: float = 0.2 
@export var attack_cooldown: float = 0.5 # 攻击间隔

var _attack_timer: float = 0.0
var _is_attacking: bool = false
var _cooldown_timer: float = 0.0
var _can_attack: bool = true

func enter() -> void:
	enemy.velocity = Vector2.ZERO
	# 注意：如果你用的是状态机，动画播完触发切状态更安全。
	# 这里我们用计时器来控制攻击节奏
	_play_attack()

func _play_attack() -> void:
	enemy.update_animation(anim_name)
	_attack_timer = 0.0
	_is_attacking = true
	_can_attack = true
	_cooldown_timer = 0.0
	_face_target()

func process(_delta: float) -> EnemyState:
	# 目标丢失，或者不在范围内，回去追
	if enemy.attack_target == null or not enemy.in_attack_range:
		return enemy.state_machine.get_node("EnemyStateChase")
		
	return null

func physics(_delta: float) -> EnemyState:
	# 冲刺逻辑
	if _is_attacking:
		_attack_timer += _delta
		if enemy.attack_target != null:
			var dir = (enemy.attack_target.global_position - enemy.global_position).normalized()
			enemy.velocity = dir * attack_lunge_speed
			
		if _attack_timer >= lunge_duration:
			_is_attacking = false
			enemy.velocity = Vector2.ZERO 
	
	# 攻击冷却逻辑
	if not _can_attack:
		_cooldown_timer += _delta
		if _cooldown_timer >= attack_cooldown:
			_can_attack = true
			_play_attack() # 冷却结束，继续砍
			
	return null

func _face_target() -> void:
	if enemy.attack_target != null:
		var dir = (enemy.attack_target.global_position - enemy.global_position).normalized()
		# 这里用你的 Base 脚本里的方向逻辑，或者简单的左右翻转
		if dir.x > 0.1:
			enemy.sprite_2d.flip_h = false
		elif dir.x < -0.1:
			enemy.sprite_2d.flip_h = true

# 删掉 _on_anim_finished，不要用这个，容易出 Bug。
# 我们改为利用 attack_cooldown 计时器来控制节奏。
