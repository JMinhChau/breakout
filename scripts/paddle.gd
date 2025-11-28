extends CharacterBody2D

@export var speed = 400.0

func _physics_process(delta):
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()
	
	# Clamp position
	var screen_size = get_viewport_rect().size
	# Assuming paddle width is 64, half is 32
	position.x = clamp(position.x, 32, screen_size.x - 32)
