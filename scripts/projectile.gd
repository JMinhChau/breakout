extends Area2D

@export var speed = 600.0

func _process(delta):
	position.y += speed * delta
	
	if position.y > 800: # Screen height
		queue_free()

func _on_body_entered(body):
	if body.name == "Paddle":
		print("Game Over")
		call_deferred("reload_scene")

func reload_scene():
	get_tree().reload_current_scene()
