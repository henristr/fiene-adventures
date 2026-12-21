extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


const SPEED = 300.0
const JUMP_VELOCITY = -850.0
var animated: bool = false
var movable: bool = true
@export var first_load: bool
var spawn_point: Vector2


func _ready() -> void:
	if first_load:
		global_position = Vector2(176, 582)
		
	spawn_point = global_position

func _physics_process(delta: float) -> void:	
	if not animated:
		if velocity.x > 1 or velocity.x < -1:
			animated_sprite_2d.animation = "run"
		else:
			animated_sprite_2d.animation = "idle"
		
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		animated_sprite_2d.animation = "hop"

	if !movable:
		return
		
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	
	if direction == 1:
		animated_sprite_2d.flip_h = false
	elif direction == -1:
		animated_sprite_2d.flip_h = true
		
	if global_position.y > 720.0:
		global_position = spawn_point


func _on_animated_sprite_2d_animation_looped() -> void:
	if animated_sprite_2d.animation == "eat" || animated_sprite_2d.animation == "happy" || animated_sprite_2d.animation == "sleep":
		animated = false
