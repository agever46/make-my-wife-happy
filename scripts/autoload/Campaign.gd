extends Node
## The crime story (Autoload: Campaign). PURE LOGIC + scene switching.
##
## The wife wants expensive things, one after another. You earn the money by robbing the bank (heist scene),
## come home and pay her. Spend a gift on her and she is happy for a while; make her happy with all of them and you win.
## Hub stations: `wife` (pay for the current wish) and `car` (drive off to rob the bank).
## During a heist the active HeistManager answers for its own stations (loot, vault, getaway car).

signal demand_changed(demand: Dictionary)
signal demand_met(demand: Dictionary)
## The car in the yard was used: Main starts HomeDrive (you drive out onto the road).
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
## "Honest requests": things she would like that you can pay for with LEGAL money only (delivery jobs and the income of
## your properties). Crime money does not count. It takes longer, but nobody shoots at you. They repeat, a bit bigger each round.
signal honest_changed
const HONEST := [
	{"title": "Dinner out, paid honestly", "target": 300, "happiness": 25.0},
	{"title": "A new dress, paid honestly", "target": 600, "happiness": 30.0},
	{"title": "Help with the bills", "target": 1000, "happiness": 35.0},
	{"title": "A family day out", "target": 1600, "happiness": 45.0},
]
## Reputation (the 30 ranks), heat (how hard the police look for you) and the Vermillion crime family: see docs/REPUTATION.md.
signal standing_changed
const FAMILY_NOTES := [
	"",
	"A LETTER: \"We have noticed you. Pay us respect or we take our share.\"  - The Vermillion family",
	"The Vermillion family wants you out of the way. Watch your car.",
	"The Vermillion family is tipping off the police and sending goons after you!",
	"The Vermillion family declares WAR: they come for you every time you go out.",
]
const FAMILY_TAX := [0.0, 0.10, 0.15, 0.20, 0.25]
const FAMILY_TRIBUTE := [0, 500, 1200, 2500, 4500]
const TRIBUTE_SECONDS := 480.0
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
## Bought places (see Properties.gd) and what is waiting in their tills.
var rep := 0
## Thieves try to rob your home from time to time (see _raid). The log is shown in the home menu.
var raid_log: Array[String] = []
var _raid_timer := 200.0
var _income_timer := 0.0
var heat := 0.0
var family_seen := 0
var tribute_left := 0.0
var _clock := 0.0
var _tax_timer := 0.0
var _standing_timer := 0.0
var properties: Array[StringName] = []
var property_cash := {}
var tutorial_seen := false
var honest_index := 0
var honest_progress := 0
var legal_earned := 0
## Upgrades of the family home (see HomeUpgrades.gd).
var home_upgrades: Array[StringName] = []
var outfits_owned: Array[StringName] = [&"default"]
## The police-scanner app on the phone (bought once).
var scanner_installed := false
## Camouflage spray cans (bought at the garage) and whether the car is painted right now. A wash at the garage removes the paint.
var camo_cans := 0
var camo_on := false
const CAMO_PRICE := 400
const CAMO_MAX_CANS := 3
const WASH_PRICE := 50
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
## True while you are driving the car out of the yard at home (see HomeDrive).
var home_driving := false

var _progress := 0.0
var _last_station: StringName = &""


func _ready() -> void:
	GameManager.game_started.connect(_on_game_started)
	GameManager.money_changed.connect(func(_a: int, _b: int) -> void: _queue_save())


## A new run starts (also after the wife left you): only the RUN state is reset here. What you built up
## (gifts given, cars, weapons, clothes, home upgrades, ...) is the meta state: see _reset_meta and save_game.
func _on_game_started() -> void:
	pursuit_active = false
	disguised = false
	pending_loot = 0
	pending_intel = {}
	market = 1.0
	_progress = 0.0
	started = true
	GameManager.decay_factor = HomeUpgrades.decay_factor()
	# First gift, first heists: give a new player room to learn the controls
	# before the Wife-O-Meter becomes a real threat.
	if index == 0 and heists_done == 0:
		GameManager.set_happiness(75.0)
		GameManager.grace_seconds = 120.0
	demand_changed.emit(current())


