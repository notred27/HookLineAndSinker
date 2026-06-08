extends Camera3D

@export var spring_arm: Node3D
@export var lerp_power: float = 8.0

func _process(delta):
	var target = spring_arm.position

	# smooth only horizontal + controlled vertical (or none)
	position.x = lerp(position.x, target.x, lerp_power * delta)
	position.z = lerp(position.z, target.z, lerp_power * delta)
