extends PlayerState

var air_control := 0.8

func enter():
	if $"../../Mesh/AnimationPlayer":
		$"../../Mesh/AnimationPlayer".speed_scale = 2.0
		$"../../Mesh/AnimationPlayer".play("Fall")


func attack():
	pass

func physics_update(delta):
	_check_transitions()

	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir = Vector3(input_dir.x, 0, input_dir.y)
	var cam_yaw = player.camera_pivot.global_rotation.y
	
	dir = dir.rotated(Vector3.UP, cam_yaw).normalized()
	player.move_dir = dir # Update movement vec for mesh rotation

	# AIR CONTROL
	if dir.length() > 0.01:
		player.velocity.x = move_toward(
			player.velocity.x,
			dir.x * player.walk_speed,
			player.acceleration * air_control * delta
		)

		player.velocity.z = move_toward(
			player.velocity.z,
			dir.z * player.walk_speed,
			player.acceleration * air_control * delta
		)


func _check_transitions():
	if Input.is_action_just_pressed("jump"):
		if player.jump_count < player.max_jumps:
			player.change_state("JumpState")
			return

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
	player.jump_count = 0
