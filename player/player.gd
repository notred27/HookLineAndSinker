extends CharacterBody3D

@onready var states = $States
@onready var camera_pivot = $CameraPivot
@onready var visual: Node3D = $Mesh



@export var turn_speed := 12.0
@export var walk_speed := 5.5
@export var run_speed := 5.5
@export var acceleration := 20.0
@export var deceleration := 25.0


@export var gravity := 10.0

@export var fall_gravity := 25.0
@export var jump_gravity := 18.0


@export var jump_height := 5.0

var jump_velocity = sqrt(2.0 * gravity * jump_height)
var jump_requested = false

var move_dir := Vector3.ZERO

var jump_count := 0
var max_jumps := 2



# SLIDE

var is_sliding := false
var slide_timer := 0.0


@export var slide_duration := 0.8
@export var slide_speed_boost := 4.0


@onready var state_label: Label = $UI/StateLabel
@onready var vel_label: Label = $UI/VelocityLabel

# ANCHOR
@export var anchor_scene: PackedScene


var anchor: Node3D
var rope_length := 5.0
var max_rope_length := 5.0
var min_rope_length := 1.0


# Hanging
@onready var chest_cast = $Mesh/ShapeCastLedge
@onready var head_cast = $Mesh/HeadCast

var ledge_position := Vector3.ZERO
var ledge_normal := Vector3.ZERO



var current_state: PlayerState

func _ready():
	change_state("WalkState")

	

func _physics_process(delta):
	
	chest_cast.force_shapecast_update()
	head_cast.force_shapecast_update()
	
	
	
	apply_gravity(delta)
	current_state.physics_update(delta)
	rotate_visual(delta)
	
	apply_rope_physics(delta)
	move_and_slide()
	
	if Input.is_action_just_pressed("attack"):
		current_state.attack()
		
	if vel_label:
		vel_label.text = str(move_dir)

	if Input.is_action_just_pressed("increase_rope_length"):
		if rope_length < max_rope_length:
			rope_length += 1
			$UI/HandIcon.position.y += 40
			
		else:
			anchor = null
			$UI/HandIcon.position.y += 40
			
		
	if Input.is_action_just_pressed("decrease_rope_length"):
		if rope_length > min_rope_length:
			rope_length -= 1
			$UI/HandIcon.position.y -= 40


	


func change_state(state_name: String):
	if current_state:
		current_state.exit()

	var next_state = states.get_node_or_null(state_name)

	if next_state == null:
		push_error("State not found: " + state_name)
		return

	current_state = next_state
	current_state.player = self
	current_state.enter()

	if state_label:
		state_label.text = "Current State: " + state_name





func apply_gravity(delta):
	if is_on_floor():
		return

	if velocity.y > 0:
		# rising (lighter gravity)
		velocity.y -= jump_gravity * delta
	else:
		# falling (heavier gravity = less floaty)
		velocity.y -= fall_gravity * delta



# -------------------------
# VISUAL ROTATION ONLY
# -------------------------
func rotate_visual(delta):
	if move_dir.length() < 0.01:
		return

	var target_angle = atan2(move_dir.x, move_dir.z)

	visual.rotation.y = lerp_angle(
		visual.rotation.y,
		target_angle,
		turn_speed * delta
	)



func fire_anchor():
	
	if anchor:
		return 
		
	anchor = anchor_scene.instantiate()
	rope_length = max_rope_length
	$UI/HandIcon.position.y = 600

	get_tree().current_scene.add_child(anchor)

	anchor.global_position = global_position + Vector3.UP

	var forward = -camera_pivot.global_basis.z

	var inherited = velocity

	if inherited.y < 0:
		inherited.y = 0


	anchor.launch(forward, inherited)




func apply_rope_physics(delta):

	if anchor == null:
		return

	var to_anchor = global_position - anchor.global_position
	var distance = to_anchor.length()

	if distance == 0:
		return

	var dir = to_anchor / distance

	# -------------------------
	# SLACK ROPE = NO EFFECT
	# -------------------------
	if distance <= rope_length:
		return

	# -------------------------
	# TENSION ONLY
	# -------------------------
	var excess = distance - rope_length

	# positional correction (prevents stretching beyond limit)
	global_position -= dir * excess

	# only remove outward velocity (not full swing kill)
	var outward_speed = velocity.dot(dir)
	if outward_speed > 0:
		velocity -= dir * outward_speed
		
		
		
func can_grab_ledge():

	if is_on_floor():
		return false

	if velocity.y > 0:
		return false

	chest_cast.force_shapecast_update()
	head_cast.force_shapecast_update()

	if chest_cast.is_colliding() and !head_cast.is_colliding():

		ledge_position = chest_cast.get_collision_point(0)

		ledge_normal = chest_cast.get_collision_normal(0)

		return true

	return false