## A brand-new family: everything back to the start.
func _reset_meta() -> void:
	index = 0
	heists_done = 0
	successful_heists = 0
	target = &"city_bank"
	owned = [&"pistol"]
	equipped = &"pistol"
	has_vest = false
	gifts = []
	outfit = &"default"
	outfits_owned = [&"default"]
	scanner_installed = false
	camo_cans = 0
	camo_on = false
	intel = {}
	car_model = &"starter"
	cars_owned = [&"starter"]
	car_upgrades = {}
	car_condition = {}
	home_upgrades = []
	rep = 0
	raid_log = []
	heat = 0.0
	family_seen = 0
	tribute_left = 0.0
	properties = []
	property_cash = {}
	tutorial_seen = false
	honest_index = 0
	honest_progress = 0
	legal_earned = 0
	GameManager.decay_factor = 1.0
	demand_changed.emit(current())


## Delete the save and start over (debug console: `newgame`).
func new_game() -> void:
	_delete_save()
	_reset_meta()
	GameManager.start_game()
	started = true
	go_home()


# --- reputation, heat, the family -----------------------------------------------------------------

func rank() -> int:
	return Reputation.rank_for(rep)


func rank_title() -> String:
	return Reputation.title(rank())


## 0..1 towards the next rank (1 at the top).
func rank_progress() -> float:
	var r := rank()
	if r >= Reputation.RANK_COUNT:
		return 1.0
	var lo := Reputation.threshold(r)
	return float(rep - lo) / float(Reputation.threshold(r + 1) - lo)


func add_rep(points: int) -> void:
	var before := rank()
	rep = maxi(rep + points, 0)
	var after := rank()
	if after > before:
		EventManager.announcement.emit("RANK UP!  %d: %s" % [after, Reputation.title(after)])
		var lvl := family_level()
		if lvl > family_seen:
			family_seen = lvl
			EventManager.announcement.emit(FAMILY_NOTES[lvl])
	standing_changed.emit()


func add_heat(amount: float) -> void:
	var cuffs_before := heat_cuffs()
	heat = clampf(heat + amount, 0.0, 100.0)
	if amount > 0.0 and heat_cuffs() > cuffs_before:
		Sfx.play("heat_up", -3.0)
	standing_changed.emit()


## Heat is shown as handcuffs (0..5). The police escalate with them: 3 = helicopter, 4 = riot water truck, 5 = army tank.
func heat_stars() -> int:
	return ceili(heat / 20.0)


func heat_cuffs() -> int:
	return heat_stars()


## 0 = the family does not know you. 1..4 = how hard they fight you (from ranks 8, 14, 20, 26).
func family_level() -> int:
	var r := rank()
	return 4 if r >= 26 else 3 if r >= 20 else 2 if r >= 14 else 1 if r >= 8 else 0


func family_active() -> bool:
	return family_level() > 0 and tribute_left <= 0.0


func tribute_price() -> int:
	return int(FAMILY_TRIBUTE[family_level()])


func pay_tribute() -> String:
	if family_level() == 0:
		return "Nobody asks you for anything yet"
	if tribute_left > 0.0:
		return "You are in good standing for now"
	if GameManager.money < tribute_price():
		return "You need $%d to keep them quiet" % tribute_price()
	GameManager.add_money(-tribute_price())
	tribute_left = TRIBUTE_SECONDS
	EventManager.announcement.emit("The family accepts your tribute. Quiet for %d minutes" % int(TRIBUTE_SECONDS / 60.0))
	standing_changed.emit()
	return "Paid"


func _family_tax() -> void:
	if not family_active() or properties.is_empty():
		return
	var pct: float = FAMILY_TAX[family_level()]
	var taken := 0
	for id in properties:
		var cut := int(float(property_cash.get(id, 0.0)) * pct)
		property_cash[id] = float(property_cash.get(id, 0.0)) - cut
		taken += cut
	if taken > 0:
		EventManager.announcement.emit("The Vermillion family took $%d from your tills" % taken)


