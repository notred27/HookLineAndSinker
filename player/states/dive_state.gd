extends PlayerState

@export var dive_speed := 9.0
@export var dive_forward_boost := 2.0

func enter():

	var forward = player.move_dir

	if forward.length() < 0.1:
		forward = -player.camera_rig.global_basis.z
		forward.y = 0
		forward = forward.normalized()

	# preserve existing horizontal speed
	player.velocity += forward * dive_forward_boost

	# force downward velocity
	player.velocity.y = -dive_speed

	$"../../Mesh/AnimationPlayer".speed_scale = 1.0
	$"../../Mesh/AnimationPlayer".play("Dive")


func physics_update(_delta):

	# maintain downward momentum
	player.velocity.y -= player.gravity * 2.0 * _delta

	if player.is_on_floor():
		player.change_state("SlideState")
