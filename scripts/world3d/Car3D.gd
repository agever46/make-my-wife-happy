class_name Car3D
extends CharacterBody3D
## The getaway car, arcade style: W / Up = gas, S / Down = brake and reverse, A D / Left Right = steer.
## It slows down when it scrapes a wall. Only moves while `driven` is true; parked otherwise.

const MAX_SPEED := 17.0
const MAX_REVERSE := 6.0
const ACCEL := 11.0
const BRAKE := 24.0
const DRAG := 3.5
const TURN_RATE := 1.9

var driven := false
## Signed speed along the car's nose, m/s.
var speed := 0.0

var _model: Node3D


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = Station3D.LAYER_WORLD
	add_to_group("cars")
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 1.0, 2.0)
	shape.shape = box
	shape.position = Vector3(0.0, 0.5, 0.0)
	add_child(shape)
	_model = ModelLoader.spawn("Interact_Car")
	_model.rotation.y = -PI * 0.5 # the model is built with its nose towards +X
	add_child(_model)
	add_child(ContactShadow.make(Vector2(1.1, 2.1), 0.3, 0.55))


func forward() -> Vector3:
	return Vector3(sin(rotation.y), 0.0, cos(rotation.y))


func _physics_process(delta: float) -> void:
	var throttle := 0.0
	var steer := 0.0
	if driven and GameManager.is_playing() and not get_tree().paused:
		var input := Input.get_vector("p1_move_left", "p1_move_right", "p1_move_up", "p1_move_down")
		throttle = -input.y
		steer = input.x
	if throttle > 0.05:
		speed += (ACCEL if speed >= 0.0 else BRAKE) * throttle * delta
	elif throttle < -0.05:
		if speed > 0.4:
			speed -= BRAKE * -throttle * delta
		else:
			speed -= ACCEL * 0.6 * -throttle * delta
	else:
		speed = move_toward(speed, 0.0, DRAG * delta)
	speed = clampf(speed, -MAX_REVERSE, MAX_SPEED)
	var grip := clampf(absf(speed) / 5.0, 0.0, 1.0)
	rotation.y -= steer * TURN_RATE * grip * signf(speed) * delta
	velocity = forward() * speed
	move_and_slide()
	# Scraping a wall takes the speed away.
	speed = get_real_velocity().dot(forward())
	position.y = 0.0
	# Lean into the turn and nose-dive when braking.
	_model.rotation.z = lerpf(_model.rotation.z, -steer * 0.05 * grip, 1.0 - exp(-8.0 * delta))
	_model.rotation.x = lerpf(_model.rotation.x, -clampf(throttle, -1.0, 1.0) * 0.02, 1.0 - exp(-8.0 * delta))
