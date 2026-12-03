extends Node3D

func setup(dir: Vector3, color: Color):
	look_at_from_position(global_position, dir)
	global_transform.basis.z *= (dir.length() / 0.3)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	get_node("MeshInstance3D").material_override = mat
	get_node("MeshInstance3D2").material_override = mat
