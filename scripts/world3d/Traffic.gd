class_name Traffic
extends Node3D
## Ordinary cars driving round the city streets, so the roads are not empty. Child of CityWorld.
## See docs/TRAFFIC.md. They keep to the right lane, go straight or turn at the crossings (one car at a time in a crossing),
## queue behind slower cars, stop for people and for your car, and swerve round a car that stands in their lane.
## They are not physical bodies: the car is moved by hand, and bumping into yours is handled here (like Pursuit._ram).

const TARGET := 18 # cars alive at the same time
const LANE := 1.5 # distance of the lane centre from the road centre (roads are 6 m wide)
const SPAWN_MIN := 45.0 # new cars appear at least this far from the player (out of sight of the chase camera), anywhere on the streets
const START_MIN := 22.0 # the cars that are there when the city loads keep a bit more distance
const MIN_GAP := 8.0 # between two new cars
const MIN_TURN_ROAD := 25.0 # do not turn into a street that ends sooner than this
const CAR_LENGTH := 2.1
const STUCK_LIMIT := 12.0 # seconds without moving, then the car disappears (it is replaced by a new one)

## Body colours of the placeholder cars (no blue and white together: that is the police).
const COLORS := [Color(0.85, 0.85, 0.82), Color(0.35, 0.36, 0.4), Color(0.2, 0.2, 0.24), Color(0.78, 0.22, 0.2), Color(0.2, 0.55, 0.5),
	Color(0.35, 0.58, 0.3), Color(0.88, 0.7, 0.2), Color(0.25, 0.3, 0.5), Color(0.6, 0.38, 0.55), Color(0.9, 0.5, 0.2)]

var city: CityWorld

class Vehicle:
	extends Node3D
	var is_h := true # on a street along x (true) or along z (false)
	var idx := 0 # which street of that kind
	var dir := 1 # +1 / -1 along the axis
	var speed := 0.0
	var cruise := 7.0
	var length := CAR_LENGTH
	var wps: Array[Vector3] = [] # the way points to drive through: entry and exit of the next crossing
	var node_key := Vector2i(-1, -1) # the next crossing
	var node_pos := Vector3.ZERO
	var claimed := false
	var exit_key := Vector2i(-1, -1) # the crossing we just drove through: it is free again when we are 4 m clear of it
	var exit_pos := Vector3.ZERO
	var turn_is_h := true # the street we are on after that crossing
	var turn_idx := 0
	var turn_dir := 1
	var leaving := false # heads for the end of its street: disappears there
	var swerve := 0.0 # 0..1 sideways into the other lane
	var swerve_around: Node3D
	var blocked_time := 0.0
	var stuck_time := 0.0

var cars: Array[Vehicle] = []
var _owner_of := {} # crossing key -> the Vehicle that is in it
var _range := {} # "H0" / "V3" -> Vector2(lo, hi): the stretch of that street that is really free
var _ready_to_run := false
var _spawn_timer := 0.0
var _last_ram_ms := 0
var _cars3d: Array[Car3D] = [] # the player's car and the police cars, refreshed every step


func _physics_process(delta: float) -> void:
	if city == null or not GameManager.is_playing() or get_tree().paused:
		return
	if not _ready_to_run:
		_probe_roads() # the first physics frame: the colliders of the buildings are in the space now
		_ready_to_run = true
		for i in TARGET * 6:
			if cars.size() >= TARGET:
				break
			_spawn(START_MIN)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and cars.size() < TARGET:
		_spawn_timer = 0.5
		for i in 3:
			_spawn(SPAWN_MIN)
	var obstacles := _collect_obstacles()
	for i in range(cars.size() - 1, -1, -1):
		var car := cars[i]
		if not is_instance_valid(car):
			cars.remove_at(i)
			continue
		if _drive(car, obstacles, delta):
			_remove(car)
			cars.remove_at(i)
			continue
		_bump_into_cars(car)


# --- the streets ----------------------------------------------------------------------------

func _line_name(is_h: bool, idx: int) -> String:
	return ("H%d" if is_h else "V%d") % idx


## The free stretch of every street, from the world colliders (a filler building can sit on the end of a street).
func _probe_roads() -> void:
	for is_h in [true, false]:
		var lines: Array = CityWorld.ROADS_H if is_h else CityWorld.ROADS_V
		var length: float = CityWorld.SIZE.x if is_h else CityWorld.SIZE.y
		for idx in lines.size():
			# walk from a free crossing outwards until something is in the way
			var start := _first_free_crossing(is_h, idx)
			var lo := start
			while lo > 0.0 and _lane_free(is_h, idx, lo - 2.0):
				lo -= 2.0
			var hi := start
			while hi < length and _lane_free(is_h, idx, hi + 2.0):
				hi += 2.0
			_range[_line_name(is_h, idx)] = Vector2(lo + (2.0 if lo > 0.0 else 0.0), hi - (2.0 if hi < length else 0.0))


