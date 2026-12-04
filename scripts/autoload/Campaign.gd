extends Node
## The crime story (Autoload: Campaign). PURE LOGIC + scene switching.
##
## The wife wants expensive things, one after another. You earn the money by robbing the bank (heist scene),
## come home and pay her. Spend a gift on her and she is happy for a while; make her happy with all of them and you win.
## Hub stations: `wife` (pay for the current wish) and `car` (drive off to rob the bank).
## During a heist the active HeistManager answers for its own stations (loot, vault, getaway van).

signal demand_changed(demand: Dictionary)
signal demand_met(demand: Dictionary)
signal heist_started
signal heist_ended(success: bool, loot: int)

const HEIST_SCENE := "res://scenes/Heist.tscn"
const HOME_SCENE := "res://scenes/Main.tscn"

const DEMANDS := [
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
## The HeistManager of the heist scene that is running (set by it), or null at home.
var heist: Node = null

var _progress := 0.0
var _last_station: StringName = &""


func _ready() -> void:
	GameManager.game_started.connect(_on_game_started)


func _on_game_started() -> void:
	index = 0
	heists_done = 0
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
			start_heist()
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / needed, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName, _held: StringName) -> bool:
	if not GameMode.is_crime():
		return false
	if heist != null:
		return heist.can_work(station_id)
	if station_id == &"wife":
		return can_afford() and index < DEMANDS.size()
	return station_id == &"car"


## Floating task bubble on stations (see Station3D).
func is_station_needed(station_id: StringName) -> bool:
	if not GameMode.is_crime():
		return false
	if heist != null:
		return heist.is_needed(station_id)
	return station_id == &"car" or (station_id == &"wife" and can_afford())


func icon_item_for(station_id: StringName) -> StringName:
	if heist != null:
		return heist.icon_for(station_id)
	if station_id == &"wife":
		return current()["icon"]
	return &"money_bag"


# --- story -----------------------------------------------------------------------------

func _pay() -> void:
	var demand := current()
	GameManager.add_money(-int(demand["price"]))
	GameManager.add_happiness(GIFT_HAPPINESS)
	demand_met.emit(demand)
	index += 1
	if index >= DEMANDS.size():
		GameManager.win_day()
	else:
		demand_changed.emit(current())


func start_heist() -> void:
	heist_started.emit()
	get_tree().change_scene_to_file.call_deferred(HEIST_SCENE)


## Called by the heist when it is over. Success: the loot is yours. Busted: you pay a fine and she is upset.
func finish_heist(success: bool, loot: int) -> void:
	heists_done += 1
	if success:
		GameManager.add_money(loot)
	else:
		GameManager.add_money(-mini(GameManager.money, maxi(100, int(GameManager.money * 0.1))))
		GameManager.remove_happiness(BUSTED_PENALTY)
	heist = null
	heist_ended.emit(success, loot)
	go_home()


func go_home() -> void:
	heist = null
	get_tree().change_scene_to_file.call_deferred(HOME_SCENE)


## A fresh run after game over.
func restart_run() -> void:
	started = false
	GameManager.start_game()
	go_home()
