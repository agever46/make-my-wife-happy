extends Node
## The crime story (Autoload: Campaign). PURE LOGIC + scene switching.
##
## The wife wants expensive things, one after another. You earn the money by robbing the bank (heist scene),
## come home and pay her. Spend a gift on her and she is happy for a while; make her happy with all of them and you win.
## Hub stations: `wife` (pay for the current wish) and `car` (drive off to rob the bank).
## During a heist the active HeistManager answers for its own stations (loot, vault, getaway van).

signal demand_changed(demand: Dictionary)
signal demand_met(demand: Dictionary)
## The car was used: ask the player where to drive (see CarMenu).
signal destinations_requested
signal inventory_changed
## A police chase through the city begins / ends.
signal pursuit_started
signal pursuit_ended(escaped: bool)
signal heist_started
signal heist_ended(success: bool, loot: int)

const HEIST_SCENE := "res://scenes/Heist.tscn"
const SHOP_SCENE := "res://scenes/Shop.tscn"
const MALL_SCENE := "res://scenes/Mall.tscn"
const GARAGE_SCENE := "res://scenes/Garage.tscn"
const BROKER_SCENE := "res://scenes/Broker.tscn"
const DEALER_SCENE := "res://scenes/Dealer.tscn"

## Where the car can go. unlock = number of successful heists needed.
const DESTINATIONS := {
	&"city_bank": {"title": "City Bank", "icon": &"bank", "unlock": 0, "layout": "res://scripts/world3d/BankLayout.gd", "difficulty": &"easy",
		"desc": "Small and easy: slow police, little money. Any car will do. Loot about $ 3,800."},
	&"downtown_bank": {"title": "Downtown Bank", "icon": &"bank", "unlock": 1, "layout": "res://scripts/world3d/DowntownLayout.gd", "difficulty": &"medium",
		"desc": "Two vault doors, more guards, tougher police. Loot about $ 16,000."},
	&"casino": {"title": "Lucky Palace Casino", "icon": &"casino", "unlock": 2, "min_car": 1, "layout": "res://scripts/world3d/CasinoLayout.gd", "difficulty": &"hard",
		"desc": "Slot machines, the cage and a high-roller vault. Tough security. Needs at least a Sedan. Loot about $ 18,000."},
	&"agency": {"title": "Bureau of Nosy Affairs", "icon": &"agency", "unlock": 3, "min_car": 2, "layout": "res://scripts/world3d/AgencyLayout.gd", "difficulty": &"extreme",
		"desc": "A secret agency. Steal its files, sell them to the broker. Needs a Sports Coupe or better."},
	&"broker": {"title": "Mr. Whisper's Info Shop", "icon": &"broker", "unlock": 0, "layout": "",
		"desc": "Sells the stolen files for cash."},
	&"gun_shop": {"title": "Gun Shop", "icon": &"gun_shop", "unlock": 0, "layout": "",
		"desc": "Buy weapons and a bulletproof vest."},
	&"mall": {"title": "Shopping Mall", "icon": &"mall", "unlock": 0, "layout": "",
		"desc": "Buy the gifts your wife wants."},
}
const HOME_SCENE := "res://scenes/Main.tscn"
const CITY_SCENE := "res://scenes/City.tscn"

const DEMANDS := [
	{"id": &"necklace", "title": "a GOLD NECKLACE", "short": "Gold necklace", "price": 1200, "icon": &"necklace"},
	{"id": &"ring", "title": "a DIAMOND RING", "short": "Diamond ring", "price": 2000, "icon": &"ring"},
	{"id": &"coat", "title": "a FUR COAT", "short": "Fur coat", "price": 3500, "icon": &"coat"},
	{"id": &"trip", "title": "a HOLIDAY IN PARIS", "short": "Holiday in Paris", "price": 5500, "icon": &"plane"},
	{"id": &"car", "title": "a SPORTS CAR", "short": "Sports car", "price": 9000, "icon": &"sports_car"},
	{"id": &"house", "title": "a MANSION", "short": "Mansion", "price": 15000, "icon": &"house"},
]
const PAY_TIME := 1.2
const START_HEIST_TIME := 1.0
## Wife-O-Meter reward for a gift; a failed heist costs her patience.
const GIFT_HAPPINESS := 40.0
const BUSTED_PENALTY := 12.0

