extends Area2D

func _ready() -> void:
	_connect_signals()

func _connect_signals() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
func _on_body_entered(body: Node2D) -> void:
	if body is Master:
		DogSignals.set_master_in_bark_area(true)
		
func _on_body_exited(body: Node2D) -> void:
	if body is Master:
		DogSignals.set_master_in_bark_area(false)
		
