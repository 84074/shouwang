extends Node2D

@onready var dog: Dog = $Dog

func _ready() -> void:
	# 随机 x 在 0~1920 之间，随机 y 在 0~1080 之间
	dog.global_position = Vector2(
		randi_range(0, 1920),
		randi_range(0, 1080)
	)
