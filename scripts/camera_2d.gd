extends Camera2D

@export var target: Node2D
@export var fixed_height: float = -80.0
@export var min_width: float
@export var max_width: float

var width: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	top_level = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if target.global_position.x > max_width:
		width = max_width
	elif target.global_position.x < min_width:
		width = min_width
	else:
		width = target.global_position.x
	
	global_position = Vector2(
		width,
		fixed_height
	)
