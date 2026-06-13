extends PlayerState

func enter():
	player.jump_count = 0
	player.velocity = Vector3.ZERO

	if $"../../Mesh/AnimationPlayer":
		$"../../Mesh/AnimationPlayer".play("Hang")


func physics_update(_delta):

	var offset = player.ledge_normal * 0.01
	offset.y -= 0.5

	player.global_position = player.ledge_position + offset

	player.velocity = Vector3.ZERO

	if Input.is_action_just_pressed("jump"):
		player.change_state("JumpState")

	if Input.is_action_just_pressed("move_back"):
		player.change_state("AirState")
