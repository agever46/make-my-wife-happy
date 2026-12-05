class_name Pursuit
extends Node
## The police chase through the city. Police cars (Car3D, AI-driven) spawn far away and drive along the roads towards you.
## They are as fast as the risk level says (Difficulty.gd): a good car outruns them, the Old Beater only the easy ones.
## They ram you; if they stay on you while you cannot get away, the "caught" meter fills and you are busted.
## You win the chase by getting more than 50 m away from every police car for 5 seconds, or by reaching home.

signal lost_them
signal busted
signal found # they found you in your hiding place

const ROAD_Z := 21.0 # the main street runs along x at this z
const ROAD_X := [15.0, 49.0] # the two side streets
const LANE_HALF := 3.2
const GRACE := 2.5 # seconds before the first car shows up
const CAUGHT_RANGE := 4.0
const CAUGHT_TIME := 3.0
const LOST_RANGE := 40.0
const LOST_TIME := 5.0
const REINFORCE_EVERY := 18.0
const DISGUISE_RANGE := 12.0 # disguised and on foot: they only recognise you this close
const DISGUISE_LOST_TIME := 6.0 # ... and if they cannot see you for this long, they give up
const HIDE_MIN_DISTANCE := 14.0 # you can only slip into a hiding place if nobody is this close
const SEARCH_RANGE := 7.0 # a police car this close to your hiding place searches it
const SEARCH_TIME := 2.5
const HIDE_TIME := 6.0 # hidden this long without being found: they give up

var city: CityWorld
var diff: Dictionary
var cars: Array[Car3D] = []
var caught := 0.0 # 0..1
var nearest := 999.0
var hidden_time := 0.0
var known_pos := Vector3.ZERO # where they think you are (your last seen position)
var hiding := false
var hide_time := 0.0
var search_time := 0.0
var unseen_time := 0.0
var seen := true

var _time := 0.0
var _to_spawn := 0
var _spawn_timer := 0.0
var _next_reinforce := REINFORCE_EVERY
var _stuck := {} # car -> seconds
var _flash := 0.0
var _done := false


func setup(city_world: CityWorld, level: StringName) -> void:
	city = city_world
	diff = Difficulty.get_level(level)
	_to_spawn = int(diff["chase_cars"])
	_spawn_timer = GRACE
	known_pos = city.player.global_position


func _physics_process(delta: float) -> void:
	if _done or not GameManager.is_playing():
		return
	_time += delta
	_spawn(delta)
	var target := city.player.global_position
	var player_speed := absf(city.car.speed) if city.driving else 0.0
	nearest = 999.0
	for car in cars:
		if is_instance_valid(car):
			nearest = minf(nearest, _flat_dist(car.global_position, target))
	# Do they see you? Not when you hide, and not when you are disguised, on foot and out of their reach.
	seen = true
	if hiding:
		seen = false
	elif Campaign.disguised and not city.driving and nearest > DISGUISE_RANGE:
		seen = false
	if seen:
		known_pos = target
		unseen_time = 0.0
	else:
		unseen_time += delta
	for car in cars:
		if is_instance_valid(car):
			_drive(car, known_pos, delta)
			_ram(car)
	if hiding:
		hide_time += delta
		if nearest < SEARCH_RANGE:
			search_time += delta
		else:
			search_time = maxf(search_time - delta * 0.5, 0.0)
		if search_time >= SEARCH_TIME:
			_found()
		elif hide_time >= HIDE_TIME:
			_done = true
			lost_them.emit()
		return
	if Campaign.disguised and not seen and unseen_time >= DISGUISE_LOST_TIME:
		_done = true
		lost_them.emit()
		return
	# reinforcement: one more car now and then
	if _time > _next_reinforce and cars.size() < int(diff["chase_cars"]) + 2:
		_next_reinforce += REINFORCE_EVERY
		_to_spawn += 1
		_spawn_timer = 0.0
	# the caught meter: a car on top of you while you are too slow to get away
	var too_slow := (not city.driving) or player_speed < float(diff["chase_speed"]) * 0.6
	if nearest < CAUGHT_RANGE and too_slow:
		caught = minf(caught + delta / CAUGHT_TIME, 1.0)
	else:
		caught = maxf(caught - delta * 0.5, 0.0)
	if caught >= 1.0:
		_done = true
		busted.emit()
		return
	# lost them?
	if _time > 10.0 and cars.size() > 0 and _to_spawn == 0 and nearest > LOST_RANGE:
		hidden_time += delta
		if hidden_time >= LOST_TIME:
			_done = true
			lost_them.emit()
	else:
		hidden_time = 0.0


func _process(delta: float) -> void:
	# Flashing lights, red and blue in turn.
	_flash += delta * 8.0
	var red_on := int(_flash) % 2 == 0
	for car in cars:
		if not is_instance_valid(car):
			continue
		var red := car.find_child("LightRed", true, false) as Node3D
		var blue := car.find_child("LightBlue", true, false) as Node3D
		if red != null:
			red.visible = red_on
		if blue != null:
			blue.visible = not red_on


## What the HUD says about how the police see you right now.
func status() -> String:
	if hiding:
		return "Hiding... keep quiet"
	if not seen:
		return "They lost sight of you..."
	if Campaign.disguised and not city.driving:
		return "Disguised: get out of their sight"
	return ""


