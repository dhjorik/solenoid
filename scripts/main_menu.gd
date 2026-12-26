extends Control

const THEME_MUSIC_PATH := "res://assets/audio/solenoid_theme.mp3"
const GAME_SCENE_PATH := "res://scenes/game.tscn"
const MUSIC_FADE_OUT_DURATION := 0.4

@onready var btn_new_game: Button = $CenterContainer/VBoxContainer/ButtonGame
@onready var btn_exit: Button = $CenterContainer/VBoxContainer/ButtonExit
@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var title_logo: TextureRect = $CenterContainer/VBoxContainer/TitleLogo

var _is_starting_game: bool = false
var _music_tween: Tween

func _ready() -> void:
	# Nasconde il tasto Esci su iOS (policy Apple)
	if OS.get_name() == "iOS":
		$CenterContainer/VBoxContainer/ButtonExit.visible = false

	_apply_button_styles()
	_setup_music()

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

func _setup_music() -> void:
	if music_player == null:
		return

	if music_player.stream == null and ResourceLoader.exists(THEME_MUSIC_PATH):
		var stream := load(THEME_MUSIC_PATH)
		if stream is AudioStream:
			if "loop" in stream:
				stream.loop = true
			music_player.stream = stream

	music_player.bus = "Master"
	if not music_player.finished.is_connected(_on_music_finished):
		music_player.finished.connect(_on_music_finished)

	if music_player.stream != null and not music_player.playing:
		music_player.play()

func _on_music_finished() -> void:
	if is_inside_tree() and not _is_starting_game and music_player != null and music_player.stream != null:
		music_player.play()

func _unhandled_input(event: InputEvent) -> void:
	if _is_starting_game:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK:
			get_viewport().set_input_as_handled()
			quit_game()

func quit_game() -> void:
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()
	get_tree().quit()

func _on_button_game_pressed() -> void:
	if _is_starting_game:
		return
	_is_starting_game = true

	if btn_new_game != null:
		btn_new_game.disabled = true
	if btn_exit != null:
		btn_exit.disabled = true

	if music_player != null and music_player.playing:
		if _music_tween and _music_tween.is_valid():
			_music_tween.kill()
		_music_tween = create_tween()
		_music_tween.tween_property(music_player, "volume_db", -80.0, MUSIC_FADE_OUT_DURATION) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_IN)
		await _music_tween.finished
		if not is_inside_tree():
			return
		music_player.stop()

	get_tree().call_deferred("change_scene_to_file", GAME_SCENE_PATH)

func _on_button_exit_pressed() -> void:
	if _is_starting_game:
		return
	get_tree().quit()
