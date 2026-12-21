extends Node2D
@onready var fade: ColorRect = $HUD/Fade
@onready var interact_panel: Panel = $HUD/MarginContainer/InteractPanel
@onready var mobile_interact_sprite: Sprite2D = $HUD/MarginContainer/InteractPanel/MobileInteractSprite
@onready var touch_controls: CanvasLayer = $Control/TouchControls

var first_load: bool = true
var current_level_root: Node = null
var exit: Area2D
var is_touch: bool = DisplayServer.is_touchscreen_available()

func _ready() -> void:
	fade.color.a = 1.0
	_set_touch_mode(is_touch)
	current_level_root = get_node("LevelRoot")
	
	await _load_place("stall_downstairs")
	first_load = false

func _load_place(place_name: String) -> void:
	if !first_load:
		await _fade(1.0)
	
	if current_level_root:
		current_level_root.queue_free()
		
	var level_path = "res://scenes/places/%s.tscn" % place_name
	current_level_root = load(level_path).instantiate()
	current_level_root.name = "LevelRoot"
	
	var fiene: CharacterBody2D = current_level_root.get_node_or_null("Fiene")
	fiene.first_load = first_load

	if !first_load && place_name == "stall_downstairs":
		var fiene_sprite: AnimatedSprite2D = fiene.get_node_or_null("AnimatedSprite2D")
		fiene_sprite.flip_h = true
	
	add_child(current_level_root)
	_setup_place(current_level_root)
	
	await _fade(0.0)

func _setup_place(level_root: Node) -> void:
	exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit)
	
	var bowls: Node2D = level_root.get_node_or_null("Bowls")
	if bowls:
		for bowl in bowls.get_children():
			bowl.ate.connect(_on_bowl_ate)
			bowl.body_entered.connect(_interact_show)
			bowl.body_exited.connect(_interact_hide)
			
	var bed: Area2D = level_root.get_node_or_null("Bed")
	if bed:
		bed.sleeping.connect(_on_sleeping)
		bed.body_entered.connect(_interact_show)
		bed.body_exited.connect(_interact_hide)

func _on_bowl_ate(body: Node, bowl: Node) -> void:
	var fiene_sprite: AnimatedSprite2D = body.get_node_or_null("AnimatedSprite2D")
	fiene_sprite.animation = "eat"
	body.animated = true
	await fiene_sprite.animation_looped
	body.animated = true
	fiene_sprite.animation = "happy"
	
	var bowl_sprite: AnimatedSprite2D = bowl.get_node_or_null("AnimatedSprite2D")
	bowl_sprite.animation = "%s_empty" % bowl.variant

func _on_exit(body: Node) -> void:
	if body.name == "Fiene":
		body.movable = false
		await _load_place(exit.to_level)

func _fade(to_alpha: float) -> void:
	var tween = create_tween()
	tween.tween_property(fade, "color:a", to_alpha, 1.5)
	await tween.finished
	
func _on_sleeping(body: CharacterBody2D, bed: Area2D) -> void:
	body.global_position = bed.global_position
	var fiene_sprite: AnimatedSprite2D = body.get_node_or_null("AnimatedSprite2D")
	if fiene_sprite:
		fiene_sprite.animation = "sleep"
		body.animated = true
		var bed_sprite: AnimatedSprite2D = bed.get_node_or_null("AnimatedSprite2D")
		if bed_sprite:
			bed_sprite.animation = "hay"
			await _fade(1.0)
			bed_sprite.animation = "empty"
			await _fade(0.0)

func _interact_show(body: Node) -> void:
	if body.name == "Fiene":
		mobile_interact_sprite.visible = is_touch
		interact_panel.visible = true

func _interact_hide(body: Node) -> void:
	if body.name == "Fiene":
		interact_panel.visible = false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_set_touch_mode(true)
	elif (event is InputEventKey or event is InputEventMouseButton) and event.device != InputEvent.DEVICE_ID_EMULATION:
		_set_touch_mode(false)

func _set_touch_mode(touch: bool) -> void:
	is_touch = touch
	touch_controls.visible = touch
	if not touch:
		mobile_interact_sprite.visible = false
