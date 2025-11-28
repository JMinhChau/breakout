extends StaticBody2D

enum Type { STATIC, ATTACKER }
@export var type: Type = Type.STATIC
@export var score_value = 100

signal died

@onready var color_rect = $ColorRect
@onready var attack_timer = $AttackTimer

var projectile_scene = preload("res://scenes/projectile.tscn")
var initial_x = 0.0
var sway_amplitude = 20.0
var sway_speed = 2.0

func _ready():
	initial_x = position.x
	add_to_group("enemies")
	if type == Type.ATTACKER:
		color_rect.color = Color(1, 0, 0, 1) # Red
		attack_timer.start()

func _process(delta):
	# Galaga-style sway
	var time = Time.get_ticks_msec() / 1000.0
	position.x = initial_x + sin(time * sway_speed) * sway_amplitude

func die():
	emit_signal("died")
	collision_layer = 0
	collision_mask = 0
	if randf() < 0.2: # 20% chance
		call_deferred("spawn_powerup")
	queue_free()

func spawn_powerup():
	var powerup = load("res://scenes/powerup.tscn").instantiate()
	powerup.global_position = global_position
	get_tree().current_scene.add_child(powerup)

func _on_attack_timer_timeout():
	if type == Type.ATTACKER:
		# Indication: Flash White
		var tween = create_tween()
		tween.tween_property(color_rect, "color", Color.WHITE, 0.5).set_trans(Tween.TRANS_SINE)
		tween.tween_property(color_rect, "color", Color(1, 0, 0, 1), 0.5).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(shoot)

func shoot():
	var proj = projectile_scene.instantiate()
	proj.global_position = global_position
	get_tree().current_scene.add_child(proj)
