extends Camera2D

@export var pan_from := Vector2(-800, 600)
@export var pan_to := Vector2(8500, 0)
@export var pan_duration := 20.0

var _tween: Tween

func _ready() -> void:
	global_position = pan_from
	make_current()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		_pan()
		get_viewport().set_input_as_handled()

func _pan() -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	global_position = pan_from
	_tween = create_tween()
	_tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(self, "global_position", pan_to, pan_duration)
