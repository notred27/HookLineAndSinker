extends PlayerState

@onready var anim: AnimationPlayer = $"../../Mesh/AnimationPlayer"
@export var anchor_scene: PackedScene

var held_anchor: Node3D

func enter():
	# Add anchor weapon
	held_anchor = anchor_scene.instantiate()
	player.visual.get_node(
		"Armature/Skeleton3D/RightHand"
	).add_child(held_anchor)

	anim.play("Attack1")
	
	if not anim.animation_finished.is_connected(_on_animation_finished):
		anim.animation_finished.connect(_on_animation_finished)


func _on_animation_finished(anim_name: String):
	if anim_name == "Attack1":
		player.change_state("WalkState")
		
		
func exit():
	if is_instance_valid(held_anchor):
		held_anchor.queue_free()

	held_anchor = null

func physics_update(_delta):
	pass
	
	
func attack():
	pass
	
func throw():
	pass
