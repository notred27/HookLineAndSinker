extends PlayerState

@export var dive_speed := 20.0
@export var dive_forward_boost := 10.0

func enter():

	var forward = player.move_dir

	if forward.length() < 0.1:
		forward = -player.camera_pivot.global_basis.z
		forward.y = 0
		forward = forward.normalized()

	# launch downward and forward
	player.velocity.x = forward.x * dive_forward_boost
	player.velocity.z = forward.z * dive_forward_boost
	player.velocity.y = -dive_speed

	$"../../Mesh/AnimationPlayer".play("Dive")


func physics_update(delta):

	# maintain downward momentum
	player.velocity.y = min(
		player.velocity.y,
		-dive_speed
	)

	if player.is_on_floor():
		player.change_state("SlideState")
