extends PlayerState


func enter():
	player.jump_count = 0
	
	if $"../../Mesh/AnimationPlayer":
		$"../../Mesh/AnimationPlayer".speed_scale = 3.0
		$"../../Mesh/AnimationPlayer".play("Walk")


func attack():
	pass
	
	
func physics_update(delta):
	_check_transitions()
	
	
	var input_dir = Input.get_vector("move_left","move_right","move_forward","move_back")

#	Transition to idle if player stops moving
	if input_dir == Vector2.ZERO:
		player.change_state("IdleState")
		return

	var basis = player.get_move_basis()
	var dir = Vector3(input_dir.x, 0, input_dir.y)
	dir = basis * dir

	# Update movement vec for mesh rotation
	player.move_dir = dir

	player.velocity.x = move_toward(player.velocity.x, dir.x * player.walk_speed, player.acceleration * delta)
	player.velocity.z = move_toward(player.velocity.z, dir.z * player.walk_speed, player.acceleration * delta)



func _check_transitions() -> void:
	# Jump buffer
	if player.jump_buffer_timer > 0.0:
		player.jump_buffer_timer = 0.0
		player.change_state("JumpState")
		
		
	if not player.is_on_floor():
		player.change_state("AirState")
		return
	
	# Jump
	if Input.is_action_just_pressed("sprint") and player.is_on_floor():
		player.change_state("RunState")
		return
	
	# Jump
	if Input.is_action_just_pressed("jump") and player.is_on_floor():
		player.change_state("JumpState")
		return

	# Slide 
	if Input.is_action_just_pressed("slide") and player.is_on_floor():
		player.change_state("SlideState")
		return

	# Anchor
	if Input.is_action_just_pressed("anchor"):
		player.fire_anchor()
		return
		
	if Input.is_action_just_pressed("attack"):
		player.change_state("WalkAttackState")
		return
