extends PlayerState

var air_control := 0.8
@export var air_acceleration := 15.0
@export var max_air_speed := 20.0


func enter():
	if $"../../Mesh/AnimationPlayer":
		$"../../Mesh/AnimationPlayer".speed_scale = 2.0
		$"../../Mesh/AnimationPlayer".play("Fall")


func attack():
	pass

func physics_update(delta):
	_check_transitions()

	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis = player.get_move_basis()
	var dir = Vector3(input_dir.x, 0, input_dir.y)
	dir = basis * dir
	player.move_dir = dir # Update movement vec for mesh rotation

	# AIR CONTROL
	if dir.length() > 0.01:
		var horizontal_vel = Vector3(
			player.velocity.x,
			0,
			player.velocity.z
		)

		var speed_in_dir = horizontal_vel.dot(dir)

		var accel_amount = air_acceleration * delta

		if speed_in_dir < max_air_speed:
			player.velocity += dir * accel_amount


func _check_transitions():
	if Input.is_action_just_pressed("jump"):

		# First jump with buffer
		if player.jump_count == 0 and (player.coyote_timer > 0):
			player.change_state("JumpState")
			return
			
		elif player.jump_count >= 1 and player.jump_count < player.max_jumps:
			player.change_state("JumpState")
			return
			
		# Buffer next jump if out of jumps
		elif player.jump_count >= player.max_jumps:
			player.jump_buffer_timer = player.jump_buffer
			

	if Input.is_action_just_pressed("anchor"):
		player.fire_anchor()

	# LANDING
	if player.is_on_floor():
		player.change_state("WalkState")
		return
		
	if Input.is_action_just_pressed("slide"):
		player.change_state("DiveState")
		return
		
	if player.can_grab_ledge():
		player.change_state("LedgeHangState")
		return
		
		
	if Input.is_action_just_pressed("attack"):
		player.change_state("FallAttackState")
		return

func exit():
	pass
