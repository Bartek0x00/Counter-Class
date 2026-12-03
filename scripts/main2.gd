extends Node3D
class_name Draw

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	
func draw_vector3(v: Vector3, c: Color):
	var arrow := preload("res://scenes/arrow.tscn").instantiate()
	add_child(arrow)
	arrow.setup(v, c)

func draw_basis(b: Basis):
	draw_vector3(b.x, Color.RED)
	draw_vector3(b.y, Color.GREEN)
	draw_vector3(b.z, Color.BLUE)
	
func draw_transform3d(t: Transform3D):
	draw_vector3(t.origin, Color.YELLOW)
	draw_basis(t.basis)
