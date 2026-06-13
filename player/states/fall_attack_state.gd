extends PlayerState

@onready var anim: AnimationPlayer = $"../../Mesh/AnimationPlayer"
@export var anchor_scene: PackedScene
var held_anchor: Node3D

func enter():
	
	held_anchor = anchor_scene.instantiate()
	player.visual.get_node(
		"Armature/Skeleton3D/RightHand"
	).add_child(held_anchor)


	anim.play("Dive")



func physics_update(_delta):
	if player.is_on_floor():
		player.change_state("WalkState")


func exit():
	if is_instance_valid(held_anchor):
		held_anchor.queue_free()

	held_anchor = null
