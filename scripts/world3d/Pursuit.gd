class_name Pursuit
extends Node
## The police chase through the city. Police cars (Car3D, AI-driven) spawn far away and drive along the roads towards you.
## They are as fast as the risk level says (Difficulty.gd): a good car outruns them, the Old Beater only the easy ones.
## They ram you; if they stay on you while you cannot get away, the "caught" meter fills and you are busted.
## You win the chase by getting more than 50 m away from every police car for 5 seconds, or by reaching home.

signal lost_them
signal busted
signal found # they found you in your hiding place

const LANE_HALF := 3.2
const GRACE := 2.5 # seconds before the first car shows up
const SPAWN_MIN := 45.0 # a police car appears on a free street at least this far from you (out of sight) ...
const SPAWN_MAX := 95.0 # ... and if possible not farther than this, so it arrives within a few seconds
const WEDGED_TIME := 5.0 # a car that cannot move for this long appears again on a free street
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
var foot: Array[FootCop3D] = []
var _foot_timer := 0.0
var _foot_released := 0
var level_id: StringName = &"medium"

var heli: Node3D # the helicopter (3+ handcuffs): flies over everything and shows the police where you are
var _heli_life := 0.0
var _specials: Array = [] # [seconds, kind] still to arrive: "heli", "riot", "tank"

const CAMO_RANGE := 8.0 # a painted car is only seen by police closer than this ...
const CAMO_MAX_SPEED := 2.5 # ... or when it moves faster than this (m/s)
const HELI_SPEED := 11.0
const HELI_SEE_RANGE := 24.0
const HELI_STAYS := 60.0
const SPRAY_RANGE := 13.0
var _time := 0.0
var _sprayed := false
var _to_spawn := 0
var _spawn_timer := 0.0
var _next_reinforce := REINFORCE_EVERY
var _stuck := {} # car -> seconds
var _wedged := {} # car -> seconds without getting anywhere (see WEDGED_TIME)
var _flash := 0.0
var _done := false
var _last_ram_ms := 0


func setup(city_world: CityWorld, level: StringName) -> void:
	city = city_world
	diff = Campaign.heated_level(level)
	level_id = level
	_to_spawn = int(diff["chase_cars"])
	var cuffs := int(diff.get("cuffs", 0))
	if cuffs >= 3:
		_specials.append([10.0, "heli"])
	if cuffs >= 4:
		_specials.append([18.0, "riot"])
	if cuffs >= 5:
		_specials.append([28.0, "tank"])
	_spawn_timer = GRACE
	known_pos = city.player.global_position
	Sfx.play("police_arrive", -2.0)
	Sfx.play("cop_shout", -7.0, 0.05)
	Sfx.set_chase_music(true)


