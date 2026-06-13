extends CharacterBody3D

@export var speed := 50.0
@export var gravity := 40.0

var landed: bool = false


	
func launch(direction: Vector3, inherited_velocity: Vector3):
	# IMPORTANT: don't force upward bias unless you want arc
	direction.y = 1

	velocity = direction.normalized() * speed + inherited_velocity

	# optional small arc feel (safe way)
	velocity.y += 5.0

func _physics_process(delta):
	velocity.y -= gravity * delta

	move_and_slide()

	# stop when hitting anything
	if is_on_floor():
		velocity = Vector3.ZERO
		landed = true


func _on_pickup_area_body_entered(_body: Node3D) -> void:
	if landed:
		queue_free()