func _first_free_crossing(is_h: bool, idx: int) -> float:
	var cross: Array = CityWorld.ROADS_V if is_h else CityWorld.ROADS_H
	for c: float in cross:
		if _lane_free(is_h, idx, c):
			return c
	return float(cross[0])


func _lane_free(is_h: bool, idx: int, s: float) -> bool:
	for side in [-LANE, LANE]:
		var p := _line_point(is_h, idx, s) + (Vector3(0, 0, side) if is_h else Vector3(side, 0, 0))
		if not _free(p):
			return false
	return true


## Nothing solid (building, tree, prop) where a car would stand: a box a bit bigger than a car, against the world layer.
func _free(p: Vector3) -> bool:
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.7, 1.4, 2.6)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, p + Vector3(0.0, 0.9, 0.0))
	query.collision_mask = Station3D.LAYER_WORLD
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## A point on the centre line of a street: `s` along it.
func _line_point(is_h: bool, idx: int, s: float) -> Vector3:
	if is_h:
		return Vector3(s, 0.0, float(CityWorld.ROADS_H[idx]))
	return Vector3(float(CityWorld.ROADS_V[idx]), 0.0, s)


static func _dir_vec(is_h: bool, dir: int) -> Vector3:
	return Vector3(float(dir), 0.0, 0.0) if is_h else Vector3(0.0, 0.0, float(dir))


## The lane to the right of the direction of travel.
static func _right(d: Vector3) -> Vector3:
	return Vector3(-d.z, 0.0, d.x)


# --- spawning -------------------------------------------------------------------------------

func _spawn(min_player_distance: float) -> void:
	var is_h := randf() < 0.55
	var lines: Array = CityWorld.ROADS_H if is_h else CityWorld.ROADS_V
	var idx := randi() % lines.size()
	var rng: Vector2 = _range.get(_line_name(is_h, idx), Vector2(0, 0))
	if rng.y - rng.x < 20.0:
		return
	var dir := 1 if randf() < 0.5 else -1
	var s := randf_range(rng.x + 3.0, rng.y - 3.0)
	var cross: Array = CityWorld.ROADS_V if is_h else CityWorld.ROADS_H
	for c: float in cross:
		if absf(s - c) < 6.5:
			return # not in a crossing
	var d := _dir_vec(is_h, dir)
	var pos := _line_point(is_h, idx, s) + _right(d) * LANE
	if Vector2(pos.x - city.player.global_position.x, pos.z - city.player.global_position.z).length() < min_player_distance:
		return
	for other in cars:
		if is_instance_valid(other) and _flat(other.position, pos) < MIN_GAP:
			return
	if not _free(pos):
		return
	var car := Vehicle.new()
	car.is_h = is_h
	car.idx = idx
	car.dir = dir
	car.cruise = randf_range(6.0, 9.0)
	car.speed = car.cruise * 0.6
	car.name = "TrafficCar"
	var kind := randi() % 3
	car.length = 2.4 if kind == 2 else CAR_LENGTH
	var model := ModelLoader.spawn("Car_traffic_%d" % kind) if ResourceLoader.exists("res://assets/models/Car_traffic_%d.glb" % kind) \
		else PlaceholderFactory.traffic_car(kind, COLORS.pick_random())
	car.add_child(model)
	car.add_child(ContactShadow.make(Vector2(1.1, car.length), 0.3, 0.55))
	add_child(car)
	car.position = pos
	car.rotation.y = atan2(d.x, d.z)
	cars.append(car)
	_plan(car)


func _remove(car: Vehicle) -> void:
	_release(car)
	car.queue_free()


## Gives up the claim on a crossing (a removed car).
func _release(car: Vehicle) -> void:
	if car.claimed and _owner_of.get(car.node_key) == car:
		_owner_of.erase(car.node_key)
	car.claimed = false
	if car.exit_key.x >= 0 and _owner_of.get(car.exit_key) == car:
		_owner_of.erase(car.exit_key)
	car.exit_key = Vector2i(-1, -1)


# --- the route ------------------------------------------------------------------------------

