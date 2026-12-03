extends Node3D

signal capture_tag

var peer_id: int = -1
var is_local: bool = false
var is_also_client: bool = true

var _sync_timer: float = 0.0
var _sync_interval: float = 0.020

var _geo_id: int = 0
var _geo_timer: float = 0.0
var _geo_interval: float = 0.250

var _spawn_timer: float = 0.0
var _spawn_interval: float = 0.200

var _height_timer: float = 0.0
var _height_interval: float = 0.200

var left_hand: XRController3D
var right_hand: XRController3D

var MOCK_PLAYER: PackedScene = preload("res://scenes/player_mock.tscn")

var udp: PacketPeerUDP = PacketPeerUDP.new()

var _cam_feeds: Array[CameraFeed] = []

var cam_texs: Array[CameraTexture] = []

var detector: AprilTagDetector

var _is_tag_capturing = false

func _on_capture_tag() -> void:
	if _is_tag_capturing:
		return
	_is_tag_capturing = true
	
	#XRToolsUserSettings.player_height = 1.3
	#get_node("PlayerBody").player_calibrate_height = true
	
	_cam_feeds[0].feed_is_active = true
	_cam_feeds[1].feed_is_active = true
	
	await _cam_feeds[1].frame_changed
	
	var detections := [
		detector.detect(cam_texs[0].get_image()),
		detector.detect(cam_texs[1].get_image())
	]
	
	if (len(detections[0]) > 0) and (len(detections[1]) > 0):
		#var avg_left := AprilTagUtils.get_avg_edge_len(detections[0][0].pixel_corners)
		#var avg_right := AprilTagUtils.get_avg_edge_len(detections[1][0].pixel_corners)
		#print("px size:" + str(avg_left))
		#get_node("Label3D").text = str(avg_left) + " " + str(avg_right)
		#print(get_node("Label3D").text)
		#var t := detections[0].get_pose_transform(TAG_SIZE, FX, FY, CX, CY)
		var distance_left := AprilTagUtils.estimate_distance(detections[0][0].pixel_corners) / 100
		#var distance_right := AprilTagUtils.estimate_distance(detections[1][0].pixel_corners)
		
		#print(str(distance_left) + " " + str(distance_right))
		#var distance := (distance_left + distance_right) / 2.0
		var node = get_node("/root/Main/School302/Tag" + str(detections[0][0].id))
		if node != null or node == null:
			var body = get_node("PlayerBody")
			#var new_pos: Vector3 = node.global_position + (node.global_transform.basis.z.normalized() * (distance / 100))
			#global_position.x = new_pos.x
			#global_position.z = new_pos.z
			#new_pos.y = body.global_position.y
			#body.teleport(Transform3D(body.basis, new_pos))
			#var trigger = preload("res://scenes/trigger_2.tscn").instantiate()
			#trigger.global_position = node.global_position + (node.global_transform.basis.z.normalized() * (distance / 100))
			#var target_direction = -node.global_transform.basis.z
			#var target_angle = atan2(-target_direction.x, -target_direction.z)
			#trigger.rotation.y = -target_angle
			#get_node("/root/Main").add_child(trigger)
			#var body_direction = -body.global_transform.basis.z
			#var body_angle = atan2(-body_direction.x, -body_direction.z)
			#body.rotate_player(-wrapf(target_angle - body_angle, -PI, PI))
			
			#var anchor := preload("res://scenes/anchor.tscn").instantiate()
			#anchor.global_position = node.global_position + (Vector3.LEFT * (distance  / 100))
			#get_node("/root/Main").add_child(anchor)
			
			var left_t = detections[0][0].get_pose_transform(0.205, 858.733, 858.733, 638.506, 640.304)
			#var right_t = detections[1][0].get_pose_transform(0.205, 854.971, 854.971, 636.924, 639.523)
			#var d := Draw.new()
			#get_node("/root/Main").add_child(d)
			#d.draw_vector3(left_t.origin, Color.AQUA)
			body.teleport(Transform3D(body.global_transform.basis, Vector3(left_t.origin.x, body.global_transform.origin.y, left_t.origin.z).rotated(Vector3.UP, deg_to_rad(90.0))))
			var c_gp = get_node("XRCamera3D").global_position
			var c_b_z = get_node("XRCamera3D").global_transform.basis.z
			var to_origin := Vector3(-c_gp.x, 0.0, -c_gp.z).normalized()
			var forward := Vector3(-c_b_z.x, 0, -c_b_z.z).normalized()
			body.rotate_player(forward.signed_angle_to(to_origin, Vector3.UP))
			
			left_t.origin *= (distance_left / left_t.origin.length())
			
			XRToolsUserSettings.player_height = (left_t.origin.y + 0.1)
			print(XRToolsUserSettings.player_height)
			print(sqrt(pow(distance_left, 2.0) - pow(left_t.origin.y, 2.0)))
			print(distance_left)
			get_node("PlayerBody").player_calibrate_height = true
			#var new_o: Vector3 = left_t.origin.normalized()
			#new_o.y = 1 - new_o.y
			#new_o *= (left_t.origin.x / new_o.x)
			#get_node("/root/Main/Spawn/Stozek").look_at(get_node("/root/Main/Spawn/Stozek").global_position + new_o.rotated(Vector3.UP, deg_to_rad(-90.0)))
			#get_node("/root/Main/Spawn/Stozek").scale.y = left_t.origin.length()
	_cam_feeds[0].feed_is_active = false
	_cam_feeds[1].feed_is_active = false
	
	_is_tag_capturing = false