var index := 0
var started := false
var heists_done := 0
var successful_heists := 0
## Where the next heist goes (a key of DESTINATIONS).
var target: StringName = &"city_bank"
var owned: Array[StringName] = [&"pistol"]
var equipped: StringName = &"pistol"
var has_vest := false
## Gifts bought at the mall that she has not got yet (ids of DEMANDS).
var gifts: Array[StringName] = []
## During a police chase the loot is still "hot": you only keep it if you get away.
## Bought at the costume shop: on foot, the police cannot recognise you from afar. Ends with the chase.
var disguised := false
## The clothes you wear (see the clothes shop): dark clothes are harder to spot.
var outfit: StringName = &"default"
var outfits_owned: Array[StringName] = [&"default"]
## The police-scanner app on the phone (bought once).
var scanner_installed := false
var pursuit_active := false
var pursuit_level: StringName = &"medium"
var pending_loot := 0
var pending_intel := {}
## Stolen files you carry: intel id -> how many. Sell them at the broker.
var intel := {}
## The broker's mood today: prices x this (changes every time you come back).
var market := 1.0

## The car: which model you drive, which ones you own, their upgrade levels and condition (0-100).
var car_model: StringName = &"starter"
var cars_owned: Array[StringName] = [&"starter"]
var car_upgrades := {}
var car_condition := {}
## Where the player appears when the city scene starts: the building (a key of CityWorld.BUILDINGS) and whether he sits in the car.
var city_arrival := {"place": &"home", "in_car": true}
## The car stays where it was parked. Vector3.INF = "not parked yet, put it at the curb of the arrival place".
var car_pos := Vector3.INF
var car_yaw := 0.0
## The HeistManager of the heist scene that is running (set by it), or null at home.
var heist: Node = null

var _progress := 0.0
var _last_station: StringName = &""


func _ready() -> void:
	GameManager.game_started.connect(_on_game_started)


func _on_game_started() -> void:
	index = 0
	heists_done = 0
	successful_heists = 0
	target = &"city_bank"
	owned = [&"pistol"]
	equipped = &"pistol"
	has_vest = false
	gifts = []
	pursuit_active = false
	disguised = false
	outfit = &"default"
	outfits_owned = [&"default"]
	scanner_installed = false
	pending_loot = 0
	pending_intel = {}
	intel = {}
	market = 1.0
	car_model = &"starter"
	cars_owned = [&"starter"]
	car_upgrades = {}
	car_condition = {}
	_progress = 0.0
	started = true
	demand_changed.emit(current())


## Home scene: start the story once (a returning player coming back from the bank keeps going).
func begin_if_needed() -> void:
	if not started or GameManager.state == GameManager.GameState.GAME_OVER or GameManager.state == GameManager.GameState.VICTORY:
		GameManager.start_game()
	else:
		demand_changed.emit(current())


func current() -> Dictionary:
	return DEMANDS[mini(index, DEMANDS.size() - 1)]


func can_afford() -> bool:
	return GameManager.money >= int(current()["price"])


# --- interaction (called by Player3D while the interact key is held) ------------------

func try_work(station_id: StringName, _held: StringName, delta: float) -> Dictionary:
	if not GameMode.is_crime():
		return {}
	if heist != null:
		return heist.try_work(station_id, delta)
	if not can_work(station_id, _held):
		_progress = 0.0
		return {}
	if station_id != _last_station:
		_progress = 0.0
	_last_station = station_id
	var needed := PAY_TIME if station_id == &"wife" else START_HEIST_TIME
	_progress += delta
	if _progress >= needed:
		_progress = 0.0
		if station_id == &"wife":
			_pay()
		else:
			to_city(&"home", true) # the car in the yard: get in and drive
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / needed, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName, _held: StringName) -> bool:
	if not GameMode.is_crime():
		return false
	if heist != null:
		return heist.can_work(station_id)
	if station_id == &"wife":
		return has_current_gift() and index < DEMANDS.size()
	return station_id == &"car"