## The family's goons caught you: you lose a fifth of your cash and she is upset.
func family_beating() -> void:
	var lost := int(GameManager.money * 0.2)
	GameManager.add_money(-lost)
	GameManager.remove_happiness(8.0)
	EventManager.announcement.emit("BEATEN UP by the family's goons!  -$%d" % lost)


## The risk level with the heat (and the family's tip-offs) added: more and faster police, sharper eyes, earlier arrival.
func heated_level(level: StringName) -> Dictionary:
	var d: Dictionary = Difficulty.get_level(level).duplicate()
	var stars := heat_stars()
	d["cuffs"] = stars
	if stars >= 3 and int(d["chase_cars"]) == 0:
		d["chase_cars"] = 1
		d["chase_speed"] = 11.0
		d["chase_accel"] = 8.0
	if stars >= 4 and int(d["chase_cars"]) > 0:
		d["chase_cars"] = int(d["chase_cars"]) + 1
	var k := 1.0 + 0.04 * float(stars)
	d["chase_speed"] = float(d["chase_speed"]) * k
	d["cop_sight"] = float(d["cop_sight"]) * (1.0 + 0.08 * float(stars))
	d["police_delay"] = float(d["police_delay"]) * (1.0 - 0.1 * float(stars))
	d["wave_interval"] = float(d["wave_interval"]) * (1.0 - 0.05 * float(stars))
	if family_level() >= 3 and tribute_left <= 0.0:
		d["police_delay"] = float(d["police_delay"]) * 0.6 # the family tipped them off
		d["wave_base"] = int(d["wave_base"]) + 1
	return d


## The sound of paying (a till) and of being refused (not enough money, not allowed).
func _paid() -> void:
	Sfx.play("cash_register", -3.0)


func _refused() -> void:
	Sfx.play("denied", -3.0)


# --- camouflage paint ------------------------------------------------------------------------------

func buy_camo() -> String:
	if camo_cans >= CAMO_MAX_CANS:
		_refused()
		return "You cannot carry more than %d cans" % CAMO_MAX_CANS
	if GameManager.money < CAMO_PRICE:
		_refused()
		return "Need $ %d more" % (CAMO_PRICE - GameManager.money)
	GameManager.add_money(-CAMO_PRICE)
	_paid()
	camo_cans += 1
	save_game()
	return "Camo spray bought (%d)" % camo_cans


## Spray your car (called by the city). Returns false when there is no can or the car is already painted.
func use_camo() -> bool:
	if camo_cans <= 0 or camo_on:
		return false
	camo_cans -= 1
	camo_on = true
	return true


## The garage wash: the car gets its own colours back.
func wash_car() -> String:
	if not camo_on:
		return "Your car is clean"
	if GameManager.money < WASH_PRICE:
		_refused()
		return "Need $ %d more" % (WASH_PRICE - GameManager.money)
	GameManager.add_money(-WASH_PRICE)
	_paid()
	camo_on = false
	save_game()
	return "Washed: the original paint is back"


# --- thieves ---------------------------------------------------------------------------------------

const THIEVES := {
	&"punks": {"name": "Young punks", "strength": 0.7, "steal": 0.08, "pierce": 1.0},
	&"family": {"name": "The Vermillion burglars", "strength": 0.85, "steal": 0.15, "pierce": 0.8},
	&"pros": {"name": "The Ash Street Crew", "strength": 1.0, "steal": 0.2, "pierce": 0.6},
}


func net_worth() -> int:
	var total := GameManager.money
	for id in properties:
		total += property_waiting(id)
	return total


## Do the thieves get in? The chance falls with your defense (alarm, dog, cameras, guards); the pros see through part of it.
func raid_chance(kind: StringName, at_home: bool) -> float:
	var t: Dictionary = THIEVES[kind]
	var c := float(t["strength"]) - float(HomeUpgrades.defense_points()) / 100.0 * float(t["pierce"])
	if at_home:
		c -= 0.2 # you are in the house
	return clampf(c, 0.05, 0.9)


