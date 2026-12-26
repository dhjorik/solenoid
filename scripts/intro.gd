extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const INTRO_VIDEO_PATH := "res://assets/video/solenoid_intro.ogv"

@onready var video_player: VideoStreamPlayer = $VideoStreamPlayer

var _is_transitioning: bool = false

func _ready() -> void:
	# Se l'intro è già stata mostrata in questa sessione, salta subito al menu
	if AppState.intro_played:
		get_tree().call_deferred("change_scene_to_file", MAIN_MENU_SCENE)
		return

	AppState.intro_played = true

	if ResourceLoader.exists(INTRO_VIDEO_PATH):
		var stream := load(INTRO_VIDEO_PATH)
		if stream is VideoStream:
			video_player.stream = stream
			video_player.finished.connect(_go_to_main_menu)
			video_player.play()
			return

	# Fallback sicuro se il file video non è ancora presente
	get_tree().call_deferred("change_scene_to_file", MAIN_MENU_SCENE)

func _unhandled_input(event: InputEvent) -> void:
	if _is_transitioning:
		return

	var skip := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		skip = true
	elif event is InputEventScreenTouch and event.pressed:
		skip = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE, KEY_BACK, KEY_SPACE, KEY_ENTER]:
			skip = true

	if skip:
		get_viewport().set_input_as_handled()
		_go_to_main_menu()

func _go_to_main_menu() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	if video_player.is_playing():
		video_player.stop()
	get_tree().call_deferred("change_scene_to_file", MAIN_MENU_SCENE)
