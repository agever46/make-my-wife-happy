class_name Ambush
extends Node
## The Vermillion family's goons: a few men in black suits who come for you in the city. They are not the police: no sirens,
## no arrest. If they catch you they beat you up (you lose cash and she gets upset). They are a little slower than you
## on foot. Get more than 45 m away from all of them for 8 seconds, or go inside a building, and they give up.

const CATCH_RANGE := 1.4
const GIVE_UP_RANGE := 45.0
const GIVE_UP_TIME := 8.0

var city: CityWorld
var goons: Array[FootCop3D] = []
var _away := 0.0
var _known := Vector3.ZERO
var _done := false


func setup(city_world: CityWorld, count: int) -> void:
	city = city_world
	var level := {"cop_speed": 4.7, "cop_sight": 40.0}
	var player := city.player.global_position
	var spots: Array[Vector3] = []
	for hz: float in CityWorld.ROADS_H:
		spots.append(Vector3(2.0, 0.0, hz))
		spots.append(Vector3(CityWorld.SIZE.x - 2.0, 0.0, hz))
	for vx: float in CityWorld.ROADS_V:
		spots.append(Vector3(vx, 0.0, 3.0))
		spots.append(Vector3(vx, 0.0, CityWorld.SIZE.y - 3.0))
	spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return Vector2(a.x - player.x, a.z - player.z).length() > Vector2(b.x - player.x, b.z - player.z).length())
	for i in count:
		var g := FootCop3D.new()
		g.name = "Goon"
		city.add_child(g)
		g.setup(city, level, false, spots[i % 3] + Vector3(float(i) * 1.2, 0.0, 0.0), "Char_Agent")
		goons.append(g)
	_known = player


func _physics_process(delta: float) -> void:
	if _done or not GameManager.is_playing():
		return
	var target := city.player.global_position
	var nearest := 999.0
	var sees := false
	for g in goons:
		if not is_instance_valid(g):
			continue
		g.sense(target, city._hiding)
		sees = sees or g.sees_player
		nearest = minf(nearest, g.distance_to(target))
	if sees:
		_known = target
	for g in goons:
		if is_instance_valid(g):
			g.step(delta, _known)
	if nearest < CATCH_RANGE and not city._hiding:
		_done = true
		Campaign.family_beating()
		_clear()
		return
	if nearest > GIVE_UP_RANGE:
		_away += delta
		if _away >= GIVE_UP_TIME:
			_done = true
			EventManager.announcement.emit("The goons lost you")
			_clear()
	else:
		_away = 0.0


func nearest_distance() -> float:
	var best := 999.0
	for g in goons:
		if is_instance_valid(g):
			best = minf(best, g.distance_to(city.player.global_position))
	return best


func is_active() -> bool:
	return not _done


func _clear() -> void:
	for g in goons:
		if is_instance_valid(g):
			g.queue_free()
	goons.clear()