func _physics_process(delta: float) -> void:
	if _done or not GameManager.is_playing():
		return
	_time += delta
	_spawn(delta)
	_update_specials(delta)
	var target := city.player.global_position
	var player_speed := absf(city.car.speed) if city.driving else 0.0
	nearest = 999.0
	for car in cars:
		if is_instance_valid(car):
			nearest = minf(nearest, _flat_dist(car.global_position, target))
	if heli != null:
		nearest = minf(nearest, _flat_dist(heli.global_position, target))
	_update_siren(_nearest_car_distance(target))
	# Officers on foot: released from the cars when you are out of your car.
	_release_foot(delta)
	var foot_sees := false
	var foot_search := 0.0 # how hard the foot units search your hiding place
	for u in foot:
		if not is_instance_valid(u):
			continue
		u.sense(target, hiding)
		if u.has_dog:
			var barking: bool = u.sniffing or u.sees_player
			if barking and not u.get_meta("barked", false):
				Sfx.play("dog_bark", -3.0, 0.05)
			u.set_meta("barked", barking)
		nearest = minf(nearest, u.distance_to(target))
		foot_sees = foot_sees or u.sees_player
		if hiding:
			if u.sniffing:
				foot_search = maxf(foot_search, 2.0)
			elif u.distance_to(target) < FootCop3D.COP_SEARCH_RANGE:
				foot_search = maxf(foot_search, 1.0)
	# Do they see you? Not when you hide, and not when you are disguised, on foot and out of their reach.
	seen = true
	if hiding:
		seen = false
	elif Campaign.disguised and not city.driving and _nearest_car_distance(target) > DISGUISE_RANGE and not foot_sees:
		seen = false
	elif _camo_hides(target, player_speed, foot_sees):
		seen = false
	if heli != null and not hiding and _flat_dist(heli.global_position, target) < HELI_SEE_RANGE:
		seen = true # the spotlight finds you, even in a disguise
	if seen:
		known_pos = target
		unseen_time = 0.0
	else:
		unseen_time += delta
	for car in cars:
		if is_instance_valid(car):
			_drive(car, known_pos, delta)
			_ram(car)
	for u in foot:
		if is_instance_valid(u):
			u.step(delta, known_pos)
	if hiding:
		hide_time += delta
		var rate := foot_search
		if _nearest_car_distance(target) < SEARCH_RANGE:
			rate = maxf(rate, 1.0)
		if rate > 0.0:
			search_time += delta * rate
		else:
			search_time = maxf(search_time - delta * 0.5, 0.0)
		if search_time >= SEARCH_TIME:
			_found()
		elif hide_time >= HIDE_TIME:
			_done = true
			Sfx.set_chase_music(false)
			lost_them.emit()
		return
	if (Campaign.disguised or Campaign.camo_on) and not seen and unseen_time >= DISGUISE_LOST_TIME:
		_done = true
		Sfx.set_chase_music(false)
		lost_them.emit()
		return
	# reinforcement: one more car now and then
	if _time > _next_reinforce and cars.size() < int(diff["chase_cars"]) + 2:
		_next_reinforce += REINFORCE_EVERY
		_to_spawn += 1
		_spawn_timer = 0.0
	# the caught meter: a car on top of you while you are too slow to get away
	var too_slow := (not city.driving) or player_speed < float(diff["chase_speed"]) * 0.6
	var foot_close := false
	for u in foot:
		if is_instance_valid(u) and u.distance_to(target) < 1.4:
			foot_close = true
	if foot_close:
		caught = minf(caught + delta / 1.2, 1.0) # an officer has a hand on you
	elif _nearest_car_distance(target) < CAUGHT_RANGE and too_slow:
		caught = minf(caught + delta / CAUGHT_TIME, 1.0)
	else:
		caught = maxf(caught - delta * 0.5, 0.0)
	if caught >= 1.0:
		_done = true
		Sfx.set_chase_music(false)
		busted.emit()
		return
	# lost them?
	if _time > 10.0 and cars.size() > 0 and _to_spawn == 0 and nearest > LOST_RANGE:
		hidden_time += delta
		if hidden_time >= LOST_TIME:
			_done = true
			Sfx.set_chase_music(false)
			lost_them.emit()
	else:
		hidden_time = 0.0


## The siren is louder and a little higher the closer the nearest police car is (silent beyond 80 m).
func _update_siren(car_distance: float) -> void:
	if car_distance > 80.0:
		return
	var closeness := 1.0 - clampf(car_distance / 80.0, 0.0, 1.0)
	Sfx.set_loop("siren", "siren_near", lerpf(-30.0, -6.0, closeness * closeness), lerpf(0.92, 1.12, closeness))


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


## Helicopter, water truck and tank arrive on a timer, by how many handcuffs you have.
func _update_specials(delta: float) -> void:
	for s in _specials.duplicate():
		s[0] -= delta
		if s[0] <= 0.0:
			_specials.erase(s)
			_spawn_special(String(s[1]))
	if heli != null:
		_heli_life += delta
		var rotor := heli.find_child("Rotor", true, false) as Node3D
		if rotor != null:
			rotor.rotation.y += delta * 25.0
		var goal := known_pos + Vector3(0.0, 12.0, 0.0)
		if _heli_life > HELI_STAYS and not seen:
			goal = Vector3(-60.0, 40.0, -60.0) # gives up and flies away
			if heli.global_position.distance_to(goal) < 8.0:
				heli.queue_free()
				heli = null
				return
		var heli_d := _flat_dist(heli.global_position, city.player.global_position)
		Sfx.set_loop("heli", "helicopter_loop", lerpf(-5.0, -24.0, clampf(heli_d / 70.0, 0.0, 1.0)), 1.0)
		var to := goal - heli.global_position
		if to.length() > 0.5:
			heli.global_position += to.normalized() * minf(HELI_SPEED * delta, to.length())
			heli.rotation.y = lerp_angle(heli.rotation.y, atan2(to.x, to.z), delta * 3.0)
	# the water truck sprays you when you are close: you slow down and are soaked
	for car in cars:
		if is_instance_valid(car) and car.name == "RiotTruck" and city.driving and _flat_dist(car.global_position, city.car.global_position) < SPRAY_RANGE:
			city.car.speed *= 1.0 - 0.7 * delta
			if not _sprayed:
				_sprayed = true
				EventManager.announcement.emit("WATER CANNON!  You are slowed down")


