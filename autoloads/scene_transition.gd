extends CanvasLayer

@onready var fade_rect: ColorRect = $FadeRect
var restore_timer: float = 0.0

func _ready() -> void:
	# 游戏启动时自动淡入
	pass

# 核心方法：淡出 -> 切换场景 -> 淡入
func change_scene(scene_path: String) -> void:
	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, 0.5)
	await tween.finished

	get_tree().change_scene_to_file(scene_path)

	# 等新场景真正进入树
	await get_tree().tree_changed
	# 再等一帧，让 _ready / 相机 / 布局跑完
	await get_tree().process_frame
	await get_tree().process_frame

	var tween_in = create_tween()
	tween_in.tween_property(fade_rect, "modulate:a", 0.0, 0.5)


func dog_barked() -> void:

	# 1. 瞬间让遮罩变成深色
	fade_rect.material.set_shader_parameter("active_intensity", 1.0)
	# 2. 重置恢复倒计时（比如狗叫后保留 0.5 秒深色）
	restore_timer = 0.5

func _process(delta: float) -> void:
	# 如果计时器大于 0，说明狗刚叫过，开始渐渐恢复颜色
	if restore_timer > 0.0:
		restore_timer -= delta
		
		# 获取当前的 intensity（如果小于 0，说明已经变淡了，就不动了）
		var current_intensity = fade_rect.material.get_shader_parameter("active_intensity")
		
		if current_intensity > 0.0:
			# 用 lerp 平滑地让颜色变回淡白色
			var new_intensity = lerp(current_intensity, 0.0, delta * 10.0)
			# 如果非常接近 0，就直接设为 0，节省性能
			if new_intensity < 0.01:
				new_intensity = 0.0
			fade_rect.material.set_shader_parameter("active_intensity", new_intensity)
