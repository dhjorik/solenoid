extends CharacterBody2D

@export var speed: float = 520.0
@export var launch_delay: float = 1.0
@export var paddle_rehit_cooldown: float = 0.06

var is_active: bool = false
var _launch_token: int = 0
var _paddle_cooldown: float = 0.0

func launch(delay: float = -1.0) -> void:
	var wait_time := launch_delay if delay < 0.0 else delay
	stop()
	_launch_token += 1
	var current_token := _launch_token
	
	if wait_time <= 0.0:
		_start_movement()
		return
	
	await get_tree().create_timer(wait_time).timeout
	
	# Evita partenze duplicate se nel frattempo la scena è cambiata o c'è stato un nuovo reset
	if not is_inside_tree() or current_token != _launch_token:
		return
	
	_start_movement()
	
func _start_movement() -> void:
	is_active = true
	_paddle_cooldown = 0.0
	var random_dir := randf_range(-0.5, 0.5)
	velocity = Vector2(random_dir, -1.0).normalized() * speed

func stop() -> void:
	_launch_token += 1
	is_active = false
	_paddle_cooldown = 0.0
	velocity = Vector2.ZERO

func _get_shape_half_extent(node: Node2D, axis: String) -> float:
	var shape_node := node.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return 12.0
	
	if shape_node.shape is CircleShape2D:
		return (shape_node.shape as CircleShape2D).radius
	if shape_node.shape is RectangleShape2D:
		var size := (shape_node.shape as RectangleShape2D).size
		return size.x * 0.5 if axis == "x" else size.y * 0.5
	return 12.0
	
func _physics_process(delta: float) -> void:
	if not is_active:
		return
	
	if _paddle_cooldown > 0.0:
		_paddle_cooldown = maxf(0.0, _paddle_cooldown - delta)

	var collision = move_and_collide(velocity * delta)
	if collision == null:
		return

	var collider = collision.get_collider()
	if collider is Node and collider.is_in_group("bricks"):
		velocity = velocity.bounce(collision.get_normal()).normalized() * speed
		# Piccola spinta fuori dal mattone per evitare ri-contatti immediati
		global_position += collision.get_normal() * 1.5
		get_parent().on_brick_hit(collider)
	elif collider is Node2D and collider.is_in_group("paddle"):
		if _paddle_cooldown > 0.0:
			return
		_paddle_cooldown = paddle_rehit_cooldown
		
		var paddle_node := collider as Node2D
		var paddle_half_w := maxf(_get_shape_half_extent(paddle_node, "x"), 1.0)
		var paddle_half_h := _get_shape_half_extent(paddle_node, "y")
		var ball_radius := _get_shape_half_extent(self, "y")
		
		# Separazione netta sopra il Paddle (evita incastro e doppia collisione)
		var safe_y := paddle_node.global_position.y - paddle_half_h - ball_radius - 2.0
		if global_position.y > safe_y:
			global_position.y = safe_y
		
		var offset := (global_position.x - paddle_node.global_position.x) / paddle_half_w
		var dir := Vector2(clamp(offset, -0.8, 0.8), -1.0).normalized()
		velocity = dir * speed
	else:
		var normal := collision.get_normal()
		velocity = velocity.bounce(normal).normalized() * speed
		global_position += normal * 1.5
