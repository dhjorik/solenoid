extends Control

@onready var btn_new_game: Button = $CenterContainer/VBoxContainer/ButtonGame
@onready var btn_exit: Button = $CenterContainer/VBoxContainer/ButtonExit
@onready var title_logo: TextureRect = $CenterContainer/VBoxContainer/TitleLogo

func _ready() -> void:
	# Nasconde il tasto Esci su iOS (policy Apple)
	if OS.get_name() == "iOS":
		$CenterContainer/VBoxContainer/ButtonExit.visible = false
	
	_animate_logo()
	_apply_button_styles()

func _apply_button_styles() -> void:
	var normal_style := _make_stylebox(Color(0.04, 0.06, 0.10, 0.75), Color(0.0, 0.9, 1.0, 0.35), 3)
	var hover_style  := _make_stylebox(Color(0.07, 0.11, 0.18, 0.85), Color(0.2, 0.95, 1.0, 0.60), 3)
	var pressed_style:= _make_stylebox(Color(0.02, 0.03, 0.06, 0.92), Color(0.0, 0.9, 1.0, 1.00), 3)
	
	for btn in [btn_new_game, btn_exit]:
		if btn == null:
			continue
		btn.add_theme_stylebox_override("normal", normal_style)
		btn.add_theme_stylebox_override("hover", hover_style)
		btn.add_theme_stylebox_override("pressed", pressed_style)
		btn.add_theme_stylebox_override("focus", hover_style)

func _make_stylebox(bg_color: Color, border_color: Color, border_width: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	return sb

func _animate_logo() -> void:
	if title_logo == null:
		return
	title_logo.pivot_offset = title_logo.size * 0.5
	var tween := create_tween().set_loops()
	tween.tween_property(title_logo, "scale", Vector2(1.02, 1.02), 1.6).set_trans(Tween.TRANS_SINE)
	tween.tween_property(title_logo, "scale", Vector2(1.0, 1.0), 1.6).set_trans(Tween.TRANS_SINE)

func _unhandled_input(event: InputEvent) -> void:
	if _is_back_or_escape(event):
		get_viewport().set_input_as_handled()
		quit_game()
		
func _is_back_or_escape(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo:
		return event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK
	return false

func quit_game() -> void:
	get_tree().quit()

func _on_button_game_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_button_exit_pressed() -> void:
	get_tree().quit()
