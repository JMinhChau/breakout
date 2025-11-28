extends Control

@onready var message_label = $MessageLabel

var is_win = false

func set_message(win: bool):
	is_win = win

func _ready():
	if is_win:
		message_label.text = "YOU WIN!"
		message_label.modulate = Color.GREEN
	else:
		message_label.text = "GAME OVER"
		message_label.modulate = Color.RED

func _on_restart_button_pressed():
	get_tree().change_scene_to_file("res://scenes/main.tscn")
