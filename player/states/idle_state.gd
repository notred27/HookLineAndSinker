extends PlayerState

func enter():
	player.jump_count = 0
	
	if $"../../Mesh/AnimationPlayer":
		$"../../Mesh/AnimationPlayer".play("Idle")


func attack():
	pass
	
	
func physics_update(delta):
	
	# Jump buffer
	if player.jump_buffer_timer > 0.0:
		player.jump_buffer_timer = 0.0
		player.change_state("JumpState")
	
	# Listen for movement
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	# Transition to walk
	if input_dir != Vector2.ZERO:
		player.change_state("WalkState")
		return

	# Transition to jump
	if Input.is_action_just_pressed("jump") and player.is_on_floor():
		player.change_state("JumpState")
		return
		
	if Input.is_action_just_pressed("attack"):
		player.change_state("WalkAttackState")
		return

	# Trigger anchor throw
	if Input.is_action_just_pressed("anchor"):
		player.fire_anchor()


	# Friction
	player.velocity.x = move_toward(player.velocity.x, 0, player.deceleration * delta)
	player.velocity.z = move_toward(player.velocity.z, 0, player.deceleration * delta)