func _raid() -> void:
	if heist != null or pursuit_active or net_worth() < 300:
		return
	var kinds: Array[StringName] = [&"punks"]
	if family_level() >= 2 and tribute_left <= 0.0:
		kinds.append(&"family")
	if net_worth() >= 100000:
		kinds.append(&"pros")
	var kind: StringName = kinds[randi() % kinds.size()]
	var at_home := get_tree().current_scene != null and get_tree().current_scene.scene_file_path == HOME_SCENE
	run_raid(kind, at_home, randf())


## `roll` is 0..1 (a parameter so it can be tested). Returns the log line.
func run_raid(kind: StringName, at_home: bool, roll: float) -> String:
	var t: Dictionary = THIEVES[kind]
	var line := ""
	if roll < raid_chance(kind, at_home):
		var exposed := int(float(GameManager.money) * (1.0 - HomeUpgrades.keep_factor()))
		var loot := int(float(exposed) * float(t["steal"]))
		var tills := 0
		for id in properties:
			var cut := int(float(property_cash.get(id, 0.0)) * 0.1)
			property_cash[id] = float(property_cash.get(id, 0.0)) - cut
			tills += cut
		GameManager.add_money(-loot)
		GameManager.remove_happiness(5.0)
		line = "%s robbed you: -$%d" % [String(t["name"]), loot + tills]
		EventManager.announcement.emit("THIEVES!  %s broke in and took $%d" % [String(t["name"]), loot + tills])
	else:
		var why := "the guards" if &"guards" in home_upgrades else "the cameras" if &"cameras" in home_upgrades else "the dog" if &"dog" in home_upgrades else "the alarm" if &"alarm" in home_upgrades else "luck"
		line = "%s tried and failed (%s)" % [String(t["name"]), why]
		add_rep(10)
		EventManager.announcement.emit("%s tried to break in, but %s stopped them" % [String(t["name"]), why])
	raid_log.append(line)
	if raid_log.size() > 8:
		raid_log.pop_front()
	return line


# --- honest money: properties, jobs, honest requests --------------------------------------------

func _process(delta: float) -> void:
	if not started or not GameManager.is_playing():
		return
	_clock += delta
	# heat cools down (3x faster at home, faster with the lawyer)
	if heat > 0.0:
		var at_home := get_tree().current_scene != null and get_tree().current_scene.scene_file_path == HOME_SCENE
		heat = maxf(heat - 0.12 * delta * (3.0 if at_home else 1.0) * (1.5 if &"lawyer" in home_upgrades else 1.0), 0.0)
	tribute_left = maxf(tribute_left - delta, 0.0)
	_raid_timer -= delta
	if _raid_timer <= 0.0:
		_raid_timer = randf_range(200.0, 320.0)
		_raid()
	_income_timer += delta
	if _income_timer >= 60.0:
		_income_timer = 0.0
		var passive := HomeUpgrades.passive_income()
		if passive > 0:
			earn_legal(passive)
			EventManager.announcement.emit("Marina and yacht: +$%d" % passive)
	_tax_timer += delta
	if _tax_timer >= 150.0:
		_tax_timer = 0.0
		_family_tax()
	_standing_timer += delta
	if _standing_timer >= 1.0:
		_standing_timer = 0.0
		standing_changed.emit()
	for id in properties:
		var cap := Properties.per_minute(id) * Properties.CAP_MINUTES
		property_cash[id] = minf(float(property_cash.get(id, 0.0)) + Properties.per_minute(id) * delta / 60.0, cap)


func owns_property(id: StringName) -> bool:
	return id in properties


func property_waiting(id: StringName) -> int:
	return int(property_cash.get(id, 0.0))


