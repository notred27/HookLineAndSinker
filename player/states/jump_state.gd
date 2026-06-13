extends PlayerState

@onready var anim: AnimationPlayer = $"../../Mesh/AnimationPlayer"

func enter():
	player.jump_count += 1
	player.velocity.y = player.jump_velocity

	anim.speed_scale = 3.0
	anim.play("Jump")

	if not anim.animation_finished.is_connected(_on_jump_animation_finished):
		anim.animation_finished.connect(_on_jump_animation_finished)


func physics_update(_delta):
	if player.can_grab_ledge():
		anim.stop()
		player.change_state("LedgeHangState")
		return
	

func _on_jump_animation_finished(anim_name: String):
	if anim_name == "Jump":
		player.change_state("AirState")

func exit():
	if anim.animation_finished.is_connected(_on_jump_animation_finished):
		anim.animation_finished.disconnect(_on_jump_animation_finished)
