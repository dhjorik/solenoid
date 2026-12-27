extends CharacterBody2D

@export_group("Drag (Mouse e Touch)")
@export var drag_max_speed: float = 1600.0
@export var drag_responsiveness: float = 28.0
@export var drag_deadzone: float = 1.5
@export var drag_snap_distance: float = 3.0

@export_group("Pulsanti e Tastiera")
@export var button_max_speed: float = 640.0
@export var button_acceleration: float = 2400.0
@export var button_deceleration: float = 3200.0
@export var button_turn_multiplier: float = 1.1

@export var max_speed: float = 760.0
@export var acceleration: float = 3200.0
@export var deceleration: float = 4200.0
@export var turn_multiplier: float = 1.2 # Spunto extra quando inverti direzione

@export_group("Arena e Limiti")
@export var arena_min_x: float = 270.0 # 200 (LeftWall) + 10 (spessore) + 60 (mezza racchetta)
@export var arena_max_x: float = 1010.0 # 1080 (RightWall) - 10 - 60
@export var drag_zone_min_x: float = 200.0
@export var drag_zone_max_x: float = 1080.0

@onready var sprite: Sprite2D = $Sprite2D # Assegna qui paddle_tesla.png

var hold_left: bool = false
var hold_right: bool = false

var _start_y: float
var _is_dragging: bool = false
var _active_touch_index: int = -1
var _drag_target_x: float = 0.0
var _electric_tween: Tween

func _ready() -> void:
	add_to_group("paddle")
	_start_y = global_position.y
	_drag_target_x = global_position.x

func trigger_electric_discharge() -> void:
	# Effetto visivo di scarica elettrica: flash azzurro/bianco neon intenso e ritorno
	if _electric_tween and _electric_tween.is_valid():
		_electric_tween.kill()
		
	if sprite:
		sprite.modulate = Color(2.5, 3.5, 5.0, 1.0) # Sovraesposizione elettrica neon
		_electric_tween = create_tween()
		# Micro-vibrazione elettrica rapida
		_electric_tween.tween_property(sprite, "modulate", Color(1.8, 2.8, 4.0, 1.0), 0.05)
		_electric_tween.tween_property(sprite, "modulate", Color(2.2, 3.2, 4.8, 1.0), 0.04)
		_electric_tween.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.18)

func set_left_pressed(pressed: bool) -> void:
	hold_left = pressed

func set_right_pressed(pressed: bool) -> void:
	hold_right = pressed

func _cancel_drag() -> void:
	_is_dragging = false
	_active_touch_index = -1

func _input(event: InputEvent) -> void:
	# --- TOUCH (Multitouch) ---
	if event is InputEventScreenTouch:
		if event.pressed:
			if _active_touch_index == -1 and _is_in_drag_zone(event.position.x):
				_active_touch_index = event.index
				_is_dragging = true
				_drag_target_x = clampf(event.position.x, arena_min_x, arena_max_x)
		elif event.index == _active_touch_index:
			_cancel_drag()
		return

	if event is InputEventScreenDrag:
		if event.index == _active_touch_index and _is_dragging:
			_drag_target_x = clampf(event.position.x, arena_min_x, arena_max_x)
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _is_in_drag_zone(event.position.x):
				_is_dragging = true
				_drag_target_x = clampf(event.position.x, arena_min_x, arena_max_x)
		else:
			_cancel_drag()
		return

	if event is InputEventMouseMotion and _is_dragging:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_drag_target_x = clampf(event.position.x, arena_min_x, arena_max_x)
		else:
			_cancel_drag()

func _is_in_drag_zone(x: float) -> bool:
	return x >= drag_zone_min_x and x <= drag_zone_max_x

func _physics_process(delta: float) -> void:
	var key_dir := 0.0
	if Input.is_key_pressed(KEY_LEFT):
		key_dir -= 1.0
	if Input.is_key_pressed(KEY_RIGHT):
		key_dir += 1.0

	# Se l'utente usa le frecce da tastiera, chiude l'eventuale drag mouse/touch
	if key_dir != 0.0 and _active_touch_index == -1:
		_is_dragging = false

	if _is_dragging:
		var diff := _drag_target_x - global_position.x
		if absf(diff) <= drag_deadzone:
			velocity.x = 0.0
			if absf(diff) <= drag_snap_distance:
				global_position.x = _drag_target_x
		else:
			var desired_vx := clampf(diff * drag_responsiveness, -drag_max_speed, drag_max_speed)
			velocity.x = lerpf(velocity.x, desired_vx, clampf(drag_responsiveness * delta, 0.0, 1.0))
	else:
		var btn_dir := 0.0
		if hold_left:
			btn_dir -= 1.0
		if hold_right:
			btn_dir += 1.0

		var direction := clampf(btn_dir + key_dir, -1.0, 1.0)
		var target_vx := direction * button_max_speed

		var rate := button_deceleration
		if direction != 0.0:
			var reversing := signf(velocity.x) != 0.0 and signf(velocity.x) != direction
			rate = button_acceleration * (button_turn_multiplier if reversing else 1.0)
		velocity.x = move_toward(velocity.x, target_vx, rate * delta)

	velocity.y = 0.0
	move_and_slide()

	if global_position.x <= arena_min_x:
		global_position.x = arena_min_x
		if velocity.x < 0.0:
			velocity.x = 0.0
	elif global_position.x >= arena_max_x:
		global_position.x = arena_max_x
		if velocity.x > 0.0:
			velocity.x = 0.0

	global_position.y = _start_y