func buy_property(id: StringName) -> String:
	if owns_property(id):
		return "It is yours already"
	var price := Properties.price(id)
	if rank() < Properties.required_rank(id):
		_refused()
		return "They only sell this to rank %d and up" % Properties.required_rank(id)
	if GameManager.money < price:
		_refused()
		return "You need $%d for this %s" % [price, Properties.kind_name(id)]
	GameManager.add_money(-price)
	_paid()
	properties.append(id)
	property_cash[id] = 0.0
	GameManager.decay_factor = HomeUpgrades.decay_factor()
	EventManager.announcement.emit("You bought a %s!  It earns $%d a minute" % [Properties.kind_name(id), int(Properties.per_minute(id))])
	save_game()
	return "Bought"


## Takes what is in the till. Returns the amount.
func collect_property(id: StringName) -> int:
	var amount := property_waiting(id)
	if amount < 1:
		return 0
	property_cash[id] = float(property_cash[id]) - amount
	earn_legal(amount)
	_paid()
	return amount


func honest_request() -> Dictionary:
	var base: Dictionary = HONEST[honest_index % HONEST.size()]
	var scale := 1.0 + 0.5 * float(honest_index / HONEST.size())
	return {"title": base["title"], "target": int(float(base["target"]) * scale), "happiness": float(base["happiness"])}


## Money from an honest source: adds the money and counts towards her honest request.
func earn_legal(amount: int) -> void:
	GameManager.add_money(amount)
	heat = maxf(heat - float(amount) / 40.0, 0.0) # honest work makes the police forget you
	add_rep(maxi(amount / 100, 0))
	legal_earned += amount
	honest_progress += amount
	var req := honest_request()
	while honest_progress >= int(req["target"]):
		honest_progress -= int(req["target"])
		GameManager.add_happiness(float(req["happiness"]))
		EventManager.announcement.emit("She is proud of you!  \"%s\"  +%d happy" % [String(req["title"]), int(req["happiness"])])
		honest_index += 1
		req = honest_request()
	honest_changed.emit()


# --- saving ------------------------------------------------------------------------------------

const SAVE_PATH := "user://savegame.json"
const SAVE_VERSION := 1
var _save_pending := false


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func _delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


## Saves the meta state and the cash. Called a moment after money changes and when you change scene, so it is always current.
func save_game() -> void:
	if not started or GameManager.state == GameManager.GameState.GAME_OVER or GameManager.state == GameManager.GameState.VICTORY:
		return
	var data := {
		"version": SAVE_VERSION, "index": index, "heists_done": heists_done, "successful_heists": successful_heists,
		"owned": owned, "equipped": equipped, "has_vest": has_vest, "gifts": gifts,
		"outfit": outfit, "outfits_owned": outfits_owned, "scanner_installed": scanner_installed, "camo_cans": camo_cans, "camo_on": camo_on,
		"intel": intel, "car_model": car_model, "cars_owned": cars_owned, "car_upgrades": car_upgrades,
		"car_condition": car_condition, "home_upgrades": home_upgrades,
		"rep": rep, "raid_log": raid_log, "heat": heat, "family_seen": family_seen, "tribute_left": tribute_left,
		"properties": properties, "property_cash": property_cash, "honest_index": honest_index,
		"honest_progress": honest_progress, "legal_earned": legal_earned,
		"money": GameManager.money, "happiness": GameManager.wife_happiness,
		"tutorial_seen": tutorial_seen,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))


func _queue_save() -> void:
	if _save_pending:
		return
	_save_pending = true
	await get_tree().create_timer(1.0).timeout
	_save_pending = false
	save_game()


func _names(v: Variant) -> Array[StringName]:
	var out: Array[StringName] = []
	for x in v:
		out.append(StringName(str(x)))
	return out