## Floating task bubble on stations (see Station3D).
func is_station_needed(station_id: StringName) -> bool:
	if not GameMode.is_crime():
		return false
	if heist != null:
		return heist.is_needed(station_id)
	return station_id == &"car" or (station_id == &"wife" and has_current_gift())


func icon_item_for(station_id: StringName) -> StringName:
	if heist != null:
		return heist.icon_for(station_id)
	if station_id == &"wife":
		return current()["icon"]
	return &"money_bag"


# --- story -----------------------------------------------------------------------------

func has_current_gift() -> bool:
	return gifts.has(current()["id"])


## Buys a gift at the mall (the money goes, the gift waits in your bag until you give it to her).
func buy_gift(id: StringName) -> bool:
	for demand in DEMANDS:
		if demand["id"] == id:
			if gifts.has(id) or GameManager.money < int(demand["price"]):
				return false
			GameManager.add_money(-int(demand["price"]))
			gifts.append(id)
			inventory_changed.emit()
			demand_changed.emit(current())
			return true
	return false


## Where the next useful trip goes (the city map marks it): the gift is bought -> home; enough money -> the mall; else rob a bank.
func objective_place() -> StringName:
	if index >= DEMANDS.size():
		return &"home"
	if not intel.is_empty():
		return &"broker"
	if has_current_gift():
		return &"home"
	if can_afford():
		return &"mall"
	return &"downtown_bank" if successful_heists >= 3 and int(current()["price"]) - GameManager.money > 6000 else &"city_bank"


func _pay() -> void:
	var demand := current()
	gifts.erase(demand["id"])
	GameManager.add_happiness(GIFT_HAPPINESS)
	demand_met.emit(demand)
	index += 1
	if index >= DEMANDS.size():
		GameManager.win_day()
	else:
		demand_changed.emit(current())


## A door in the city: the downtown bank stays locked until you have robbed a bank.
func destination_unlocked_for_door(id: StringName) -> bool:
	return door_locked_reason(id) == ""


func destination_unlocked(id: StringName) -> bool:
	return successful_heists >= int(DESTINATIONS[id]["unlock"])


## 0 = Old Beater ... 3 = Supercar.
func car_tier() -> int:
	return maxi(Cars.ORDER.find(car_model), 0)


## Why a door in the city is shut (empty string = open). Dangerous places need robberies done and a good getaway car.
func door_locked_reason(id: StringName) -> String:
	if not DESTINATIONS.has(id):
		return ""
	var info: Dictionary = DESTINATIONS[id]
	if successful_heists < int(info["unlock"]):
		return "LOCKED: rob %d more bank(s)" % (int(info["unlock"]) - successful_heists)
	var need := int(info.get("min_car", 0))
	if car_tier() < need:
		return "LOCKED: needs a %s or better" % Cars.MODELS[Cars.ORDER[need]]["name"]
	return ""


## Drive to a destination of the car menu.
func go_to(id: StringName) -> void:
	if not DESTINATIONS.has(id) or not destination_unlocked(id):
		return
	if id == &"gun_shop":
		get_tree().change_scene_to_file.call_deferred(SHOP_SCENE)
	elif id == &"mall":
		get_tree().change_scene_to_file.call_deferred(MALL_SCENE)
	else:
		target = id
		start_heist()


func start_heist() -> void:
	heist_started.emit()
	get_tree().change_scene_to_file.call_deferred(HEIST_SCENE)


## The building script of the current heist target (BankLayout or DowntownLayout).
func layout_for_target() -> GDScript:
	return load(DESTINATIONS[target]["layout"]) as GDScript


