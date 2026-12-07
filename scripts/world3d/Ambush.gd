class_name Ambush
extends Node
## The Vermillion family's goons: a few men in black suits who come for you in the city. They are not the police: no sirens,
## no arrest. If they catch you they beat you up (you lose cash and she gets upset). They are a little slower than you
## on foot. Get more than 45 m away from all of them for 8 seconds, or go inside a building, and they give up.

const CATCH_RANGE := 1.4
const GIVE_UP_RANGE := 45.0
const GIVE_UP_TIME := 8.0
const SPAWN_MIN := 35.0 # the goons appear on a free street at least this far from you (out of sight) ...
const SPAWN_MAX := 65.0 # ... and close enough to reach you in about ten seconds
const MIN_CHASE := 20.0 # they never give up before this many seconds
const TRACK_EVERY := 3.0 # they follow your trail: every few seconds they learn roughly where you are, if you are not hiding

var city: CityWorld
var goons: Array[FootCop3D] = []
var _away := 0.0
var _age := 0.0
var _track := 0.0
var _known := Vector3.ZERO
var _done := false


func setup(city_world: CityWorld, count: int) -> void:
	city = city_world
	var level := {"cop_speed": 4.7, "cop_sight": 40.0}
	var player := city.player.global_position
	var spot := city.pick_spawn_spot(player, SPAWN_MIN, SPAWN_MAX, false)
	for i in count:
		var g := FootCop3D.new()
		g.name = "Goon"
		city.add_child(g)
		g.setup(city, level, false, spot + Vector3(float(i) * 1.2, 0.0, 0.0), "Char_Agent")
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
	_age += delta
	_track += delta
	if sees:
		_known = target
		_track = 0.0
	elif _track >= TRACK_EVERY and not city._hiding:
		_track = 0.0
		_known = target + Vector3(randf_range(-5.0, 5.0), 0.0, randf_range(-5.0, 5.0))
	for g in goons:
		if is_instance_valid(g):
			# along the streets when a building is in the way (the goons come from far away and cannot find a path around it)
			var goal := _known
			if not city.line_clear(g.global_position, _known):
				goal = Pursuit.street_waypoint(g.global_position, _known)
			g.step(delta, goal)
	if nearest < CATCH_RANGE and not city._hiding:
		_done = true
		Campaign.family_beating()
		_clear()
		return
	if _age > MIN_CHASE and nearest > GIVE_UP_RANGE:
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