func _spawn_special(kind: String) -> void:
	if kind == "heli":
		heli = ModelLoader.spawn("Car_police_heli")
		city.add_child(heli)
		heli.global_position = Vector3(-30.0, 25.0, city.player.global_position.z)
		EventManager.announcement.emit("POLICE HELICOPTER!  Get under cover")
		return
	var car := Car3D.new()
	car.ai_controlled = true
	car.model_name = "Car_riot" if kind == "riot" else "Car_tank"
	car.name = "RiotTruck" if kind == "riot" else "ArmyTank"
	city.add_child(car)
	var target := city.player.global_position
	var spot := Vector3(2.0, 0.0, CityWorld.ROADS_H[0])
	if _flat_dist(spot, target) < 40.0:
		spot = Vector3(CityWorld.SIZE.x - 2.0, 0.0, CityWorld.ROADS_H[1])
	car.position = spot
	car.rotation.y = atan2(target.x - spot.x, target.z - spot.z)
	car.max_speed = 9.5 if kind == "riot" else 7.5
	car.accel = 4.0
	car.turn_rate = 1.4
	cars.append(car)
	EventManager.announcement.emit("RIOT WATER TRUCK on the way!" if kind == "riot" else "THE ARMY IS HERE!  A tank is coming")


## What the HUD says about how the police see you right now.
## The camouflaged car, standing or creeping, with no police close by.
func _camo_hides(target: Vector3, player_speed: float, foot_sees: bool) -> bool:
	return Campaign.camo_on and city.driving and player_speed < CAMO_MAX_SPEED and not foot_sees \
		and _nearest_car_distance(target) > CAMO_RANGE


func status() -> String:
	if hiding:
		for u in foot:
			if is_instance_valid(u) and u.sniffing:
				return "A DOG is sniffing around!"
		return "Hiding... keep quiet"
	if not seen:
		return "Camouflaged: stay still!" if Campaign.camo_on and city.driving else "They lost sight of you..."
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
	Sfx.play("found_in_hiding", -2.0)
	found.emit()


func _nearest_car_distance(p: Vector3) -> float:
	var best := 999.0
	for car in cars:
		if is_instance_valid(car):
			best = minf(best, _flat_dist(car.global_position, p))
	return best


## Foot units: when you are out of the car and a police car is near, officers get out (the first at once, then every 9 s).
## Medium: one officer. Hard: an officer and an officer with a dog. Extreme: two dog units and an officer.
func _release_foot(delta: float) -> void:
	var total := int(diff["chase_cars"])
	if city.driving or _foot_released >= total or cars.is_empty():
		return
	_foot_timer -= delta
	if _foot_timer > 0.0:
		return
	var from: Car3D = null
	var best := 999.0
	var p := city.player.global_position
	for car in cars:
		if is_instance_valid(car) and _flat_dist(car.global_position, p) < best:
			best = _flat_dist(car.global_position, p)
			from = car
	if from == null or best > 45.0:
		return
	_foot_timer = 9.0
	var dog := false
	match level_id:
		&"hard": dog = _foot_released == 1
		&"extreme": dog = _foot_released < 2
	var cop := FootCop3D.new()
	cop.name = "FootCop"
	city.add_child(cop)
	cop.setup(city, diff, dog, from.global_position + Vector3(1.5, 0.0, 0.0))
	foot.append(cop)
	_foot_released += 1
	if dog:
		Sfx.play("dog_bark", -3.0, 0.05)
	EventManager.announcement.emit("An officer with a DOG is after you!" if dog else "An officer is on foot after you!")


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
	var spot := city.pick_spawn_spot(target, SPAWN_MIN, SPAWN_MAX, true) # a free street, out of sight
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

