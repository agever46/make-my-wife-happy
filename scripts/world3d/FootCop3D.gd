class_name FootCop3D
extends Node3D
## A police officer on foot, released from a police car when you are out of your car. Some have a dog.
## They see you inside a range and with a clear line (buildings block the view). The DOG UNITS see much further,
## smell a disguise (it only helps a little) and find you in a dumpster from far away.
## They run to where they last saw you and then search the area around it.

const SIGHT_FACTOR := 0.5 # of the level's cop_sight, for an officer without a dog
const DOG_SIGHT_FACTOR := 2.2 # a dog multiplies the range
const DISGUISE_FACTOR := 0.4 # disguise: a plain officer barely recognises you
const DOG_DISGUISE_FACTOR := 0.8 # ... but the dog follows your smell
const DOG_SNIFF_RANGE := 8.0 # a dog finds a hiding player this close
const COP_SEARCH_RANGE := 3.0
const RADIUS := 0.45

var city: CityWorld
var has_dog := false
var speed := 4.0
var base_sight := 8.0
var sees_player := false
var sniffing := false # a dog on the trail of a hiding player

var _model: Node3D
var _dog: Node3D
var _legs: Array[Node3D] = []
var _walk := 0.0
var _search_target := Vector3.ZERO
var _search_timer := 0.0
var _turn_timer := 0.0
var _turn_dir := 1.0
var _flat := Vector3.ZERO


func setup(city_world: CityWorld, level: Dictionary, dog: bool, at: Vector3, model := "Char_Cop") -> void:
	city = city_world
	has_dog = dog
	speed = float(level["cop_speed"]) * (1.25 if dog else 1.0)
	base_sight = float(level["cop_sight"]) * SIGHT_FACTOR
	position = at
	_model = ModelLoader.spawn(model)
	_model.scale = Vector3.ONE * Pedestrian3D.WALKER_SCALE
	add_child(_model)
	PlaceholderFactory.attach_gun(_model, &"pistol") # gun in hand, raised when he sees you
	for n in ["LegL", "LegR"]:
		var leg := _model.find_child(n, true, false) as Node3D
		if leg != null:
			_legs.append(leg)
	if dog:
		_dog = ModelLoader.spawn("Interact_Dog")
		_dog.position = Vector3(0.9, 0.0, 0.3)
		_dog.scale = Vector3.ONE * 1.15
		add_child(_dog)
		# a leash is just a thin line of beveled boxes: skipped, the dog trots beside the officer
	add_child(ContactShadow.make(Vector2(0.55, 0.4), 0.2, 0.5))


func sight_range() -> float:
	var r := base_sight * (DOG_SIGHT_FACTOR if has_dog else 1.0)
	if Campaign.disguised and not city.driving:
		r *= DOG_DISGUISE_FACTOR if has_dog else DISGUISE_FACTOR
	return r * Campaign.stealth_factor()


## Can this officer see the player right now? Also tells whether the dog is on the trail of a hiding player.
func sense(player_pos: Vector3, hiding: bool) -> void:
	var dist := _dist(player_pos)
	sees_player = false
	sniffing = false
	if hiding:
		sniffing = has_dog and dist < DOG_SNIFF_RANGE
		return
	if dist < sight_range() and city.line_clear(global_position, player_pos):
		sees_player = true


func distance_to(p: Vector3) -> float:
	return _dist(p)


func step(delta: float, goal: Vector3) -> void:
	var to := goal - global_position
	to.y = 0.0
	if not sees_player and to.length() < 2.0:
		# at the last known place: look around
		_search_timer -= delta
		if _search_timer <= 0.0:
			_search_timer = 2.5
			var a := randf() * TAU
			_search_target = global_position + Vector3(cos(a), 0.0, sin(a)) * randf_range(4.0, 9.0)
		to = _search_target - global_position
		to.y = 0.0
	if to.length() < 0.3:
		_animate(delta, 0.0)
		return
	var dir := to.normalized()
	var moved := _try_move(dir, speed * delta)
	_animate(delta, moved / maxf(delta, 0.001))
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-10.0 * delta))


## Moves along dir; slides around buildings. Returns the distance moved.
func _try_move(dir: Vector3, dist: float) -> float:
	_turn_timer = maxf(_turn_timer - get_physics_process_delta_time(), 0.0)
	var candidates: Array[Vector3] = [dir]
	var side := _turn_dir
	for ang in [0.7, 1.4, 2.2]:
		candidates.append(dir.rotated(Vector3.UP, ang * side))
		candidates.append(dir.rotated(Vector3.UP, -ang * side))
	for c in candidates:
		var p := global_position + c * dist
		if not city.blocked_for_foot(Vector2(p.x, p.z), RADIUS):
			if c != dir:
				_turn_timer = 1.0
			elif _turn_timer <= 0.0:
				_turn_dir = 1.0 if randf() < 0.5 else -1.0
			global_position = p
			return dist
	return 0.0


func _animate(delta: float, v: float) -> void:
	_walk += delta * v * 1.6
	var swing := sin(_walk) * 0.7 * clampf(v / 4.0, 0.0, 1.0)
	if _legs.size() == 2:
		_legs[0].rotation.x = swing
		_legs[1].rotation.x = -swing
	ModelLoader.drive_animation(_model, v, sees_player)
	if _dog != null:
		_dog.position.y = absf(sin(_walk * 1.3)) * 0.06 * clampf(v / 4.0, 0.0, 1.0)


func _dist(p: Vector3) -> float:
	return Vector2(global_position.x - p.x, global_position.z - p.z).length()