## Picks the next crossing and what to do there (straight on, right, left) and sets the way points for it.
func _plan(car: Vehicle) -> void:
	var s := car.position.x if car.is_h else car.position.z
	var cross: Array = CityWorld.ROADS_V if car.is_h else CityWorld.ROADS_H
	var rng: Vector2 = _range.get(_line_name(car.is_h, car.idx), Vector2(0, 0))
	var best := INF
	var best_i := -1
	for i in cross.size():
		var c: float = cross[i]
		var ahead := (c - s) * float(car.dir)
		if ahead > 4.0 and ahead < best and c > rng.x - 0.1 and c < rng.y + 0.1:
			best = ahead
			best_i = i
	var d := _dir_vec(car.is_h, car.dir)
	if best_i < 0:
		# the end of this street: drive off to it
		var end_s := rng.y if car.dir > 0 else rng.x
		var end_pos := _line_point(car.is_h, car.idx, end_s) + _right(d) * LANE
		car.wps = [end_pos]
		car.leaving = true
		car.node_key = Vector2i(-1, -1)
		return
	var row := car.idx if car.is_h else best_i
	var col := best_i if car.is_h else car.idx
	var node := Vector3(float(CityWorld.ROADS_V[col]), 0.0, float(CityWorld.ROADS_H[row]))
	# what to do there
	var options: Array = [["straight", 0.6]]
	var right := _right(d)
	for turn in [["right", right], ["left", -right]]:
		var e: Vector3 = turn[1]
		var new_is_h := absf(e.x) > 0.5
		var new_dir := int(signf(e.x if new_is_h else e.z))
		var new_idx := row if new_is_h else col
		var new_rng: Vector2 = _range.get(_line_name(new_is_h, new_idx), Vector2(0, 0))
		var n_s := node.x if new_is_h else node.z
		var room := (new_rng.y - n_s) if new_dir > 0 else (n_s - new_rng.x)
		if room >= MIN_TURN_ROAD:
			options.append([turn[0], 0.2])
	var total := 0.0
	for o in options:
		total += float(o[1])
	var pick := randf() * total
	var action := "straight"
	for o in options:
		pick -= float(o[1])
		if pick <= 0.0:
			action = o[0]
			break
	var e := d
	if action == "right":
		e = right
	elif action == "left":
		e = -right
	car.turn_is_h = absf(e.x) > 0.5
	car.turn_dir = int(signf(e.x if car.turn_is_h else e.z))
	car.turn_idx = row if car.turn_is_h else col
	car.node_key = Vector2i(row, col)
	car.node_pos = node
	car.leaving = false
	var p_in := node + _right(d) * LANE - d * 3.0
	var p_out := node + _right(e) * LANE + e * 3.0
	car.wps = [p_in, p_out]


# --- driving --------------------------------------------------------------------------------

