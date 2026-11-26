extends RigidBody3D

const SPEED: float = 20.0
const LIFETIME: float = 8.0

func _ready() -> void:
	await get_tree().create_timer(LIFETIME).timeout
	get_node("/root/Main").rpc("despawn_obj", get_meta("obj_id"))

func _physics_process(delta: float) -> void:
	linear_velocity = -global_transform.basis.z * SPEED

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player_body"):
		var collider_id = body.get_parent().peer_id
		if collider_id != get_meta("spawner_id"):
			print("Hit")
			get_node("/root/Main").rpc_id(1, "server_add_score", get_meta("spawner_id"))
	get_node("/root/Main").rpc("despawn_obj", get_meta("obj_id"))
