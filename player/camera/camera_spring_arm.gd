extends Node3D

@export var mouse_sense: float = 0.005
@export var player: CharacterBody3D
@export_range(-90.0, 0.0, 0.1, "radians_as_degrees") var min_vertical_angle: float = -PI/2
@export_range(0.0, 90.0, 0.1, "radians_as_degrees") var max_vertical_angle: float = PI/4

@export var follow_speed := 12.0
@export var y_follow_speed := 6.0

@export var y_offset := 2.6


@onready var spring_arm: SpringArm3D = $SpringArm3D


var target_pitch := 0.0
var target_y := 0.0
@export var y_margin := 0.2
@export var stick_sensitivity := 5.5
@export var stick_deadzone := 0.15

@export var base_fov := 75.0
@export var max_fov := 95.0
@export var fov_speed := 5.0


func _ready() -> void:
	target_y = global_position.y
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event):
	if event is InputEventMouseMotion:

		rotation.y -= event.relative.x * mouse_sense
		rotation.y = wrapf(rotation.y, 0.0, TAU)

		target_pitch -= event.relative.y * mouse_sense
		target_pitch = clamp(target_pitch, min_vertical_angle, max_vertical_angle)


func _physics_process(delta):
	if $Camera3D == null or not $Camera3D.is_inside_tree():
		return
		
	if player == null:
		return
		
	var speed = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()

	var target_fov = base_fov + speed

	target_fov = clamp(
		target_fov,
		base_fov,
		max_fov
	)

	$Camera3D.fov = lerp(
		$Camera3D.fov,
		target_fov,
		fov_speed * delta
	)
	
	spring_arm.spring_length = lerp(
		spring_arm.spring_length,
		4.0 + speed * 0.05,
		5.0 * delta
	)
		
	# Controller cam settings
	var look_input = Input.get_vector(
		"look_left",
		"look_right",
		"look_up",
		"look_down"
	)

	# Deadzone
	if look_input.length() > stick_deadzone:

		# Yaw
		rotation.y -= look_input.x * stick_sensitivity * delta

		# Pitch
		target_pitch -= look_input.y * stick_sensitivity * delta

		target_pitch = clamp(
			target_pitch,
			min_vertical_angle,
			max_vertical_angle
		)


	var target = player.global_position
	target.y += y_offset

	global_position.x = lerp(global_position.x, target.x, follow_speed * delta)
	global_position.z = lerp(global_position.z, target.z, follow_speed * delta)

	# lock Y (prevents jump camera movement)
	var screen_pos = $Camera3D.unproject_position(player.global_position)
	var viewport = get_viewport().get_visible_rect().size

	var ndc_y = screen_pos.y / viewport.y

	# Only adjust Y if player leaves safe zone
	if ndc_y < y_margin or ndc_y > (1.0 - y_margin):
		target_y = target.y

	# Smooth Y toward target only when needed
	global_position.y = lerp(
		global_position.y,
		target_y,
		y_follow_speed * delta
	)
	

	# smooth pitch
	rotation.x = lerp(rotation.x, target_pitch, 12.0 * delta)