## Loads the save over a freshly started run. Returns false if there is none (or it is broken).
func load_save() -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("version", 0)) != SAVE_VERSION:
		return false
	var d: Dictionary = parsed
	index = clampi(int(d.get("index", 0)), 0, DEMANDS.size() - 1)
	heists_done = int(d.get("heists_done", 0))
	successful_heists = int(d.get("successful_heists", 0))
	owned = _names(d.get("owned", ["pistol"]))
	equipped = StringName(str(d.get("equipped", "pistol")))
	has_vest = bool(d.get("has_vest", false))
	gifts = _names(d.get("gifts", []))
	outfit = StringName(str(d.get("outfit", "default")))
	outfits_owned = _names(d.get("outfits_owned", ["default"]))
	scanner_installed = bool(d.get("scanner_installed", false))
	camo_cans = int(d.get("camo_cans", 0))
	camo_on = bool(d.get("camo_on", false))
	intel = {}
	for k in d.get("intel", {}):
		intel[StringName(k)] = int(d["intel"][k])
	car_model = StringName(str(d.get("car_model", "starter")))
	cars_owned = _names(d.get("cars_owned", ["starter"]))
	car_upgrades = {}
	for m in d.get("car_upgrades", {}):
		var kinds := {}
		for kind in d["car_upgrades"][m]:
			kinds[StringName(kind)] = int(d["car_upgrades"][m][kind])
		car_upgrades[StringName(m)] = kinds
	car_condition = {}
	for m in d.get("car_condition", {}):
		car_condition[StringName(m)] = float(d["car_condition"][m])
	home_upgrades = _names(d.get("home_upgrades", []))
	rep = int(d.get("rep", 0))
	raid_log = []
	for line in d.get("raid_log", []):
		raid_log.append(str(line))
	heat = float(d.get("heat", 0.0))
	family_seen = int(d.get("family_seen", 0))
	tribute_left = float(d.get("tribute_left", 0.0))
	properties = _names(d.get("properties", []))
	property_cash = {}
	for k in d.get("property_cash", {}):
		property_cash[StringName(k)] = float(d["property_cash"][k])
	honest_index = int(d.get("honest_index", 0))
	honest_progress = int(d.get("honest_progress", 0))
	legal_earned = int(d.get("legal_earned", 0))
	GameManager.decay_factor = HomeUpgrades.decay_factor()
	tutorial_seen = bool(d.get("tutorial_seen", false))
	GameManager.add_money(int(d.get("money", 0)) - GameManager.money)
	# Happiness was saved but never restored; floor it so a reload is not instant death.
	GameManager.set_happiness(clampf(float(d.get("happiness", GameManager.START_HAPPINESS)), 15.0, 100.0))
	demand_changed.emit(current())
	return true


## Buy something for the house. Returns the message to show.
func buy_home_upgrade(id: StringName) -> String:
	if id in home_upgrades:
		return "You already have that"
	var u := HomeUpgrades.get_upgrade(id)
	var blocked := HomeUpgrades.blocked_by(id)
	if blocked != "":
		_refused()
		return "Not yet: " + blocked
	if GameManager.money < int(u["price"]):
		_refused()
		return "You need $%d for that" % int(u["price"])
	GameManager.add_money(-int(u["price"]))
	_paid()
	home_upgrades.append(id)
	Sfx.play("upgrade_bought", -2.0)
	if u.has("rep"):
		add_rep(int(u["rep"]))
	GameManager.decay_factor = HomeUpgrades.decay_factor()
	EventManager.announcement.emit("%s!  It is yours for good" % String(u["name"]))
	save_game()
	return "Bought: %s" % String(u["name"])


## Home scene: start the story once (a returning player coming back from the bank keeps going).
func begin_if_needed() -> void:
	if not started:
		GameManager.start_game()
		if not load_save():
			_reset_meta()
	elif GameManager.state == GameManager.GameState.GAME_OVER or GameManager.state == GameManager.GameState.VICTORY:
		restart_run()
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
			destinations_requested.emit() # the car in the yard: get in and drive out (HomeDrive), then the city opens
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / needed, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName, _held: StringName) -> bool:
	if not GameMode.is_crime():
		return false
	if heist != null:
		return heist.can_work(station_id)
	if station_id == &"wife":
		return has_current_gift() and index < DEMANDS.size()
	return station_id == &"car" and not home_driving


