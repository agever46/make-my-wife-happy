class_name BrokerManager
extends Node
## The rules of the info broker: hold E at the desk to sell every file you carry; the car outside takes you back.
## Same interface as the other "site" managers (Campaign.heist).

const SELL_TIME := 1.0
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
	var need := LEAVE_TIME if station_id == &"broker_car" else SELL_TIME
	_progress += delta
	if _progress >= need:
		_progress = 0.0
		_complete(station_id)
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / need, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName) -> bool:
	return stations.has(station_id) and (station_id == &"sell_desk" or station_id == &"broker_car")


func is_needed(station_id: StringName) -> bool:
	return station_id == &"broker_car" or (station_id == &"sell_desk" and Campaign.intel_count() > 0)


func icon_for(station_id: StringName) -> StringName:
	return &"house" if station_id == &"broker_car" else &"money_bag"


func status_text() -> String:
	return ""


func _complete(station_id: StringName) -> void:
	var station: Station3D = stations[station_id]
	var at := station.global_position + Vector3(0, 2.4, 0.4)
	if station_id == &"broker_car":
		Campaign.to_city(&"broker", false)
		return
	var paid := Campaign.sell_intel()
	if paid > 0:
		world.popup("SOLD!  + $ %d" % paid, at, Color(0.5, 1.0, 0.6))
	else:
		world.popup("No files to sell", at, Color(0.9, 0.9, 0.9))
