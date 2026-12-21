extends Area2D


signal sleeping


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.name == "Fiene" && Input.is_action_just_pressed("interact"):
			sleeping.emit(body, self)