## One physics step for one car. Returns true when the car is to be removed.
func _drive(car: Vehicle, obstacles: Array, delta: float) -> bool:
	if car.wps.is_empty():
		_plan(car)
		if car.wps.is_empty():
			return true
	var fwd := Vector3(sin(car.rotation.y), 0.0, cos(car.rotation.y))
	var right := _right(fwd)
	var allowed := car.cruise
	# the crossing ahead: one car at a time
	if car.exit_key.x >= 0 and _flat(car.position, car.exit_pos) > 4.2:
		# clear of the crossing we just crossed
		if _owner_of.get(car.exit_key) == car:
			_owner_of.erase(car.exit_key)
		car.exit_key = Vector2i(-1, -1)
	# cars, people and the player in front
	var nearest_gap := INF
	var blocker: Node3D = null
	var blocker_speed := 0.0
	for o in obstacles:
		if o["node"] == car:
			continue
		var rel: Vector3 = (o["pos"] as Vector3) - car.position
		var f := rel.dot(fwd)
		if f < 0.3 or f > 14.0:
			continue
		var lat := absf(rel.dot(right))
		var width: float = 0.55 + float(o["w"]) + 0.3
		if car.swerve > 0.5:
			lat = absf(rel.dot(right) + 3.0) # we drive in the other lane now
		if lat > width:
			continue
		var gap := f - 1.05 - float(o["len"]) * 0.5
		if gap < nearest_gap:
			nearest_gap = gap
			blocker = o["node"]
			blocker_speed = float(o["speed"])
	if blocker != null:
		allowed = minf(allowed, maxf(minf(nearest_gap * 1.8, car.cruise), 0.0))
		if nearest_gap < 2.2 and car.speed < 0.3:
			car.blocked_time += delta
			# somebody stands still in our lane (a parked car, a broken-down one): drive round it
			# (a queue of cars waiting at a crossing is not that: only a real car of the player or the police)
			if car.blocked_time > 1.6 and blocker_speed < 0.8 and blocker is Car3D:
				car.swerve_around = blocker
		else:
			car.blocked_time = maxf(car.blocked_time - delta, 0.0)
	else:
		car.blocked_time = 0.0
	if car.node_key.x >= 0 and not car.claimed:
		var dn := _flat(car.position, car.node_pos)
		if dn < 16.0:
			var holder: Vehicle = _owner_of.get(car.node_key)
			if holder == null or not is_instance_valid(holder) or holder == car:
				if dn < 11.0 and nearest_gap > 5.0: # only the first car of a queue takes the crossing (else two cars deadlock)
					_owner_of[car.node_key] = car
					car.claimed = true
			elif dn > 4.6:
				allowed = minf(allowed, sqrt(2.0 * 7.0 * maxf(dn - 4.8, 0.0))) # brake in time to stop at the line
	# two cars that block each other inside a crossing: the one that did not have the crossing goes away
	if car.blocked_time > 3.0 and not car.claimed and car.node_key.x >= 0 and _flat(car.position, car.node_pos) < 4.5 and blocker is Vehicle:
		return true
	# swerve: stay in the other lane until the thing is behind us
	var want_swerve := 0.0
	if is_instance_valid(car.swerve_around):
		var rel := car.swerve_around.global_position - car.position
		if rel.dot(fwd) > -4.5 and rel.length() < 16.0 and not car.claimed:
			want_swerve = 1.0
		else:
			car.swerve_around = null
	car.swerve = move_toward(car.swerve, want_swerve, delta * 1.2)
	# steering towards the next way point
	var target := car.wps[0]
	if car.swerve > 0.01:
		target += -right * 3.0 * car.swerve
	var to := target - car.position
	to.y = 0.0
	var diff := wrapf(atan2(to.x, to.z) - car.rotation.y, -PI, PI)
	car.rotation.y += clampf(diff * 3.0, -2.2, 2.2) * delta
	allowed = minf(allowed, lerpf(car.cruise, 3.2, clampf(absf(diff) / 0.9, 0.0, 1.0))) # slow in a bend
	if allowed < car.speed:
		car.speed = move_toward(car.speed, allowed, 11.0 * delta)
	else:
		car.speed = move_toward(car.speed, allowed, 4.0 * delta)
	car.position += Vector3(sin(car.rotation.y), 0.0, cos(car.rotation.y)) * car.speed * delta
	# way point reached?
	if to.length() < 2.4:
		car.wps.pop_front()
		if car.wps.is_empty():
			if car.leaving:
				return true
			if car.claimed:
				car.exit_key = car.node_key # the crossing is ours until we are clear of it
				car.exit_pos = car.node_pos
				car.claimed = false
			car.is_h = car.turn_is_h
			car.idx = car.turn_idx
			car.dir = car.turn_dir
			_plan(car)
	# a car that does not move for a long time is replaced
	if car.speed < 0.2:
		car.stuck_time += delta
		if car.stuck_time > STUCK_LIMIT:
			return true
	else:
		car.stuck_time = maxf(car.stuck_time - delta * 2.0, 0.0)
	return false


## Everything a car has to stop for: other cars, the player's car and the police cars, people.
func _collect_obstacles() -> Array:
	var out: Array = []
	for car in cars:
		if is_instance_valid(car):
			out.append({"node": car, "pos": car.position, "w": 0.5, "len": car.length, "speed": car.speed})
	_cars3d.clear()
	for node in get_tree().get_nodes_in_group("cars"):
		var other := node as Car3D
		if other != null:
			_cars3d.append(other)
			out.append({"node": other, "pos": other.global_position, "w": 0.55, "len": CAR_LENGTH, "speed": absf(other.speed)})
	if not city.driving:
		out.append({"node": city.player, "pos": city.player.global_position, "w": 0.3, "len": 0.4, "speed": 1.5})
	for ped in city.pedestrians:
		if is_instance_valid(ped) and not ped.knocked:
			out.append({"node": ped, "pos": ped.global_position, "w": 0.3, "len": 0.4, "speed": 1.5})
	return out


## Bumping: the traffic car and the car of the player (or a police car) push each other apart. Your car loses speed and some condition.
func _bump_into_cars(car: Vehicle) -> void:
	for other in _cars3d:
		var away := Vector3(car.position.x - other.global_position.x, 0.0, car.position.z - other.global_position.z)
		var d := away.length()
		if d >= CAR_LENGTH or d < 0.01:
			continue
		away = away / d
		var push := CAR_LENGTH - d
		car.position += away * push * 0.6
		other.global_position -= away * push * 0.4
		car.speed *= 0.7
		if other.driven and not other.ai_controlled:
			var impact := absf(other.speed - car.speed)
			other.speed *= 0.93
			if Time.get_ticks_msec() - _last_ram_ms > 700:
				# one hit = one dent, not one per physics step
				_last_ram_ms = Time.get_ticks_msec()
				other._wear(minf(0.5 + impact * 0.25, 3.0))
				Sfx.play("police_car_ram", -4.0, 0.05)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
