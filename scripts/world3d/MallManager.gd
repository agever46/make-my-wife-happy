class_name MallManager
extends Node
## The rules of the mall: hold interact at a display case to buy that gift; the car on the street takes you back.
## Same interface as ShopManager / HeistManager (registered as Campaign.heist, "the site you are at").

const BUY_TIME := 1.0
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
	var need := LEAVE_TIME if station_id == &"mall_car" else BUY_TIME
	_progress += delta
	if _progress >= need:
		_progress = 0.0
		_complete(station_id)
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / need, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName) -> bool:
	return stations.has(station_id) and (station_id.begins_with("gift_") or station_id == &"mall_car")


## The bubble over a case shows only for the gift she wants right now.
func is_needed(station_id: StringName) -> bool:
	if station_id == &"mall_car":
		return true
	return station_id.begins_with("gift_") and _gift_of(station_id) == Campaign.current()["id"] and not Campaign.has_current_gift()


func icon_for(station_id: StringName) -> StringName:
	if station_id == &"mall_car":
		return &"house"
	return _icon_of(_gift_of(station_id))


func status_text() -> String:
	return ""


func _gift_of(station_id: StringName) -> StringName:
	return stations[station_id].def["gift"]


func _icon_of(gift: StringName) -> StringName:
	for demand in Campaign.DEMANDS:
		if demand["id"] == gift:
			return demand["icon"]
	return &"money_bag"


func _complete(station_id: StringName) -> void:
	var station: Station3D = stations[station_id]
	var at := station.global_position + Vector3(0, 2.3, 0.4)
	if station_id == &"mall_car":
		Campaign.to_city(&"mall", false)
		return
	var gift := _gift_of(station_id)
	var demand: Dictionary = {}
	for d in Campaign.DEMANDS:
		if d["id"] == gift:
			demand = d
	if Campaign.gifts.has(gift):
		world.popup("You already bought it", at, Color(0.9, 0.9, 0.9))
	elif gift != Campaign.current()["id"]:
		world.popup("She does not want this yet", at, Color(1.0, 0.85, 0.5))
	elif Campaign.buy_gift(gift):
		world.popup("BOUGHT! Take it home to her", at, Color(0.5, 1.0, 0.6))
	else:
		world.popup("Need $ %d more" % (int(demand["price"]) - GameManager.money), at, Color(1.0, 0.5, 0.45))
