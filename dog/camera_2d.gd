extends Camera2D

@export var max_offset: Vector2 = Vector2(20, 20) # 最大偏移像素（X和Y）
@export var max_rotation: float = 0.05 # 最大旋转角度（弧度）
@export var trauma_decay: float = 1.5 # 创伤值衰减速度（每秒减少多少）

var trauma: float = 0.0 # 当前创伤值（0 到 1）
var trauma_power: float = 2.0 # 创伤值的指数，2代表平方，抖动更自然

var _noise: FastNoiseLite

func _ready() -> void:
	# 确保你的单例名（比如 CameraFeedback）能正确访问
	CameraFeedback.camera_shook.connect(_on_camera_shook)
	
	# 初始化柏林噪声，让抖动看起来更平滑，而不是纯随机乱跳
	_noise = FastNoiseLite.new()
	_noise.frequency = 0.1 # 噪声频率，控制抖动的快慢

func _on_camera_shook(added_trauma: float) -> void:
	# 叠加创伤值，并且限制在 0 到 1 之间
	trauma = clamp(trauma + added_trauma, 0.0, 1.0)

func _process(delta: float) -> void:
	# 1. 如果没有创伤，就不需要抖，直接重置镜头
	if trauma <= 0.0:
		offset = Vector2.ZERO
		rotation = 0.0
		return
		
	# 2. 衰减创伤值
	trauma = max(trauma - trauma_decay * delta, 0.0)
	
	# 3. 计算抖动强度（使用平方让衰减更有质感）
	var shake = pow(trauma, trauma_power)
	
	# 4. 使用时间和噪声获取随机偏移（乘以 100 是为了让噪声动起来）
	var time = Time.get_ticks_msec() / 1000.0 * 100.0
	
	# 生成 X 和 Y 的噪声偏移 (-1 到 1)
	var noise_x = _noise.get_noise_2d(time, 0.0) * 2.0 - 1.0
	var noise_y = _noise.get_noise_2d(0.0, time) * 2.0 - 1.0
	
	# 5. 应用偏移和旋转
	offset = Vector2(noise_x * max_offset.x, noise_y * max_offset.y) * shake
	rotation = (noise_x * max_rotation) * shake
