extends Node

signal camera_shook(trauma:float)

func shake_camera(trauma:float = 1):
	camera_shook.emit(clampi(trauma, 0 ,2))
