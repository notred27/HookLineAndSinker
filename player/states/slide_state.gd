extends PlayerState

@export var slide_friction := 8.0
@export var steering_turn_speed := 4.0
@export var steering_acceleration := 2.0

var drift_strength := 100.0
var slide_direction := Vector3.ZERO

func enter():
	player.jump_count = 0
	player.is_sliding = true
	player.slide_timer = player.slide_duration

	if $"../../Mesh/AnimationPlayer":
		$"../../Mesh/AnimationPlayer".speed_scale = 0.20
		$"../../Mesh/AnimationPlayer".play("Slide")

	# Determine slide direction from current momentum
	slide_direction = player.velocity
	slide_direction.y = 0

	# Fallback if nearly stationary
	if slide_direction.length() < 0.01:
		slide_direction = player.move_dir

	if slide_direction.length() > 0.01:
		slide_direction = slide_direction.normalized()

	# Add boost WITHOUT replacing momentum
	player.velocity += slide_direction * player.slide_speed_boost


func attack():
	pass


func exit():
	player.is_sliding = false


func physics_update(delta):
	player.slide_timer -= delta

	_check_transitions()

	# --------------------------------
	# LIMITED STEERING
	# --------------------------------
	if player.move_dir.length() > 0.1:

		var desired_dir = player.move_dir.normalized()

		# Rotate slide direction gradually
		slide_direction = slide_direction.slerp(
			desired_dir,
			steering_turn_speed * delta
		).normalized()

		# Small steering force
		player.velocity += (
			desired_dir
			* steering_acceleration
			* delta
		)

	# --------------------------------
	# FRICTION
	# --------------------------------
	var horizontal = Vector3(
		player.velocity.x,
		0,
		player.velocity.z
	)

	horizontal = horizontal.move_toward(
		Vector3.ZERO,
		slide_friction * delta
	)

	player.velocity.x = horizontal.x
	player.velocity.z = horizontal.z

	# Keep facing movement direction
	if horizontal.length() > 0.1:
		slide_direction = horizontal.normalized()
		
		
	if Input.is_action_pressed("anchor"):
		var direction_input = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		apply_side_drift(delta, direction_input)
		

func apply_side_drift(delta, direction_input: float):
	if abs(direction_input) < 0.01:
		return

	var forward = player.velocity
	forward.y = 0

	if forward.length() < 0.01:
		forward = -player.global_transform.basis.z

	forward = forward.normalized()

	var right = forward.cross(Vector3.UP).normalized()

	player.velocity += right * direction_input * drift_strength * delta
	
	
func _check_transitions():

	# Timer ended
	if player.slide_timer <= 0:

		if player.is_on_floor():
			player.change_state("WalkState")
		else:
			player.change_state("AirState")

		return

	# Jump cancel
	if Input.is_action_just_pressed("jump"):
		player.change_state("JumpState")
		return

	# Optional: leave slide when nearly stopped
	var speed = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()

	if speed < player.walk_speed * 0.5:

		if player.is_on_floor():
			player.change_state("WalkState")
		else:
			player.change_state("AirState")
			
			
