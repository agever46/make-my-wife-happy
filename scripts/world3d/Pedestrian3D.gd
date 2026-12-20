class_name Pedestrian3D
extends Node3D
## A person walking up and down the sidewalk. Steps aside from a fast car; if it hits them they tumble (stars, no harm done),
## sit up after a moment and carry on.

const MODELS := ["Char_Ped_A", "Char_Ped_B", "Char_Ped_C"]
const WALKER_SCALE := 0.68 # everybody on the city streets (police, thief, you) uses this

var knocked := false
## The CityWorld's car, so we can dodge it. Set by the city.
var car: Car3D

var _a := Vector3.ZERO
var _b := Vector3.ZERO
var _speed := 1.3
var _t := 0.0 # position along a -> b, 0..1
var _dir := 1.0
var _wait := 0.0
var _model: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _phase := 0.0
var _side := Vector3.ZERO # sidestep offset while dodging
var _stars: Node3D


func setup(model_name: String, a: Vector3, b: Vector3, start: float, walk_speed: float) -> void:
	_a = a
	_b = b
	_t = start
	_speed = walk_speed
	_dir = 1.0 if randf() < 0.5 else -1.0
	_model = ModelLoader.spawn(model_name)
	_model.scale = Vector3.ONE * WALKER_SCALE # people next to a toy-sized car must not tower over it
	add_child(_model)
	for leg_name in ["LegL", "LegR"]:
		var leg := _model.find_child(leg_name, true, false) as Node3D
		if leg != null:
			_legs.append(leg)
	for arm_name in ["ArmL", "ArmR"]:
		var arm := _model.find_child(arm_name, true, false) as Node3D
		if arm != null:
			_arms.append(arm)
	add_child(ContactShadow.make(Vector2(0.5, 0.4), 0.18, 0.5))
	_place()


func _process(delta: float) -> void:
	if knocked or not GameManager.is_playing():
		return
	if _wait > 0.0:
		_wait -= delta
		_swing(0.0, delta)
		return
	var length := _a.distance_to(_b)
	_t += _dir * _speed * delta / maxf(length, 0.1)
	if _t >= 1.0 or _t <= 0.0:
		_t = clampf(_t, 0.0, 1.0)
		_dir = -_dir
		_wait = randf_range(0.5, 2.5)
	_dodge(delta)
	_place()
	_model.rotation.y = lerp_angle(_model.rotation.y, atan2((_b - _a).x * _dir, (_b - _a).z * _dir), 0.2)
	_swing(_speed, delta)


func _place() -> void:
	position = _a.lerp(_b, _t) + _side


## Step out of the way of a car that is racing towards us.
func _dodge(delta: float) -> void:
	var away := Vector3.ZERO
	if car != null and car.driven and absf(car.speed) > 5.0:
		var to := position - car.global_position
		to.y = 0.0
		var ahead := to.dot(car.forward() * signf(car.speed))
		var sideways := to - car.forward() * to.dot(car.forward())
		if to.length() < 7.0 and ahead > 0.0 and sideways.length() < 2.4:
			away = sideways.normalized() if sideways.length() > 0.05 else Vector3(car.forward().z, 0.0, -car.forward().x)
	_side = _side.move_toward(away * 2.2 if away != Vector3.ZERO else Vector3.ZERO, (5.0 if away != Vector3.ZERO else 1.2) * delta)


func _swing(speed: float, delta: float) -> void:
	_phase += TAU * speed / 1.5 * delta
	var swing := sin(_phase) * 0.6 * clampf(speed / 1.3, 0.0, 1.0)
	if _legs.size() == 2:
		_legs[0].rotation.x = swing
		_legs[1].rotation.x = -swing
	if _arms.size() == 2:
		_arms[0].rotation.x = -swing
		_arms[1].rotation.x = swing
	ModelLoader.drive_animation(_model, speed)


## Hit by the car: tumble, stars, get up again.
func knock_down(direction: Vector3) -> void:
	if knocked:
		return
	knocked = true
	Sfx.play("pedestrian_oof", -4.0, 0.08)
	_swing(0.0, 0.0) # static Idle pose: lying still, not running on the floor
	var ap := _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		ap.speed_scale = 0.0
	_stars = Node3D.new()
	_stars.position = Vector3(0.0, 1.9, 0.0)
	for i in 3:
		var star := PlaceholderFactory.box(_stars, "Star", Vector3(0.13, 0.13, 0.13), Vector3(cos(i * TAU / 3.0) * 0.3, 0.0, sin(i * TAU / 3.0) * 0.3), Color(1.0, 0.85, 0.2), 0.04, 1.5)
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_stars)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_model, "rotation:x", -1.5, 0.25)
	tw.tween_property(_model, "position:y", 0.18, 0.25) # lying on the floor, not sunk under it
	tw.tween_property(self, "position", position + direction.normalized() * 2.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(2.2)
	tw.chain().tween_property(_model, "rotation:x", 0.0, 0.3)
	tw.parallel().tween_property(_model, "position:y", 0.0, 0.3)
	tw.chain().tween_callback(_get_up)


func _get_up() -> void:
	if is_instance_valid(_stars):
		_stars.queue_free()
	# Carry on from where we landed: re-aim the walk line through the current spot.
	var offset := position - _a.lerp(_b, _t)
	_side = Vector3(offset.x, 0.0, offset.z)
	knocked = false
	_wait = 0.8