func can_hide() -> bool:
	return nearest >= HIDE_MIN_DISTANCE


func start_hiding() -> void:
	hiding = true
	hide_time = 0.0
	search_time = 0.0


func stop_hiding() -> void:
	hiding = false


func _found() -> void:
	hiding = false
	caught = 0.6 # they drag you out: one more mistake and it is over
	known_pos = city.player.global_position
	found.emit()


func is_active() -> bool:
	return not _done


## Distance (m) from the player to the closest police car, or 999 when there is none.
func nearest_distance() -> float:
	return nearest


# --- spawning -------------------------------------------------------------------------------

func _spawn(delta: float) -> void:
	if _to_spawn <= 0:
		return
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return
	_spawn_timer = 1.6
	_to_spawn -= 1
	var target := city.player.global_position
	# at the end of a street, as far away from you as possible
	var spots := [Vector3(2, 0, ROAD_Z), Vector3(68, 0, ROAD_Z), Vector3(15, 0, 3), Vector3(15, 0, 47), Vector3(49, 0, 3), Vector3(49, 0, 47)]
	spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return _flat_dist(a, target) > _flat_dist(b, target))
	var spot: Vector3 = spots[randi() % 3] # one of the three farthest
	var car := Car3D.new()
	car.ai_controlled = true
	car.model_name = "Car_police"
	car.name = "PoliceCar"
	city.add_child(car)
	car.position = spot
	car.rotation.y = atan2(target.x - spot.x, target.z - spot.z)
	car.max_speed = float(diff["chase_speed"])
	car.accel = float(diff["chase_accel"])
	car.turn_rate = 2.0
	cars.append(car)


# --- driving along the roads ---------------------------------------------------------------------

## Which road lines a point is on: "H" (main street), "V0" / "V1" (the side streets).
func _lines(p: Vector3) -> Array[String]:
	var out: Array[String] = []
	if absf(p.z - ROAD_Z) < LANE_HALF:
		out.append("H")
	for i in ROAD_X.size():
		if absf(p.x - ROAD_X[i]) < LANE_HALF:
			out.append("V%d" % i)
	return out


func _waypoint(car: Vector3, player: Vector3) -> Vector3:
	var cl := _lines(car)
	var pl := _lines(player)
	for line in cl:
		if line in pl:
			return player # same street: drive straight at the player
	if cl.is_empty():
		return Vector3(car.x, 0.0, ROAD_Z) # off the roads: back to the main street
	# Player is on another street. Along the main street: go to the side street he is on (or the nearest one).
	if "H" in cl:
		var x := player.x
		for line in pl:
			if line.begins_with("V"):
				x = ROAD_X[int(line.substr(1))]
		if pl.is_empty() or not pl.any(func(l): return l.begins_with("V")):
			x = ROAD_X[0] if absf(player.x - ROAD_X[0]) < absf(player.x - ROAD_X[1]) else ROAD_X[1]
		return Vector3(x, 0.0, ROAD_Z)
	# On a side street: go down to the main street first.
	return Vector3(car.x, 0.0, ROAD_Z)


func _drive(car: Car3D, player: Vector3, delta: float) -> void:
	if not seen and _flat_dist(car.global_position, player) < 5.0:
		# they reached the place they last saw you and look around
		car.ai_throttle = 0.0
		car.ai_steer = 0.0
		return
	var goal := _waypoint(car.global_position, player)
	var to := goal - car.global_position
	to.y = 0.0
	var wanted_yaw := atan2(to.x, to.z)
	var diff_angle := wrapf(wanted_yaw - car.rotation.y, -PI, PI)
	var stuck: float = _stuck.get(car, 0.0)
	if absf(car.speed) < 1.0 and to.length() > 5.0:
		stuck += delta
	else:
		stuck = maxf(stuck - delta, 0.0)
	_stuck[car] = stuck
	if stuck > 1.2:
		# unstuck: back up while turning the other way
		car.ai_throttle = -1.0
		car.ai_steer = clampf(diff_angle * 2.0, -1.0, 1.0)
		if stuck > 2.4:
			_stuck[car] = 0.0
		return
	car.ai_steer = clampf(-diff_angle * 2.2, -1.0, 1.0)
	car.ai_throttle = lerpf(1.0, 0.35, clampf(absf(diff_angle) / 1.2, 0.0, 1.0))


## Cars cannot pass through each other: they bump, and the police damage your car.
func _ram(car: Car3D) -> void:
	var mine := city.car
	var d := Vector2(car.global_position.x - mine.global_position.x, car.global_position.z - mine.global_position.z)
	if d.length() < 2.1 and d.length() > 0.01:
		var away := Vector3(d.x, 0.0, d.y).normalized()
		car.global_position += away * (2.1 - d.length()) * 0.6
		mine.global_position -= away * (2.1 - d.length()) * 0.4
		if city.driving:
			mine.speed *= 0.93
			mine._wear(0.6)
		car.speed *= 0.85


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func cleanup() -> void:
	for car in cars:
		if is_instance_valid(car):
			car.queue_free()
	cars.clear()
