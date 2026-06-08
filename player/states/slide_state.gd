extends PlayerState

@export var steer_strength := 4.0

var slide_direction := Vector3.ZERO
var initial_slide_speed := 0.0

func enter():
	player.is_sliding = true
	player.slide_timer = player.slide_duration
	
	if $"../../Mesh/AnimationPlayer":
		$"../../Mesh/AnimationPlayer".speed_scale = 0.20
		$"../../Mesh/AnimationPlayer".play("Slide")

	# Capture horizontal movement direction
	slide_direction = player.velocity
	slide_direction.y = 0

	# Fallback if player isn't moving much
	if slide_direction.length() < 0.01:
		slide_direction = player.move_dir

	if slide_direction.length() > 0.01:
		slide_direction = slide_direction.normalized()

	# Preserve current speed and add boost
	var current_speed = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()

	initial_slide_speed = current_speed + player.slide_speed_boost

func attack():
	pass

func exit():
	player.is_sliding = false


func physics_update(delta):
	player.slide_timer -= delta
	_check_transitions(player.slide_timer)
	
	# LIMITED STEERING
	if player.move_dir.length() > 0.1:
		var desired_dir = player.move_dir.normalized()

		slide_direction = slide_direction.slerp(
			desired_dir,
			steer_strength * delta
		).normalized()

	# SPEED CURVE
	var progress = 1.0 - (
		player.slide_timer / player.slide_duration
	)

	var current_speed = lerp(
		initial_slide_speed,
		player.walk_speed,
		progress
	)

	player.velocity.x = slide_direction.x * current_speed
	player.velocity.z = slide_direction.z * current_speed



func _check_transitions(timer: float) -> void:
	# Exit if timer finished
	if player.slide_timer <= 0:
		player.is_sliding = false
		
		if player.is_on_floor():
			player.change_state("WalkState")
			return
		else:
			player.change_state("AirState")
			return
	
	# Jump
	if Input.is_action_just_pressed("jump"):
		player.change_state("JumpState")
		return

	# Throw?
	#if Input.is_action_just_pressed("anchor"):
		#player.fire_anchor()
		#return
