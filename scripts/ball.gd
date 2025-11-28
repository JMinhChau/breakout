extends CharacterBody2D

@export var speed = 400.0
var direction = Vector2.ZERO

var penetration_enabled = false

func _ready():
	add_to_group("balls")
	reset_ball()

func enable_penetration():
	penetration_enabled = true
	$ColorRect.color = Color(1, 0.5, 0, 1) # Orange

func reset_ball():
	penetration_enabled = false
	$ColorRect.color = Color.WHITE
	position = Vector2(300, 600) # Start position
	direction = Vector2(randf_range(-0.5, 0.5), -1).normalized()
	velocity = direction * speed

signal out_of_bounds

func _physics_process(delta):
	var collision = move_and_collide(velocity * delta)
	if collision:
		var collider = collision.get_collider()
		
		if penetration_enabled and collider.is_in_group("enemies"):
			# Don't bounce, just destroy
			if collider.has_method("die"):
				collider.die()
			# Continue movement? move_and_collide stops on collision.
			# We need to manually move past it or ignore collision.
			# Since we already collided, we are stopped.
			# If we want to go through, we should probably use Area2D for enemies or change collision mask?
			# But enemies are StaticBody2D.
			# A simple hack: re-apply velocity and ignore bounce.
			# But move_and_collide returns the collision.
			# If we want to penetrate, we should probably use an Area2D check or
			# use move_and_slide? No, ball needs bounce.
			
			# Better approach: If penetration is enabled, change collision mask to ignore enemies?
			# But then we won't detect them to kill them.
			
			# Alternative: On collision, if enemy, destroy it and REFLECT only if NOT penetration.
			# If penetration, keep velocity same.
			pass # Velocity unchanged
		else:
			velocity = velocity.bounce(collision.get_normal())
		
		if collider.has_method("die"):
			collider.die()
	
	if position.y > 800:
		emit_signal("out_of_bounds")
		queue_free()
