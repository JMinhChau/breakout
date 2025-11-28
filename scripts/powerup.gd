extends Area2D

@export var speed = 200.0

func _process(delta):
	position.y += speed * delta
	if position.y > 800:
		queue_free()

func _on_body_entered(body):
	if body.name == "Paddle":
		# We need to access the ball to enable penetration.
		# Since the ball is a sibling of the paddle (child of Main), we can find it via the tree or group.
		# Or better, let the paddle handle it if it had a reference, but it doesn't.
		# Let's use a group for the ball.
		var balls = get_tree().get_nodes_in_group("balls")
		for ball in balls:
			if ball.has_method("enable_penetration"):
				ball.enable_penetration()
		call_deferred("queue_free")
