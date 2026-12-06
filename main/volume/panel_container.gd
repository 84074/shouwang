extends PanelContainer

@onready var master_slider: HSlider = $VBoxContainer/MasterRow/HSlider
@onready var music_slider: HSlider = $VBoxContainer/MusicRow/HSlider
@onready var sfx_slider: HSlider = $VBoxContainer/SfxRow/HSlider
@onready var master_label: Label = $VBoxContainer/MasterRow/LabelValue
@onready var music_label: Label = $VBoxContainer/MusicRow/LabelValue
@onready var sfx_label: Label = $VBoxContainer/SfxRow/LabelValue
@onready var dog_bark_slider: HSlider = $VBoxContainer/DogBarkRow/HSlider
@onready var dog_bark_label: Label = $VBoxContainer/DogBarkRow/LabelValue

@onready var close_button: Button = $VBoxContainer/CloseButton


const CONFIG_PATH := "user://audio_settings.cfg"


func _ready() -> void:
	# 滑条范围
	for s in [master_slider, music_slider, sfx_slider]:
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.01

	# 信号
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	dog_bark_slider.value_changed.connect(_on_dog_bark_changed)

	close_button.pressed.connect(_close)

	_load_settings()

func _on_master_changed(v: float) -> void:
	_set_bus_volume("Master", v)
	_update_label(master_label, v)
	_save_settings()

func _on_music_changed(v: float) -> void:
	_set_bus_volume("Music", v)
	_update_label(music_label, v)
	_save_settings()

func _on_sfx_changed(v: float) -> void:
	_set_bus_volume("SFX", v)
	_update_label(sfx_label, v)
	_save_settings()

func _on_dog_bark_changed(v: float) -> void:
	_set_bus_volume("DogBark", v)
	_update_label(dog_bark_label, v)
	_save_settings()

# 线性 0~1 → dB（-80 ~ 0），避免 0 时 -inf
func _set_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		push_warning("没有总线: " + bus_name)
		return
	if linear <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear))

func _update_label(label: Label, linear: float) -> void:
	label.text = str(roundi(linear * 100)) + "%"

func _close() -> void:
	visible = false

func open() -> void:
	visible = true

# --- 保存 / 读取 ---
func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_slider.value)
	cfg.set_value("audio", "music", music_slider.value)
	cfg.set_value("audio", "sfx", sfx_slider.value)
	cfg.set_value("audio", "dog_bark", dog_bark_slider.value)
	cfg.save(CONFIG_PATH)

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		# 默认值
		_on_master_changed(1.0)
		_on_music_changed(1.0)
		_on_sfx_changed(1.0)
		return

	var m: float = cfg.get_value("audio", "master", 1.0)
	var mu: float = cfg.get_value("audio", "music", 1.0)
	var s: float = cfg.get_value("audio", "sfx", 1.0)


	master_slider.value = m
	music_slider.value = mu
	sfx_slider.value = s


	# 手动触发一次，确保生效
	_on_master_changed(m)
	_on_music_changed(mu)
	_on_sfx_changed(s)
