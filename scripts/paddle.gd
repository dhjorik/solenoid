extends CharacterBody2D

@export var smooth_speed: float = 18.0
var target_x: float

func _ready() -> void:
	target_x = global_position.x
	add_to_group("paddle")

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		target_x = event.position.x
	# Supporto mouse per testare comodamente su PC
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		target_x = event.position.x

func _physics_process(delta: float) -> void:
	global_position.x = lerp(global_position.x, target_x, smooth_speed * delta)
	global_position.x = clamp(global_position.x, 70.0, 650.0)
