extends Node2D

var lives: int = 3
var level: int = 1
var score: int = 0
var ball_start_pos: Vector2

@onready var ball: CharacterBody2D = $Ball
@onready var paddle: CharacterBody2D = $Paddle
@onready var bricks_container: Node2D = $BricksContainer
@onready var lives_label: Label = $HUD/LivesLabel
@onready var level_label: Label = $HUD/LevelLabel
@onready var score_label: Label = $HUD/ScoreLabel

func _ready() -> void:
	ball_start_pos = ball.global_position
	update_hud()
	spawn_level(level)
	ball.launch()

func update_hud() -> void:
	lives_label.text = "Lives: %d" % lives
	level_label.text = "Level: %d" % level
	score_label.text = "Score: %d" % score

func spawn_level(current_level: int) -> void:
	# Pulisce eventuali mattoni rimasti
	for child in bricks_container.get_children():
		child.queue_free()
	
	var rows = 3 + mini(current_level, 5)
	var cols = 6
	var brick_width = 100
	var brick_height = 35
	var spacing = 10
	var start_x = 45
	var start_y = 140
	
	for r in range(rows):
		for c in range(cols):
			var brick = StaticBody2D.new()
			brick.position = Vector2(
				start_x + c * (brick_width + spacing) + brick_width / 2.0,
				start_y + r * (brick_height + spacing) + brick_height / 2.0
			)
			brick.add_to_group("bricks")
			
			# Aspetto visivo moderno (ColorRect)
			var visual = ColorRect.new()
			visual.size = Vector2(brick_width, brick_height)
			visual.position = -visual.size / 2.0
			visual.color = Color.from_hsv(fmod((r * 0.12 + current_level * 0.2), 1.0), 0.75, 0.95)
			brick.add_child(visual)
			
			# Collisione
			var shape = CollisionShape2D.new()
			var rect = RectangleShape2D.new()
			rect.size = Vector2(brick_width, brick_height)
			shape.shape = rect
			brick.add_child(shape)
			
			bricks_container.add_child(brick)

func on_brick_hit(brick: Node) -> void:
	brick.queue_free()
	score += 100
	update_hud()
	
	# Controlla se era l'ultimo mattone (1 perché queue_free agisce a fine frame)
	if bricks_container.get_child_count() <= 1:
		next_level()

func next_level() -> void:
	ball.stop()
	level += 1
	
	# Mostra la pubblicità Interstitial tra un livello e l'altro
	AdManager.show_interstitial(func():
		update_hud()
		spawn_level(level)
		ball.global_position = ball_start_pos
		ball.launch()
	)

func _on_death_zone_body_entered(body: Node2D) -> void:
	if body == ball:
		lose_life()

func lose_life() -> void:
	lives -= 1
	update_hud()
	
	if lives <= 0:
		# Torna alla schermata iniziale quando finiscono le 3 vite
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		ball.global_position = ball_start_pos
		ball.launch()
