extends Area3D

@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready():
	#body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _on_area_entered(area):

	# Check if collider is on layer 4
	if area.collision_layer & (1 << 3):

		var mat = mesh.get_active_material(0).duplicate()

		mesh.set_surface_override_material(0, mat)

		mat.albedo_color = Color.RED


func _on_area_exited(area):
	if area.collision_layer & (1 << 3):

		var mat = mesh.get_active_material(0).duplicate()

		mesh.set_surface_override_material(0, mat)

		mat.albedo_color = Color.WHITE
