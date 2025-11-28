extends Node2D

@export var enemy_scene: PackedScene = preload("res://scenes/enemy.tscn")
@export var paddle_scene: PackedScene = preload("res://scenes/paddle.tscn")
@export var ball_scene: PackedScene = preload("res://scenes/ball.tscn")

var score = 0
var lives = 3

@onready var score_label = $CanvasLayer/ScoreLabel
@onready var lives_label = $CanvasLayer/LivesLabel

func _ready():
	print("Main _ready called")
	start_game()
	update_ui()

func start_game():
	print("Starting game...")
	spawn_paddle()
	print("Paddle spawned")
	spawn_ball()
	print("Ball spawned")
	spawn_enemies()
	print("Enemies spawned")
	create_walls()
	print("Walls created")

func spawn_paddle():
	var paddle = paddle_scene.instantiate()
	paddle.position = Vector2(300, 750)
	add_child(paddle)

func spawn_ball():
	var ball = ball_scene.instantiate()
	ball.connect("out_of_bounds", _on_ball_out)
	add_child(ball)

# GM Tool: Level Layout Configuration
# S = Static, A = Attacker, . = Empty
const LEVEL_LAYOUT = [
	"A . A . A . A .",
	". S . S . S . S",
	"S . S . S . S .",
	". S . S . S . S",
	"S S S S S S S S"
]

func spawn_enemies():
	var start_x = 64
	var start_y = 64
	var spacing_x = 64
	var spacing_y = 64
	
	for row_index in range(LEVEL_LAYOUT.size()):
		var row_string = LEVEL_LAYOUT[row_index]
		# Remove spaces for easier parsing if user adds them for visual alignment
		var clean_row = row_string.replace(" ", "")
		
		for col_index in range(clean_row.length()):
			var char = clean_row[col_index]
			if char == ".":
				continue
				
			var enemy = enemy_scene.instantiate()
			var x = start_x + col_index * spacing_x
			var y = start_y + row_index * spacing_y
			enemy.position = Vector2(x, y)
			
			if char == "A":
				enemy.type = enemy.Type.ATTACKER
			elif char == "S":
				enemy.type = enemy.Type.STATIC
			
			enemy.connect("died", _on_enemy_died)
			add_child(enemy)

func create_walls():
	# Walls are StaticBody2D
	# Top
	var top_wall = StaticBody2D.new()
	var top_shape = CollisionShape2D.new()
	var top_rect = RectangleShape2D.new()
	top_rect.size = Vector2(800, 20)
	top_shape.shape = top_rect
	top_wall.add_child(top_shape)
	top_wall.position = Vector2(300, -10)
	top_wall.collision_layer = 1
	add_child(top_wall)
	
	# Left
	var left_wall = StaticBody2D.new()
	var left_shape = CollisionShape2D.new()
	var left_rect = RectangleShape2D.new()
	left_rect.size = Vector2(20, 800)
	left_shape.shape = left_rect
	left_wall.add_child(left_shape)
	left_wall.position = Vector2(-10, 400)
	left_wall.collision_layer = 1
	add_child(left_wall)
	
	# Right
	var right_wall = StaticBody2D.new()
	var right_shape = CollisionShape2D.new()
	var right_rect = RectangleShape2D.new()
	right_rect.size = Vector2(20, 800)
	right_shape.shape = right_rect
	right_wall.add_child(right_shape)
	right_wall.position = Vector2(610, 400)
	right_wall.collision_layer = 1
	add_child(right_wall)

func _on_enemy_died():
	score += 100
	update_ui()
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.size() <= 1:
		print("You Win!")
		game_over(true)

func _on_ball_out():
	lives -= 1
	update_ui()
	if lives > 0:
		spawn_ball()
	else:
		print("Game Over")
		game_over(false)

func game_over(win: bool):
	var game_over_scene = load("res://scenes/game_over_screen.tscn").instantiate()
	game_over_scene.set_message(win)
	# Add to root so it covers everything or replace scene
	# Replacing scene is better for clean restart
	# But we need to pass data.
	# For simplicity, let's just change scene and use a global or pass param if possible.
	# Since change_scene_to_file resets everything, we can't easily pass data without a singleton.
	# Let's just add it as a child of root and pause the game?
	# Or better:
	get_tree().root.add_child(game_over_scene)
	call_deferred("queue_free") # Remove main scene

func update_ui():
	if score_label:
		score_label.text = "Score: " + str(score)
	if lives_label:
		lives_label.text = "Lives: " + str(lives)