# --- the gun shop ---------------------------------------------------------------------------

func owns(weapon: StringName) -> bool:
	return owned.has(weapon)


## Buys a weapon (and equips it). Returns false when you cannot afford it.
func buy_weapon(weapon: StringName) -> bool:
	var price := int(Weapons.get_def(weapon)["price"])
	if owns(weapon) or GameManager.money < price:
		return false
	GameManager.add_money(-price)
	owned.append(weapon)
	equipped = weapon
	inventory_changed.emit()
	return true


func buy_vest() -> bool:
	if has_vest or GameManager.money < Weapons.VEST_PRICE:
		return false
	GameManager.add_money(-Weapons.VEST_PRICE)
	has_vest = true
	inventory_changed.emit()
	return true


func equip(weapon: StringName) -> void:
	if owns(weapon):
		equipped = weapon
		inventory_changed.emit()


## Called by the heist when it is over. Success: the loot is yours (but if the alarm went off and the place is dangerous, the
## police chase you through the city first: get away to keep it). Busted: you pay a fine and she is upset.
func finish_heist(success: bool, loot: int, stolen: Dictionary = {}, alarmed: bool = false) -> void:
	heists_done += 1
	var level: StringName = DESTINATIONS[target].get("difficulty", &"medium")
	var chase: bool = success and alarmed and int(Difficulty.get_level(level)["chase_cars"]) > 0 and (loot > 0 or not stolen.is_empty())
	if success and not chase:
		_bank_loot(loot, stolen)
	elif not success:
		_get_busted()
	heist = null
	heist_ended.emit(success, loot)
	if chase:
		pursuit_active = true
		pursuit_level = level
		pending_loot = loot
		pending_intel = stolen
		pursuit_started.emit()
	to_city(target, chase) # back on the street; behind the wheel if the police are after you


func _bank_loot(loot: int, stolen: Dictionary) -> void:
	if loot > 0 or not stolen.is_empty():
		successful_heists += 1
	GameManager.add_money(loot)
	for id in stolen:
		intel[id] = int(intel.get(id, 0)) + int(stolen[id])
	inventory_changed.emit()


func _get_busted() -> void:
	GameManager.add_money(-mini(GameManager.money, maxi(100, int(GameManager.money * 0.1))))
	GameManager.remove_happiness(BUSTED_PENALTY)


## The chase is over: you got away (the loot is yours) or they caught you (it is gone, and you pay).
func end_pursuit(escaped: bool) -> void:
	if not pursuit_active:
		return
	pursuit_active = false
	disguised = false
	if escaped:
		_bank_loot(pending_loot, pending_intel)
	else:
		_get_busted()
	pending_loot = 0
	pending_intel = {}
	pursuit_ended.emit(escaped)
	if not escaped:
		go_home() # a night in the cells, then back to the wife


## Go out onto the street. `place` = the building you come from / stand at; in_car = start behind the wheel.
func to_city(place: StringName, in_car: bool = false) -> void:
	city_arrival = {"place": place, "in_car": in_car}
	car_pos = Vector3.INF # the city puts the car at the curb of that place
	heist = null
	get_tree().change_scene_to_file.call_deferred(CITY_SCENE)


## Walk into a building from the street (the city calls this when you stand at a door).
func enter_building(id: StringName) -> void:
	match id:
		&"home":
			go_home()
		&"gun_shop":
			get_tree().change_scene_to_file.call_deferred(SHOP_SCENE)
		&"mall":
			get_tree().change_scene_to_file.call_deferred(MALL_SCENE)
		&"broker":
			market = randf_range(0.8, 1.35)
			get_tree().change_scene_to_file.call_deferred(BROKER_SCENE)
		&"garage":
			get_tree().change_scene_to_file.call_deferred(GARAGE_SCENE)
		&"car_dealer":
			get_tree().change_scene_to_file.call_deferred(DEALER_SCENE)
		_:
			target = id
			start_heist()


