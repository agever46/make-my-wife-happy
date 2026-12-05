class_name ShopManager
extends Node
## The rules of the gun shop: buy a weapon (and it is equipped), equip one you own, buy the vest, drive home.
## Registered as Campaign.heist (the "site" the husband is at), so Player3D reaches it through Campaign.try_work().

const BUY_TIME := 0.9
const LEAVE_TIME := 0.7

var alarm := false # (the same interface as HeistManager)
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
	var need := LEAVE_TIME if station_id == &"shop_car" else BUY_TIME
	_progress += delta
	if _progress >= need:
		_progress = 0.0
		_complete(station_id)
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / need, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName) -> bool:
	return stations.has(station_id) and (station_id.begins_with("rack_") or station_id == &"vest_stand" or station_id == &"shop_car")


func is_needed(station_id: StringName) -> bool:
	if station_id == &"vest_stand":
		return not Campaign.has_vest
	if station_id.begins_with("rack_"):
		return Campaign.equipped != _weapon_of(station_id)
	return station_id == &"shop_car"


func icon_for(station_id: StringName) -> StringName:
	if station_id == &"vest_stand":
		return &"vest"
	if station_id.begins_with("rack_"):
		return Weapons.get_def(_weapon_of(station_id))["icon"]
	return &"house"


func status_text() -> String:
	return ""


func _weapon_of(station_id: StringName) -> StringName:
	return stations[station_id].def.get("weapon", &"pistol")


func _complete(station_id: StringName) -> void:
	var station: Station3D = stations[station_id]
	var at := station.global_position + Vector3(0, 2.4, 0.4)
	if station_id == &"shop_car":
		Campaign.to_city(&"gun_shop", false)
		return
	if station_id == &"vest_stand":
		if Campaign.has_vest:
			world.popup("You already wear it", at, Color(0.9, 0.9, 0.9))
		elif Campaign.buy_vest():
			world.popup("VEST ON! +%d health" % int(Weapons.VEST_BONUS), at, Color(0.5, 1.0, 0.6))
		else:
			world.popup("Need $ %d" % (Weapons.VEST_PRICE - GameManager.money), at, Color(1.0, 0.5, 0.45))
		return
	var weapon := _weapon_of(station_id)
	var def := Weapons.get_def(weapon)
	if Campaign.owns(weapon):
		Campaign.equip(weapon)
		world.popup("%s equipped" % def["name"], at, Color(0.9, 0.95, 1.0))
	elif Campaign.buy_weapon(weapon):
		world.popup("BOUGHT: %s!" % def["name"], at, Color(0.5, 1.0, 0.6))
	else:
		world.popup("Need $ %d more" % (int(def["price"]) - GameManager.money), at, Color(1.0, 0.5, 0.45))
