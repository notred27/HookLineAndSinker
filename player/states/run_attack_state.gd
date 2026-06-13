extends PlayerState

@onready var anim: AnimationPlayer = $"../../Mesh/AnimationPlayer"
@export var anchor_scene: PackedScene

var held_anchor: Node3D

var spin_counter := 0



func enter():
	# Add anchor weapon
	held_anchor = anchor_scene.instantiate()
	player.visual.get_node(
		"Armature/Skeleton3D/RightHand"
	).add_child(held_anchor)



	spin_counter = 0
	anim.speed_scale = 2.6
	anim.play("Spin")
	
	if not anim.animation_finished.is_connected(_on_run_attack_animation_finished):
		anim.animation_finished.connect(_on_run_attack_animation_finished)




func physics_update(_delta):
	if Input.is_action_just_released("attack"):
		player.change_state("RunState")


func _on_run_attack_animation_finished(anim_name: String):
	if anim_name == "Spin":
		spin_counter += 1

		if spin_counter >= 3:
			player.change_state("WalkState")
		else:
			anim.play("Spin")
	
func exit():
	if is_instance_valid(held_anchor):
		held_anchor.queue_free()

	held_anchor = null