## How easy you are to spot on foot: 1.0 normal, lower is better (dark clothes), higher is worse.
func stealth_factor() -> float:
	return float(Outfits.get_outfit(outfit)["stealth"])


func go_home() -> void:
	heist = null
	get_tree().change_scene_to_file.call_deferred(HOME_SCENE)


## A fresh run after game over.
func restart_run() -> void:
	started = false
	GameManager.start_game()
	go_home()


# --- the car --------------------------------------------------------------------------------------

func car_level(kind: StringName, model: StringName = &"") -> int:
	var m := car_model if model == &"" else model
	return int(car_upgrades.get(m, {}).get(kind, 0))


## Speed, acceleration, handling and reliability of the car you drive, with its upgrades.
func car_stats() -> Dictionary:
	var base: Dictionary = Cars.MODELS[car_model]
	var engine := car_level(&"engine")
	var tires := car_level(&"tires")
	var rel := car_level(&"reliability")
	return {
		"name": base["name"],
		"max_speed": float(base["max_speed"]) + engine * float(Cars.UPGRADES[&"engine"]["speed"]),
		"accel": float(base["accel"]) + engine * float(Cars.UPGRADES[&"engine"]["accel"]),
		"turn": float(base["turn"]) + tires * float(Cars.UPGRADES[&"tires"]["turn"]),
		"reliability": minf(float(base["reliability"]) + rel * float(Cars.UPGRADES[&"reliability"]["reliability"]), 0.98),
	}


func car_cond() -> float:
	return float(car_condition.get(car_model, 100.0))


func set_car_cond(value: float) -> void:
	car_condition[car_model] = clampf(value, 0.0, 100.0)


## Price of the next level of an upgrade, or -1 when it is at the maximum.
func upgrade_price(kind: StringName) -> int:
	var prices: Array = Cars.UPGRADES[kind]["prices"]
	var level := car_level(kind)
	return -1 if level >= prices.size() else int(prices[level])


func buy_upgrade(kind: StringName) -> bool:
	var price := upgrade_price(kind)
	if price < 0 or GameManager.money < price:
		return false
	GameManager.add_money(-price)
	if not car_upgrades.has(car_model):
		car_upgrades[car_model] = {}
	car_upgrades[car_model][kind] = car_level(kind) + 1
	inventory_changed.emit()
	return true


func repair_cost() -> int:
	return int(ceil((100.0 - car_cond()) * Cars.REPAIR_PER_PERCENT))


func repair_car() -> bool:
	var cost := repair_cost()
	if cost <= 0 or GameManager.money < cost:
		return false
	GameManager.add_money(-cost)
	set_car_cond(100.0)
	inventory_changed.emit()
	return true


## Buys a car (and drives it from now on) or just switches to one you own. Returns "bought", "switched" or "" (cannot afford).
func buy_or_select_car(id: StringName) -> String:
	if cars_owned.has(id):
		car_model = id
		inventory_changed.emit()
		return "switched"
	var price := int(Cars.MODELS[id]["price"])
	if GameManager.money < price:
		return ""
	GameManager.add_money(-price)
	cars_owned.append(id)
	car_model = id
	inventory_changed.emit()
	return "bought"


# --- stolen information ---------------------------------------------------------------------------

const INTEL := {
	&"memo": {"name": "Classified memo", "price": 700},
	&"photos": {"name": "Spy photos", "price": 1800},
	&"blackfile": {"name": "BLACK FILE", "price": 4000},
}


func intel_value() -> int:
	var total := 0
	for id in intel:
		total += int(INTEL[id]["price"]) * int(intel[id])
	return int(total * market)


func intel_count() -> int:
	var n := 0
	for id in intel:
		n += int(intel[id])
	return n


## Sell everything to the broker. Returns the money it paid.
func sell_intel() -> int:
	var paid := intel_value()
	if paid <= 0:
		return 0
	GameManager.add_money(paid)
	intel = {}
	inventory_changed.emit()
	return paid
