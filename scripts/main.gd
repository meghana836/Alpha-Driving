extends Node3D

var car: CharacterBody3D
var camera: Camera3D
var hud: Label
var speed_label: Label
var mission_index := 0
var score := 0
var target_points := [
	Vector3(0, 0.05, -42),
	Vector3(35, 0.05, -75),
	Vector3(-32, 0.05, -112)
]
var target_marker: MeshInstance3D
var traffic_timer := 0.0
var traffic_cars: Array[MeshInstance3D] = []
var collision_cooldown := 0.0

func _ready() -> void:
	_build_world()
	_build_car()
	_build_camera()
	_build_ui()
	_set_target()

func _process(delta: float) -> void:
	if car == null:
		return
	var desired_camera_position := car.global_position + Vector3(0, 7, 12).rotated(Vector3.UP, car.rotation.y)
	camera.global_position = camera.global_position.lerp(desired_camera_position, delta * 4.0)
	camera.look_at(car.global_position + Vector3(0, 1, -2), Vector3.UP)
	speed_label.text = "SPEED  %03d km/h" % int(car.velocity.length() * 3.6)

	traffic_timer += delta
	collision_cooldown = maxf(0.0, collision_cooldown - delta)
	if traffic_timer > 3.0:
		traffic_timer = 0.0
		_spawn_traffic()
	_update_traffic(delta)

	if target_marker and car.global_position.distance_to(target_marker.global_position) < 5.0:
		score += 100
		mission_index = (mission_index + 1) % target_points.size()
		_set_target()
		hud.text = "CHECKPOINT COMPLETE  +100  |  SCORE %d" % score

func _build_world() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.86)
	environment.ambient_light_energy = 0.8
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.1
	add_child(sun)

	_add_box(self, Vector3(0, -0.6, -65), Vector3(180, 1, 260), Color(0.20, 0.48, 0.22), true)

	for z in [-20, -60, -100, -140]:
		_add_box(self, Vector3(0, -0.08, z), Vector3(18, 0.15, 38), Color(0.16, 0.17, 0.19), true)
		for x in [-7, 7]:
			for offset in range(-16, 17, 8):
				_add_box(self, Vector3(x, 0.02, z + offset), Vector3(0.16, 0.04, 2.8), Color(0.92, 0.88, 0.65), false)

	for x in [-45, -25, 25, 45]:
		_add_box(self, Vector3(x, -0.08, -75), Vector3(12, 0.15, 220), Color(0.16, 0.17, 0.19), true)

	for x in [-28, 28, -48, 48]:
		for z in range(-8, -160, -22):
			var height := randf_range(7.0, 18.0)
			var building_color: Color = [
				Color(0.73, 0.65, 0.53),
				Color(0.55, 0.65, 0.72),
				Color(0.72, 0.72, 0.67)
			].pick_random()
			_add_box(self, Vector3(x, height / 2.0, z), Vector3(randf_range(8.0, 13.0), height, randf_range(10.0, 15.0)), building_color, true)

func _add_box(parent: Node, pos: Vector3, size: Vector3, color: Color, collision: bool) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

	if collision:
		var static_body := StaticBody3D.new()
		static_body.position = pos
		var collision_shape := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision_shape.shape = shape
		static_body.add_child(collision_shape)
		add_child(static_body)
	return mesh_instance

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.position = Vector3(0, 0.8, 0)
	add_child(car)
	car.set_script(load("res://scripts/player_car.gd"))

	_add_box(car, Vector3(0, 0.25, 0), Vector3(1.8, 0.65, 3.4), Color(0.12, 0.42, 0.88), false)
	_add_box(car, Vector3(0, 0.82, -0.25), Vector3(1.45, 0.72, 1.65), Color(0.10, 0.18, 0.25), false)
	for x in [-0.95, 0.95]:
		for z in [-1.05, 1.05]:
			_add_box(car, Vector3(x, 0, z), Vector3(0.35, 0.55, 0.7), Color(0.035, 0.035, 0.04), false)

	var collision_shape := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.2, 3.4)
	collision_shape.shape = shape
	car.add_child(collision_shape)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 7, 12)
	camera.current = true
	add_child(camera)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.04, 0.07, 0.58)
	panel.position = Vector2(14, 14)
	panel.size = Vector2(310, 92)
	layer.add_child(panel)

	speed_label = Label.new()
	speed_label.position = Vector2(14, 8)
	speed_label.add_theme_font_size_override("font_size", 24)
	panel.add_child(speed_label)

	hud = Label.new()
	hud.text = "ALPHA DRIVING"
	hud.position = Vector2(14, 53)
	hud.add_theme_font_size_override("font_size", 15)
	panel.add_child(hud)

	var title := Label.new()
	title.text = "ALPHA DRIVING"
	title.position = Vector2(390, 12)
	title.add_theme_font_size_override("font_size", 22)
	layer.add_child(title)

	_make_control(layer, "◀", Vector2(25, 400), "left")
	_make_control(layer, "▶", Vector2(125, 400), "right")
	_make_control(layer, "BRAKE", Vector2(700, 420), "brake")
	_make_control(layer, "GAS", Vector2(815, 420), "gas")
	_make_control(layer, "R", Vector2(815, 345), "reverse")

func _make_control(layer: CanvasLayer, caption: String, pos: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = Vector2(88, 68)
	button.add_theme_font_size_override("font_size", 20)
	button.modulate = Color(0.82, 0.9, 1, 0.9)
	layer.add_child(button)
	button.button_down.connect(func(): car.set_control(action, true))
	button.button_up.connect(func(): car.set_control(action, false))

func _set_target() -> void:
	if target_marker:
		target_marker.queue_free()
	target_marker = MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 3.2
	cylinder.bottom_radius = 3.2
	cylinder.height = 0.12
	target_marker.mesh = cylinder
	target_marker.position = target_points[mission_index]
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 0.78, 0.08)
	material.emission_enabled = true
	material.emission = Color(0.8, 0.45, 0.02)
	target_marker.material_override = material
	add_child(target_marker)
	hud.text = "Checkpoint %d / 3  •  Drive into the gold marker" % (mission_index + 1)

func _spawn_traffic() -> void:
	var lane_x: float = [-3.4, 3.4].pick_random()
	var traffic := _add_box(self, Vector3(lane_x, 0.8, car.global_position.z - randf_range(38.0, 52.0)), Vector3(1.7, 1.1, 3.1), Color(0.85, 0.25, 0.16), false)
	traffic.name = "TrafficCar"
	traffic_cars.append(traffic)

func _update_traffic(delta: float) -> void:
	for traffic in traffic_cars.duplicate():
		if not is_instance_valid(traffic):
			traffic_cars.erase(traffic)
			continue
		traffic.position.z -= 8.0 * delta
		if traffic.global_position.distance_to(car.global_position) < 2.7 and collision_cooldown <= 0.0:
			car.current_speed *= 0.25
			score = maxi(0, score - 25)
			hud.text = "TRAFFIC COLLISION  -25  |  SCORE %d" % score
			collision_cooldown = 1.5
		if traffic.global_position.z > car.global_position.z + 12.0:
			traffic_cars.erase(traffic)
			traffic.queue_free()
