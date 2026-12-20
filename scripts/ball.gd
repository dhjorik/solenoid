extends CharacterBody2D

@export var speed: float = 520.0
var is_active: bool = false

func launch() -> void:
	is_active = true
	var random_dir = randf_range(-0.5, 0.5)
	velocity = Vector2(random_dir, -1.0).normalized() * speed

func stop() -> void:
	is_active = false
	velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if not is_active:
		return
	
	var collision = move_and_collide(velocity * delta)
	if collision:
		var collider = collision.get_collider()
		
		if collider.is_in_group("bricks"):
			velocity = velocity.bounce(collision.get_normal())
			get_parent().on_brick_hit(collider)
		elif collider.is_in_group("paddle"):
			# Effetto Arkanoid: l'angolo cambia in base a dove la palla colpisce il paddle
			var offset = (global_position.x - collider.global_position.x) / 60.0
			var dir = Vector2(clamp(offset, -0.8, 0.8), -1.0).normalized()
			velocity = dir * speed
		else:
			velocity = velocity.bounce(collision.get_normal())
