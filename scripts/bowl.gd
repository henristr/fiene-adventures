extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export var variant: String
signal ate
var empty: bool = false

func _ready() -> void:
	animated_sprite_2d.animation = "%s_full" % variant

func _process(_delta: float) -> void:
	if !empty:
		for body in get_overlapping_bodies():
			if body.name == "Fiene":
				if Input.is_action_just_pressed("interact"):
					var sprite: AnimatedSprite2D = body.get_node_or_null("AnimatedSprite2D")
					ate.emit(body, self)
					empty = true
					break


func _on_timer_timeout() -> void:
	empty = false
	animated_sprite_2d.animation = "%s_full" % variant
