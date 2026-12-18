extends CharacterBody3D

var controls := {
	"left": false,
	"right": false,
	"gas": false,
	"brake": false,
	"reverse": false
}

@export var acceleration := 18.0
@export var max_speed := 24.0
@export var steering := 1.8
var current_speed := 0.0

func set_control(action: String, pressed: bool) -> void:
	if controls.has(action):
		controls[action] = pressed

func _physics_process(delta: float) -> void:
	var drive := 0.0
	if controls["gas"]:
		drive += 1.0
	if controls["reverse"]:
		drive -= 0.65

	if controls["brake"]:
		current_speed = move_toward(current_speed, 0.0, acceleration * 2.5 * delta)
	else:
		current_speed = move_toward(current_speed, drive * max_speed, acceleration * delta)

	var steer_input := float(controls["right"]) - float(controls["left"])
	var steer_factor := clampf(abs(current_speed) / 5.0, 0.15, 1.0)
	var direction_sign := sign(current_speed) if abs(current_speed) > 0.1 else 1.0
	rotate_y(-steer_input * steering * steer_factor * delta * direction_sign)

	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	velocity.y -= 20.0 * delta
	move_and_slide()

	if is_on_floor():
		velocity.y = 0.0

	if global_position.y < -5.0:
		global_position = Vector3(0, 1, 0)
		current_speed = 0.0
