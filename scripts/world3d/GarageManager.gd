class_name GarageManager
extends Node
## The rules of the garage: hold E at a bench to buy the next level of that upgrade, at the chest to repair the car,
## at the car outside to go back to the street. Same interface as the other "site" managers (Campaign.heist).

const WORK_TIME := 1.0
const LEAVE_TIME := 0.7

var alarm := false
var world: Node
var stations := {}

var _progress := 0.0
var _last: StringName = &""


func _ready() -> void:
	Campaign.heist = self


func _exit_tree() -> void:
	if Campaign.heist == self:
		Campaign.heist = null


func try_work(station_id: StringName, delta: float) -> Dictionary:
	if not can_work(station_id):
		_progress = 0.0
		return {}
	if station_id != _last:
		_progress = 0.0
	_last = station_id
	var need := LEAVE_TIME if station_id == &"garage_car" else WORK_TIME
	_progress += delta
	if _progress >= need:
		_progress = 0.0
		_complete(station_id)
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / need, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName) -> bool:
	return stations.has(station_id) and (_kind(station_id) != &"" or station_id == &"garage_car" or station_id == &"repair" or station_id in [&"camo_spray", &"car_wash"])


func is_needed(station_id: StringName) -> bool:
	if station_id == &"camo_spray":
		return Campaign.camo_cans < Campaign.CAMO_MAX_CANS
	if station_id == &"car_wash":
		return Campaign.camo_on
	if station_id == &"repair":
		return Campaign.repair_cost() > 0
	if _kind(station_id) != &"":
		return Campaign.upgrade_price(_kind(station_id)) >= 0
	return station_id == &"garage_car"


func icon_for(station_id: StringName) -> StringName:
	return &"house" if station_id == &"garage_car" else &"money_bag"


func status_text() -> String:
	return ""


func _kind(station_id: StringName) -> StringName:
	match station_id:
		&"up_engine": return &"engine"
		&"up_tires": return &"tires"
		&"up_reliability": return &"reliability"
	return &""


func _complete(station_id: StringName) -> void:
	var station: Station3D = stations[station_id]
	var at := station.global_position + Vector3(0, 2.3, 0.4)
	if station_id == &"garage_car":
		Campaign.to_city(&"garage", false)
		return
	if station_id == &"camo_spray" or station_id == &"car_wash":
		var msg := Campaign.buy_camo() if station_id == &"camo_spray" else Campaign.wash_car()
		var ok := msg.begins_with("Camo") or msg.begins_with("Washed")
		world.popup(msg, at, Color(0.5, 1.0, 0.6) if ok else Color(1.0, 0.5, 0.45))
		world.refresh()
		return
	if station_id == &"repair":
		var cost := Campaign.repair_cost()
		if cost <= 0:
			world.popup("Your car is as good as new", at, Color(0.9, 0.95, 1.0))
		elif Campaign.repair_car():
			world.popup("REPAIRED!", at, Color(0.5, 1.0, 0.6))
		else:
			world.popup("Need $ %d more" % (cost - GameManager.money), at, Color(1.0, 0.5, 0.45))
		return
	var kind := _kind(station_id)
	var price := Campaign.upgrade_price(kind)
	if price < 0:
		world.popup("Fully upgraded", at, Color(0.9, 0.95, 1.0))
	elif Campaign.buy_upgrade(kind):
		world.popup("%s upgraded!" % Cars.UPGRADES[kind]["name"], at, Color(0.5, 1.0, 0.6))
	else:
		world.popup("Need $ %d more" % (price - GameManager.money), at, Color(1.0, 0.5, 0.45))