func _on_camera_feeds_updated() -> void:
	if len(_cam_feeds) != 0:
		return
	
	if CameraServer.get_feed_count() < 3:
		return
	
	for i in range(2):
		_cam_feeds.append(CameraServer.get_feed(i + 1))
		_cam_feeds[i].feed_is_active = false
		_cam_feeds[i].set_format(len(_cam_feeds[i].formats) - 1, {})
		_cam_feeds[i].feed_is_active = true
	
		cam_texs.append(CameraTexture.new())
		cam_texs[i].camera_feed_id = _cam_feeds[i].get_id()
		cam_texs[i].camera_is_active = true
		cam_texs[i].which_feed = CameraServer.FEED_RGBA_IMAGE
	
	capture_tag.connect(_on_capture_tag)

func _set_points(points: Dictionary):
	get_node("XRCamera3D/Label3D").text = ""
	for k in points.keys():
		get_node("XRCamera3D/Label3D").text += "{0}: {1}\n".format([k, points[k]])

func _ready() -> void:
	CameraServer.camera_feeds_updated.connect(_on_camera_feeds_updated)
	CameraServer.monitoring_feeds = true
	
	detector = AprilTagDetector.new()
	var family := AprilTagFamily.new()
	family.set_type(AprilTagFamily.TAG_STANDARD_41H12)
	detector.add_family(family)
	
	_on_camera_feeds_updated()
	
	#udp.set_dest_address("192.168.0.249", 9000)
	_geo_id = randi_range(0, UINT16_MAX)
	
	left_hand = get_node("LeftHand")
	right_hand = get_node("RightHand")
	
	if is_local:
		pass
		#get_node("/root/Main").set_score.connect(_set_score)
	else:
		for c in get_children():
			c.queue_free()
		var mock_player = MOCK_PLAYER.instantiate()
		add_child(mock_player)

func _on_load_failed(uuid: String, custom_data: Dictionary, location: int):
	print(uuid, custom_data, location)

func _process(delta: float) -> void:
	if not is_local:
		return

	_spawn_timer += delta
	if _spawn_timer >= _spawn_interval:
		_spawn_timer = 0.0
		if left_hand.is_button_pressed("ax_button"):
			get_node("/root/Main").rpc_id(1, "server_spawn_obj", Main.ObjType.BALL)
		if left_hand.is_button_pressed("by_button"):
			#get_node("Label3D").text += "B/Y clicked. "
			capture_tag.emit()
		if right_hand.is_button_pressed("ax_button"):
			get_node("/root/Main").rpc_id(1, "server_spawn_obj", multiplayer.get_unique_id(), Main.ObjType.ROCKET, Transform3D(right_hand.global_transform))


func _physics_process(delta: float) -> void:
	if not is_local:
		return
	
	#if left_hinge.global_position.x > left_palm.global_position.x:
		#left_hinge.global_position.x = lerp(left_hinge.global_position.x, left_palm.global_position.x, 1.0)
	#else:
		#left_hinge.global_position = lerp(left_hinge.global_position, left_palm.global_position + (left_palm.global_basis * Vector3(0.0 , -1.0, 1.0)), 1.0)
	
	_sync_timer += delta
	_height_timer += delta
	
	#get_node("Label3D").text = "{0} {1}".format([get_node("PlayerBody").player_height_offset, get_node("XRCamera3D").transform.origin.y])
	if _sync_timer >= _sync_interval:
		_sync_timer = 0.0
		var snapshot = {
			"p": get_node("PlayerBody").global_transform,
			"lh": left_hand.global_transform,
			"rh": right_hand.global_transform,
			"c": get_node("XRCamera3D").global_transform
		}
		get_parent().rpc_id(1, "server_sync_player", multiplayer.get_unique_id(), snapshot)
		
	if _height_timer >= _height_interval:
		_height_timer = 0.0
		#get_node("PlayerBody").player_calibrate_height = true

@rpc("authority", "call_local", "unreliable_ordered")
func client_sync_player(peer_id: int, state: Dictionary) -> void:
	if peer_id == multiplayer.get_unique_id():
		return
	var tmp_players = get_parent().players
	if not tmp_players.has(peer_id):
		return
	var player_mock = tmp_players[peer_id].get_node("PlayerMock")
	player_mock.global_transform = state["p"]
	player_mock.get_node("MockLeftHand").global_transform = state["lh"]
	player_mock.get_node("MockRightHand").global_transform = state["rh"]
	player_mock.get_node("CameraMock").global_transform = state["c"]