## Floating task bubble on stations (see Station3D).
func is_station_needed(station_id: StringName) -> bool:
	if not GameMode.is_crime():
		return false
	if heist != null:
		return heist.is_needed(station_id)
	return (station_id == &"car" and not home_driving) or (station_id == &"wife" and has_current_gift())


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
				_refused()
				return false
			GameManager.add_money(-int(demand["price"]))
			_paid()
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
		_refused()
		return false
	GameManager.add_money(-price)
	_paid()
	owned.append(weapon)
	equipped = weapon
	inventory_changed.emit()
	return true


func buy_vest() -> bool:
	if has_vest or GameManager.money < Weapons.VEST_PRICE:
		_refused()
		return false
	GameManager.add_money(-Weapons.VEST_PRICE)
	_paid()
	has_vest = true
	inventory_changed.emit()
	return true


func equip(weapon: StringName) -> void:
	if owns(weapon):
		if weapon != equipped:
			Sfx.play("weapon_switch", -4.0)
		equipped = weapon
		inventory_changed.emit()


## Called by the heist when it is over. Success: the loot is yours (but if the alarm went off and the place is dangerous, the
## police chase you through the city first: get away to keep it). Busted: you pay a fine and she is upset.
func finish_heist(success: bool, loot: int, stolen: Dictionary = {}, alarmed: bool = false) -> void:
	heists_done += 1
	var level: StringName = DESTINATIONS[target].get("difficulty", &"medium")
	var chase: bool = success and alarmed and int(heated_level(level)["chase_cars"]) > 0 and (loot > 0 or not stolen.is_empty())
	if success and (loot > 0 or not stolen.is_empty()):
		add_heat(20.0 if alarmed else 10.0)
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
	to_city(target, false, true) # back on the street ON FOOT: the car waits outside where it was parked, run to it (E / SPACE gets in)


func _bank_loot(loot: int, stolen: Dictionary) -> void:
	if loot > 0 or not stolen.is_empty():
		successful_heists += 1
		var lvl: StringName = DESTINATIONS.get(target, {}).get("difficulty", &"medium")
		var worth := loot
		for id in stolen:
			worth += int(INTEL[id]["price"]) * int(stolen[id]) if INTEL.has(id) else 0
		add_rep(maxi(int(float(worth) / 10.0 * float(Reputation.LEVEL_MULT.get(lvl, 1.0))), 1))
	GameManager.add_money(loot)
	for id in stolen:
		intel[id] = int(intel.get(id, 0)) + int(stolen[id])
	inventory_changed.emit()


func _get_busted() -> void:
	heat *= 0.5 # they have you on file now, but it cools
	rep = int(rep * 0.95)
	standing_changed.emit()
	GameManager.add_money(-mini(GameManager.money, int(maxi(100, int(GameManager.money * 0.1)) * HomeUpgrades.fine_factor())))
	GameManager.remove_happiness(BUSTED_PENALTY * HomeUpgrades.penalty_factor())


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
## keep_car = the car stays where it was parked (leaving a bank on foot); otherwise it waits at the curb of `place`.
func to_city(place: StringName, in_car: bool = false, keep_car: bool = false) -> void:
	save_game()
	city_arrival = {"place": place, "in_car": in_car}
	if not keep_car:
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
	save_game()
	heist = null
	get_tree().change_scene_to_file.call_deferred(HOME_SCENE)


## After game over: she left you. Her gift ladder, cars, clothes and the home upgrades stay; the cash is gone
## (except what is in the home safe). After the last gift (victory) a new family begins.
func restart_run() -> void:
	var victory := GameManager.state == GameManager.GameState.VICTORY
	var kept := 0 if victory else int(GameManager.money * HomeUpgrades.keep_factor())
	if victory:
		_delete_save()
		_reset_meta()
	GameManager.start_game()
	if kept > 0:
		GameManager.add_money(kept)
		EventManager.announcement.emit("The home safe kept $%d" % kept)
	started = true
	save_game()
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
		_refused()
		return false
	GameManager.add_money(-price)
	_paid()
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
		_refused()
		return false
	GameManager.add_money(-cost)
	_paid()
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
		_refused()
		return ""
	GameManager.add_money(-price)
	_paid()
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
