class_name Car3D
extends CharacterBody3D
## The car, arcade style: W / Up = gas, S / Down = brake and reverse, A D / Left Right = steer.
## Its numbers come from the model you own and the upgrades you bought (Campaign.car_stats()).
## It wears out as you drive and when you crash, and now and then the engine DIES (more often when the car is old and worn).
## A dead engine can be fixed by holding E next to the car, or properly at the garage.

signal engine_died
signal engine_fixed
## A hard hit (a wall, a car): the camouflage paint cracks.
signal hard_hit

const MAX_REVERSE := 6.0
const BRAKE := 24.0
const DRAG := 3.5
const FIX_TIME := 3.5

var driven := false
## Police cars: driven by the Pursuit (ai_throttle / ai_steer), no wear, no breakdowns, their own model.
var ai_controlled := false
var ai_throttle := 0.0
var ai_steer := 0.0
var model_name := ""
## Signed speed along the car's nose, m/s.
var speed := 0.0
var max_speed := 12.0
var accel := 7.5
var turn_rate := 1.7
var reliability := 0.5
## 0-100; synced with Campaign.
var condition := 100.0
var broken := false
var fix_progress := 0.0

var _model: Node3D
var _smoke: Array[MeshInstance3D] = []
var _smoke_time := 0.0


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
	_model = ModelLoader.spawn(model_name if model_name != "" else "Car_%s" % Campaign.car_model)
	add_child(_model)
	add_child(ContactShadow.make(Vector2(1.1, 2.1), 0.3, 0.55))
	if not ai_controlled:
		apply_stats(Campaign.car_stats())
		condition = Campaign.car_cond()
	_make_smoke()


func apply_stats(stats: Dictionary) -> void:
	max_speed = stats["max_speed"]
	accel = stats["accel"]
	turn_rate = stats["turn"]
	reliability = stats["reliability"]


## Camouflage paint on / off (see Camo.gd).
func set_camo(on: bool) -> void:
	Camo.apply(_model, on)


func forward() -> Vector3:
	return Vector3(sin(rotation.y), 0.0, cos(rotation.y))


func _physics_process(delta: float) -> void:
	var throttle := 0.0
	var steer := 0.0
	if ai_controlled:
		if GameManager.is_playing():
			throttle = ai_throttle
			steer = ai_steer
	elif driven and GameManager.is_playing() and not get_tree().paused:
		var input := Input.get_vector("p1_move_left", "p1_move_right", "p1_move_up", "p1_move_down")
		throttle = -input.y
		steer = input.x
	if broken:
		throttle = 0.0 # the engine is dead: no gas, you just roll
	if throttle > 0.05:
		speed += (accel if speed >= 0.0 else BRAKE) * throttle * delta
	elif throttle < -0.05:
		if speed > 0.4:
			speed -= BRAKE * -throttle * delta
		else:
			speed -= accel * 0.6 * -throttle * delta
	else:
		speed = move_toward(speed, 0.0, (DRAG * (2.5 if broken else 1.0)) * delta)
	speed = clampf(speed, -MAX_REVERSE, max_speed)
	var grip := clampf(absf(speed) / 5.0, 0.0, 1.0)
	rotation.y -= steer * turn_rate * grip * signf(speed) * delta
	velocity = forward() * speed
	var before := speed
	move_and_slide()
	# Scraping a wall takes the speed away, and some condition too.
	speed = get_real_velocity().dot(forward())
	position.y = 0.0
	var impact := before - speed
	if impact > 3.0 and not ai_controlled:
		_wear(impact * 0.9)
		hard_hit.emit()
	if driven and not ai_controlled and absf(speed) > 0.5:
		_wear(absf(speed) * delta * 0.012 * (1.6 - reliability))
		_maybe_break(delta)
	# Lean into the turn and nose-dive when braking.
	_model.rotation.z = lerpf(_model.rotation.z, -steer * 0.05 * grip, 1.0 - exp(-8.0 * delta))
	_model.rotation.x = lerpf(_model.rotation.x, -clampf(throttle, -1.0, 1.0) * 0.02, 1.0 - exp(-8.0 * delta))
	_update_smoke(delta)


func _wear(amount: float) -> void:
	if ai_controlled:
		return
	condition = clampf(condition - amount, 0.0, 100.0)
	Campaign.set_car_cond(condition)


## The older and more worn the car, the more often the engine dies.
func _maybe_break(delta: float) -> void:
	if broken:
		return
	var per_second := 0.008 * (1.5 - reliability) * (1.0 + (100.0 - condition) / 40.0)
	if randf() < per_second * delta:
		broken = true
		fix_progress = 0.0
		engine_died.emit()


## Called while E is held next to the car: returns true when the engine runs again.
func work_on_engine(delta: float) -> bool:
	if not broken:
		return false
	fix_progress += delta
	if fix_progress >= FIX_TIME:
		broken = false
		fix_progress = 0.0
		_wear(-4.0)
		engine_fixed.emit()
		return true
	return false


func fix_ratio() -> float:
	return clampf(fix_progress / FIX_TIME, 0.0, 1.0)


# --- smoke from a dead or worn-out engine ------------------------------------------------------

func _make_smoke() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.25, 0.25, 0.28, 0.6)
	for i in 3:
		var puff := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.28, 0.28, 0.28)
		puff.mesh = mesh
		puff.material_override = mat
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		puff.visible = false
		add_child(puff)
		_smoke.append(puff)


func _update_smoke(delta: float) -> void:
	var smoking := (broken or condition < 20.0) and not ai_controlled
	_smoke_time += delta
	for i in _smoke.size():
		var puff := _smoke[i]
		puff.visible = smoking
		if not smoking:
			continue
		var t := fmod(_smoke_time * 0.9 + i * 0.33, 1.0)
		puff.position = Vector3(0.0, 0.8 + t * 1.2, 0.9)
		puff.scale = Vector3.ONE * (0.5 + t * 1.2)
