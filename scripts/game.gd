extends Node2D

const ARENA_LEFT := 210.0
const ARENA_RIGHT := 1070.0
const ARENA_WIDTH := ARENA_RIGHT - ARENA_LEFT # 860 px

enum Difficulty { EASY, MEDIUM, HARD, NIGHTMARE }

# Mappa delle texture dei background
const BG_TEXTURES = {
	Difficulty.EASY: preload("res://assets/backgrounds/bg_easy.jpg"),
	Difficulty.MEDIUM: preload("res://assets/backgrounds/bg_medium.jpg"),
	Difficulty.HARD: preload("res://assets/backgrounds/bg_hard.jpg"),
	Difficulty.NIGHTMARE: preload("res://assets/backgrounds/bg_nightmare.jpg")
}

var level: int = 1
var current_difficulty: Difficulty = Difficulty.EASY

var lives: int = 3
var score: int = 0
var ball_start_pos: Vector2

var is_game_over: bool = false

@onready var background: TextureRect = $Background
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
	setup_level(level)

func _exit_tree() -> void:
	AdManager.hide_side_banners()

func determine_difficulty(lvl: int) -> Difficulty:
	if lvl % 50 == 0:
		return Difficulty.NIGHTMARE
	elif lvl % 10 == 0:
		return Difficulty.HARD
	else:
		# A caso tra Easy (Blu) e Medium (Verde)
		return Difficulty.EASY if randf() < 0.5 else Difficulty.MEDIUM
		
func update_hud() -> void:
	lives_label.text = "Vite: %d" % lives
	level_label.text = "Livello: %d" % level
	score_label.text = "Punti: %d" % score

func setup_level(lvl: int) -> void:
	current_difficulty = determine_difficulty(lvl)
	
	# Aggiorna il background in base alla difficoltà
	if BG_TEXTURES.has(current_difficulty):
		background.texture = BG_TEXTURES[current_difficulty]
	
	spawn_level(lvl, current_difficulty)
	ball.global_position = ball_start_pos
	ball.launch()

func spawn_level(lvl: int, diff: Difficulty) -> void:
	for child in bricks_container.get_children():
		child.queue_free()

	# Configura la griglia in base alla difficoltà
	var rows := 3
	var cols := 8
	var base_color: Color

	match diff:
		Difficulty.EASY:
			rows = 3 + mini(lvl % 10, 2)
			base_color = Color(0.1, 0.5, 1.0) # Blu neon
		Difficulty.MEDIUM:
			rows = 4 + mini(lvl % 10, 2)
			base_color = Color(0.1, 0.9, 0.2) # Verde neon
		Difficulty.HARD:
			rows = 6
			base_color = Color(1.0, 0.85, 0.0) # Giallo neon
		Difficulty.NIGHTMARE:
			rows = 7
			base_color = Color(1.0, 0.1, 0.1) # Rosso incubo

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

			# Variazione di tonalità basata sul colore predominante della difficoltà
			var hue_shift := fmod(r * 0.06 + c * 0.02, 0.15) - 0.075
			var h := fmod(base_color.h + hue_shift + 1.0, 1.0)
			var s := base_color.s
			var v := clampf(base_color.v * (1.0 - r * 0.05), 0.0, 1.0)
			visual.color = Color.from_hsv(h, s, v)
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
		setup_level(level)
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
