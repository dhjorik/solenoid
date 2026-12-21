extends CharacterBody2D

@export var move_speed: float = 760.0
@export var arena_min_x: float = 270.0 # 200 (LeftWall) + 10 (spessore) + 60 (mezza racchetta)
@export var arena_max_x: float = 1010.0 # 1080 (RightWall) - 10 - 60

var hold_left: bool = false
var hold_right: bool = false
var _start_y: float

func _ready() -> void:
	add_to_group("paddle")
	_start_y = global_position.y

func set_left_pressed(pressed: bool) -> void:
	hold_left = pressed

func set_right_pressed(pressed: bool) -> void:
	hold_right = pressed

func _physics_process(delta: float) -> void:
	var direction := 0.0
	
	if hold_left:
		direction -= 1.0
	if hold_right:
		direction += 1.0
		
	# Debug / Desktop: frecce sinistra e destra
	if Input.is_key_pressed(KEY_LEFT):
		direction -= 1.0
	if Input.is_key_pressed(KEY_RIGHT):
		direction += 1.0
		
	direction = clamp(direction, -1.0, 1.0)
	velocity = Vector2(direction * move_speed, 0.0)
	move_and_slide()
	
	global_position.x = clamp(global_position.x, arena_min_x, arena_max_x)
	global_position.y = _start_y
