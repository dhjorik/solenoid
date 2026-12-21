extends Node2D

const ARENA_LEFT := 210.0
const ARENA_RIGHT := 1070.0
const ARENA_WIDTH := ARENA_RIGHT - ARENA_LEFT # 860 px

var lives: int = 3
var level: int = 1
var score: int = 0
var ball_start_pos: Vector2

var is_game_over: bool = false

@onready var ball: CharacterBody2D = $Ball
@onready var paddle: CharacterBody2D = $Paddle
@onready var bricks_container: Node2D = $BricksContainer
@onready var lives_label: Label = $HUD/LivesLabel
@onready var level_label: Label = $HUD/LevelLabel
@onready var score_label: Label = $HUD/ScoreLabel
@onready var btn_left: Button = $HUD/BtnLeft
@onready var btn_right: Button = $HUD/BtnRight
@onready var left_banner_slot: Control = $HUD/LeftBannerSlot
@onready var right_banner_slot: Control = $HUD/RightBannerSlot

func _ready() -> void:
	ball_start_pos = ball.global_position
	
	# Pressione continua per i pulsanti touch Sinistra / Destra
	btn_left.button_down.connect(func(): paddle.set_left_pressed(true))
	btn_left.button_up.connect(func(): paddle.set_left_pressed(false))
	btn_left.mouse_exited.connect(func(): paddle.set_left_pressed(false))
	
	btn_right.button_down.connect(func(): paddle.set_right_pressed(true))
	btn_right.button_up.connect(func(): paddle.set_right_pressed(false))
	btn_right.mouse_exited.connect(func(): paddle.set_right_pressed(false))
	
	# Mostra i due banner verticali sopra i pulsanti
	AdManager.show_side_banners(
		Rect2(left_banner_slot.global_position, left_banner_slot.size),
		Rect2(right_banner_slot.global_position, right_banner_slot.size)
	)
	
	update_hud()
	spawn_level(level)
	ball.launch()

func _exit_tree() -> void:
	AdManager.hide_side_banners()

func update_hud() -> void:
	lives_label.text = "Vite: %d" % lives
	level_label.text = "Livello: %d" % level
	score_label.text = "Punti: %d" % score

func spawn_level(current_level: int) -> void:
	for child in bricks_container.get_children():
		child.queue_free()
	
	var rows := 3 + mini(current_level, 4)
	var cols := 8
	var brick_width := 92.0
	var brick_height := 30.0
	var spacing := 12.0
	var total_width := cols * brick_width + (cols - 1) * spacing
	var start_x := ARENA_LEFT + (ARENA_WIDTH - total_width) * 0.5
	var start_y := 85.0
	
	for r in range(rows):
		for c in range(cols):
			var brick := StaticBody2D.new()
			brick.position = Vector2(
				start_x + c * (brick_width + spacing) + brick_width * 0.5,
				start_y + r * (brick_height + spacing) + brick_height * 0.5
			)
			brick.add_to_group("bricks")
			
			var visual := ColorRect.new()
			visual.size = Vector2(brick_width, brick_height)
			visual.position = -visual.size * 0.5
			visual.color = Color.from_hsv(fmod((r * 0.12 + current_level * 0.2), 1.0), 0.75, 0.95)
			brick.add_child(visual)
			
			var shape := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			rect.size = Vector2(brick_width, brick_height)
			shape.shape = rect
			brick.add_child(shape)
			
			bricks_container.add_child(brick)

func on_brick_hit(brick: Node) -> void:
	brick.queue_free()
	score += 100
	update_hud()
	
	if bricks_container.get_child_count() <= 1:
		next_level()

func next_level() -> void:
	ball.stop()
	level += 1
	
	AdManager.show_interstitial(func():
		update_hud()
		spawn_level(level)
		ball.global_position = ball_start_pos
		ball.launch()
	)

func _on_death_zone_body_entered(body: Node2D) -> void:
	if body == ball and not is_game_over:
		lose_life()

func lose_life() -> void:
	if is_game_over:
		return
	lives -= 1
	update_hud()
	
	if lives <= 0:
		is_game_over = true
		ball.stop()
		AdManager.hide_side_banners()
		get_tree().call_deferred("change_scene_to_file", "res://scenes/main_menu.tscn")
		# get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		ball.global_position = ball_start_pos
		ball.launch()