## Which road lines a point is on: "H0" / "H1" (streets along x), "V0".."V3" (streets along z).
## A point that is on no road gets the nearest street of each direction (for the player, who walks off the roads).
static func _lines(p: Vector3, nearest_if_none := false) -> Array[String]:
	var out: Array[String] = []
	for i in CityWorld.ROADS_H.size():
		if absf(p.z - float(CityWorld.ROADS_H[i])) < LANE_HALF:
			out.append("H%d" % i)
	for i in CityWorld.ROADS_V.size():
		if absf(p.x - float(CityWorld.ROADS_V[i])) < LANE_HALF:
			out.append("V%d" % i)
	if out.is_empty() and nearest_if_none:
		out.append("H%d" % _nearest_index(CityWorld.ROADS_H, p.z))
		out.append("V%d" % _nearest_index(CityWorld.ROADS_V, p.x))
	return out


static func _nearest_index(values: Array, v: float) -> int:
	var best := 0
	for i in values.size():
		if absf(float(values[i]) - v) < absf(float(values[best]) - v):
			best = i
	return best


## Where to head next to get from `car` to `player` along the streets (also used by the goons on foot).
static func street_waypoint(car: Vector3, player: Vector3) -> Vector3:
	return _waypoint(car, player)


static func _waypoint(car: Vector3, player: Vector3) -> Vector3:
	var cl := _lines(car)
	var pl := _lines(player, true)
	for line in cl:
		if line in pl:
			return player # same street: drive straight at the player
	if cl.is_empty():
		return Vector3(car.x, 0.0, float(CityWorld.ROADS_H[_nearest_index(CityWorld.ROADS_H, car.z)])) # off the roads: back to a street
	var line := cl[0]
	if line.begins_with("H"):
		# along this street to the side street that leads to the player
		var vx := float(CityWorld.ROADS_V[_nearest_index(CityWorld.ROADS_V, player.x)])
		for l in pl:
			if l.begins_with("V"):
				vx = float(CityWorld.ROADS_V[int(l.substr(1))])
		return Vector3(vx, 0.0, car.z)
	# on a side street: to the street (along x) that leads to the player
	var hz := float(CityWorld.ROADS_H[_nearest_index(CityWorld.ROADS_H, player.z)])
	for l in pl:
		if l.begins_with("H"):
			hz = float(CityWorld.ROADS_H[int(l.substr(1))])
	return Vector3(car.x, 0.0, hz)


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
	var wedged: float = _wedged.get(car, 0.0)
	if absf(car.speed) < 1.0 and to.length() > 5.0:
		stuck += delta
		wedged += delta
	else:
		stuck = maxf(stuck - delta, 0.0)
		wedged = maxf(wedged - delta * 2.0, 0.0)
	_stuck[car] = stuck
	_wedged[car] = wedged
	if wedged > WEDGED_TIME:
		# wedged for good (a corner, a prop): the car appears again on a free street, so the chase never silently dies
		_wedged[car] = 0.0
		_stuck[car] = 0.0
		var here := city.player.global_position
		var spot := city.pick_spawn_spot(here, SPAWN_MIN, SPAWN_MAX, true)
		car.global_position = spot
		car.rotation.y = atan2(here.x - spot.x, here.z - spot.z)
		car.speed = 0.0
		return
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
			if Time.get_ticks_msec() - _last_ram_ms > 700:
				_last_ram_ms = Time.get_ticks_msec()
				Sfx.play("police_car_ram", -3.0, 0.05)
		car.speed *= 0.85


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func cleanup() -> void:
	if heli != null:
		heli.queue_free()
		heli = null
	for u in foot:
		if is_instance_valid(u):
			u.queue_free()
	foot.clear()
	for car in cars:
		if is_instance_valid(car):
			car.queue_free()
	cars.clear()
