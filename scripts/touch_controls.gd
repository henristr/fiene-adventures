extends CanvasLayer

@onready var left: TouchScreenButton = $Left
@onready var right: TouchScreenButton = $Right
@onready var jump: TouchScreenButton = $Jump
@onready var interact: TouchScreenButton = $Interact

func _ready() -> void:
	get_viewport().size_changed.connect(_layout_controls)
	_layout_controls()
	
func _layout_controls() -> void:
	var size := get_viewport().get_visible_rect().size
	left.position = Vector2(size.x * 0.10, size.y * 0.84)
	right.position = Vector2(size.x * 0.21, size.y * 0.84)
	jump.position = Vector2(size.x * 0.80, size.y * 0.84)
	interact.position = Vector2(size.x * 0.91, size.y * 0.68)
