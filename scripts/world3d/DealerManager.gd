class_name DealerManager
extends Node
## The rules of the car dealer: hold E at a podium to buy that car (you drive it from now on) or to switch to one you own.
## Same interface as the other "site" managers (Campaign.heist).

const BUY_TIME := 1.1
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
	var need := LEAVE_TIME if station_id == &"dealer_car" else BUY_TIME
	_progress += delta
	if _progress >= need:
		_progress = 0.0
		_complete(station_id)
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / need, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName) -> bool:
	return stations.has(station_id) and (station_id.begins_with("car_") or station_id == &"dealer_car")


func is_needed(station_id: StringName) -> bool:
	if station_id == &"dealer_car":
		return true
	return station_id.begins_with("car_") and _car_of(station_id) != Campaign.car_model


func icon_for(station_id: StringName) -> StringName:
	return &"house" if station_id == &"dealer_car" else &"sports_car"


func status_text() -> String:
	return ""


func _car_of(station_id: StringName) -> StringName:
	return stations[station_id].def["car"]


func _complete(station_id: StringName) -> void:
	var station: Station3D = stations[station_id]
	var at := station.global_position + Vector3(0, 2.6, 0.4)
	if station_id == &"dealer_car":
		Campaign.to_city(&"car_dealer", false)
		return
	var id := _car_of(station_id)
	var name: String = Cars.MODELS[id]["name"]
	if id == Campaign.car_model:
		world.popup("You drive this one", at, Color(0.9, 0.95, 1.0))
		return
	match Campaign.buy_or_select_car(id):
		"bought":
			world.popup("BOUGHT: %s!" % name, at, Color(0.5, 1.0, 0.6))
		"switched":
			world.popup("Now driving: %s" % name, at, Color(0.9, 0.95, 1.0))
		_:
			world.popup("Need $ %d more" % (int(Cars.MODELS[id]["price"]) - GameManager.money), at, Color(1.0, 0.5, 0.45))
