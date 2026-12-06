class_name PatrolCall
extends Node
## Police career, first small piece: a patrol call. At the police station you take a shift call: a thief runs out of a house
## and flees across the city on foot. You are the cop: catch him (stay within 1.6 m for a moment) before the timer runs out.
## Pay is honest money. No gun needed: this is an arrest, cartoon style.

signal finished(caught: bool)

const TIME := 80.0
const THIEF_SPEED := 4.6 # the player walks 5.4, so he can be caught
const CATCH_RANGE := 1.6
const CATCH_TIME := 0.7
const PAY := 300

var city: CityWorld
var time_left := TIME
var thief: Node3D
var _goal := Vector3.ZERO
var _repick := 0.0
var _hold := 0.0
var _label: Label3D
var _done := false


func setup(c: CityWorld) -> void:
	city = c
	var houses := Properties.houses()
	var origin := city.player.global_position
	var options: Array = []
	for h in houses:
		var d: Vector3 = city._doors[h]
		if Vector2(d.x - origin.x, d.z - origin.z).length() > 25.0:
			options.append(d)
	var start: Vector3 = options[randi() % options.size()] + Vector3(0.0, 0.0, 1.5)
	thief = ModelLoader.spawn("Char_Ped_B")
	thief.scale = Vector3.ONE * Pedestrian3D.WALKER_SCALE
	city.add_child(thief)
	thief.global_position = Vector3(start.x, 0.0, start.z)
	_label = Label3D.new()
	_label.text = "THIEF!"
	_label.font_size = 56
	_label.pixel_size = 0.008
	_label.modulate = Color(1.0, 0.3, 0.3)
	_label.outline_size = 12
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.position = Vector3(0.0, 2.6, 0.0)
	thief.add_child(_label)
	_pick_goal()
	EventManager.announcement.emit("PATROL CALL!  A thief ran out of a house. Catch him!")


func distance() -> float:
	return Vector2(thief.global_position.x - city.player.global_position.x, thief.global_position.z - city.player.global_position.z).length()


func _pick_goal() -> void:
	var me := city.player.global_position
	var best := thief.global_position
	var best_score := -1.0
	for i in 8:
		var p := thief.global_position + Vector3(randf_range(-30.0, 30.0), 0.0, randf_range(-20.0, 20.0))
		p.x = clampf(p.x, 4.0, CityWorld.SIZE.x - 4.0)
		p.z = clampf(p.z, 4.0, CityWorld.SIZE.y - 4.0)
		if city.blocked_for_foot(Vector2(p.x, p.z), 0.5):
			continue
		var score := Vector2(p.x - me.x, p.z - me.z).length()
		if score > best_score:
			best_score = score
			best = p
	_goal = best
	_repick = 3.0


func _physics_process(delta: float) -> void:
	if _done or thief == null:
		return
	if city.pursuit != null and city.pursuit.is_active():
		_finish(false, "The shift is over: the police are after YOU")
		return
	time_left -= delta
	_repick -= delta
	var to := _goal - thief.global_position
	to.y = 0.0
	if _repick <= 0.0 or to.length() < 1.0 or distance() < 5.0 and _repick < 2.0:
		_pick_goal()
	var dir := to.normalized()
	var step := dir * THIEF_SPEED * delta
	var np := thief.global_position + step
	if city.blocked_for_foot(Vector2(np.x, np.z), 0.4):
		# slide along one axis, else pick a new way
		var nx := thief.global_position + Vector3(step.x, 0.0, 0.0)
		var nz := thief.global_position + Vector3(0.0, 0.0, step.z)
		if not city.blocked_for_foot(Vector2(nx.x, nx.z), 0.4):
			np = nx
		elif not city.blocked_for_foot(Vector2(nz.x, nz.z), 0.4):
			np = nz
		else:
			np = thief.global_position
			_pick_goal()
	thief.global_position = np
	if dir.length() > 0.1:
		thief.rotation.y = lerp_angle(thief.rotation.y, atan2(dir.x, dir.z), delta * 8.0)
	if not city.driving and distance() < CATCH_RANGE:
		_hold += delta
		if _hold >= CATCH_TIME:
			_finish(true, "ARRESTED!  +$%d (honest money)" % PAY)
			return
	else:
		_hold = maxf(_hold - delta, 0.0)
	if time_left <= 0.0:
		_finish(false, "The thief got away")


func _finish(caught: bool, msg: String) -> void:
	_done = true
	if caught:
		Campaign.earn_legal(PAY)
		Campaign.add_rep(30)
	EventManager.announcement.emit(msg)
	if is_instance_valid(thief):
		thief.queue_free()
	finished.emit(caught)
	queue_free()


func hud_text() -> String:
	return "PATROL: catch the thief   %d s   %d m away   ($%d)" % [int(time_left), int(distance()), PAY]
