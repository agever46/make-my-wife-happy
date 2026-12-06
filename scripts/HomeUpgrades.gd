class_name HomeUpgrades
extends RefCounted
## The family home, from a small house to a palace estate. Everything here is bought once, kept for good (it is saved, and it
## survives the wife leaving you) and DOES something:
##   decay  - her happiness drains slower (x factor)       keep    - share of your cash the safe protects (best one counts)
##   def    - defense points against thieves (see Campaign raids)   income - $ per minute that arrives by itself
##   rep    - reputation points you get once for building it         ride   - a quick way out (the helicopter, from the phone)
## Prices climb fast on purpose: money must have somewhere to go. "requires" = what has to exist first.
## The visible part is a prop in the house or yard (not every item has one yet). Bought in the home menu (press U at home).

const CATEGORIES := [
	{"name": "THE HOUSE", "items": [&"level_2", &"level_3", &"level_4", &"level_5"]},
	{"name": "COMFORT", "items": [&"comfy_couch", &"lawyer"]},
	{"name": "SAFES  (they also protect your cash from thieves)", "items": [&"safe", &"safe_2", &"vault"]},
	{"name": "SECURITY  (defense against thieves)", "items": [&"alarm", &"dog", &"cameras", &"guards"]},
	{"name": "LUXURY", "items": [&"helicopter", &"marina", &"yacht"]},
]

const UPGRADES := {
	&"level_2": {"name": "Second floor", "price": 5000, "requires": [], "decay": 0.95, "rep": 150,
		"effect": "A bigger home: she is 5% less unhappy. +150 reputation",
		"props": [{"model": "Prop_Plant", "cell": Vector2(17.2, 5.1), "size": Vector2(0.6, 0.6), "rot": 0.0, "height": 1.0}]},
	&"level_3": {"name": "Big house with a garage", "price": 18000, "requires": [&"level_2"], "decay": 0.95, "rep": 400,
		"effect": "She is 5% less unhappy. +400 reputation. Opens the luxury quarter's neighbours"},
	&"level_4": {"name": "Mansion", "price": 90000, "requires": [&"level_3"], "decay": 0.9, "rep": 1200,
		"effect": "She is 10% less unhappy. +1,200 reputation. Opens the helicopter and the marina"},
	&"level_5": {"name": "Palace estate", "price": 400000, "requires": [&"level_4"], "decay": 0.9, "rep": 4000,
		"effect": "She is 10% less unhappy. +4,000 reputation"},
	&"comfy_couch": {"name": "Comfy couch corner", "price": 600, "requires": [], "decay": 0.85,
		"effect": "She relaxes at home: her happiness drains 15% slower",
		"props": [{"model": "Prop_Plant", "cell": Vector2(11.4, 0.9), "size": Vector2(0.6, 0.6), "rot": 0.0, "height": 1.0},
			{"model": "Prop_Plant", "cell": Vector2(7.4, 0.9), "size": Vector2(0.6, 0.6), "rot": 0.0, "height": 1.0}]},
	&"lawyer": {"name": "Lawyer on speed dial", "price": 1500, "requires": [],
		"effect": "When you are busted the fine is halved and she is less upset (-30%). Heat cools 1.5x faster",
		"props": [{"model": "Prop_Bookshelf", "cell": Vector2(12.2, 0.0), "size": Vector2(1.4, 0.5), "rot": 0.0, "height": 1.8}]},
	&"safe": {"name": "Home safe", "price": 2500, "requires": [], "keep": 0.4,
		"effect": "Keeps 40% of your cash safe from thieves, and if she leaves you",
		"props": [{"model": "Prop_Safe", "cell": Vector2(5.8, 9.5), "size": Vector2(0.8, 0.8), "rot": 0.0, "height": 0.9}]},
	&"safe_2": {"name": "Steel safe", "price": 15000, "requires": [&"safe"], "keep": 0.7,
		"effect": "Keeps 70% of your cash safe"},
	&"vault": {"name": "Vault room", "price": 60000, "requires": [&"safe_2", &"level_3"], "keep": 0.9,
		"effect": "Keeps 90% of your cash safe"},
	&"alarm": {"name": "Alarm system", "price": 3000, "requires": [], "def": 25,
		"effect": "Defense +25: a thief has a harder time. The siren scares most punks",
		"props": [{"model": "Prop_AlarmBox", "cell": Vector2(13.5, 6.6), "size": Vector2(0.4, 0.4), "rot": 270.0, "height": 1.6, "solid": false}]},
	&"dog": {"name": "Guard dog", "price": 4000, "requires": [], "def": 20,
		"effect": "Defense +20: a dog in the yard",
		"props": [{"model": "Interact_Dog", "cell": Vector2(16.6, 5.6), "size": Vector2(0.8, 0.8), "rot": 90.0, "height": 0.8, "solid": false}]},
	&"cameras": {"name": "Cameras", "price": 9000, "requires": [&"alarm"], "def": 25,
		"effect": "Defense +25: you see who tried, and the police get the pictures",
		"props": [{"model": "Prop_Camera", "cell": Vector2(17.5, 0.2), "size": Vector2(0.4, 0.4), "rot": 0.0, "height": 2.0, "solid": false}]},
	&"guards": {"name": "Security guards", "price": 25000, "requires": [&"cameras", &"dog"], "def": 30,
		"effect": "Defense +30: a guard walks the yard",
		"props": [{"model": "Char_Guard", "cell": Vector2(17.0, 9.3), "size": Vector2(0.6, 0.6), "rot": 270.0, "height": 1.8, "solid": false}]},
	&"helicopter": {"name": "Helicopter", "price": 250000, "requires": [&"level_4"], "ride": true,
		"effect": "A phone app: the helicopter picks you up from anywhere (even with the police 6 m away) and takes you home. $500 a flight"},
	&"marina": {"name": "Marina", "price": 350000, "requires": [&"level_4"], "income": 600, "decay": 0.95,
		"effect": "A marina with a restaurant: +$600 a minute, honest money"},
	&"yacht": {"name": "Yacht", "price": 600000, "requires": [&"marina"], "income": 1500, "decay": 0.85, "rep": 6000,
		"effect": "Charters: +$1,500 a minute. She is 15% less unhappy. +6,000 reputation"},
}

const LAWYER_FINE := 0.5
const LAWYER_PENALTY := 0.7
const RIDE_PRICE := 500


static func get_upgrade(id: StringName) -> Dictionary:
	return UPGRADES[id]


static func all_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for c in CATEGORIES:
		out.append_array(c["items"])
	return out


static func owns(id: StringName) -> bool:
	return id in Campaign.home_upgrades


## What stops you from buying it now ("" = you can).
static func blocked_by(id: StringName) -> String:
	for r in UPGRADES[id]["requires"]:
		if r not in Campaign.home_upgrades:
			return "needs: %s" % String(UPGRADES[r]["name"])
	return ""


## Extra props for the house builder: one set per bought upgrade.
static func extra_props() -> Array:
	var out: Array = []
	for id in Campaign.home_upgrades:
		if UPGRADES.has(id) and UPGRADES[id].has("props"):
			out.append_array(UPGRADES[id]["props"])
	return out


static func decay_factor() -> float:
	var f := 1.0
	for id in Campaign.home_upgrades:
		if UPGRADES.has(id):
			f *= float(UPGRADES[id].get("decay", 1.0))
	for id in Campaign.properties:
		if Properties.BUILDING_KIND.get(id, &"") == &"villa":
			f *= 0.9 # a villa makes her very happy at home
	return f


static func fine_factor() -> float:
	return LAWYER_FINE if &"lawyer" in Campaign.home_upgrades else 1.0


static func penalty_factor() -> float:
	return LAWYER_PENALTY if &"lawyer" in Campaign.home_upgrades else 1.0


## Share of your cash that the best safe protects (thieves cannot touch it; you keep it if she leaves).
static func keep_factor() -> float:
	var best := 0.0
	for id in Campaign.home_upgrades:
		if UPGRADES.has(id):
			best = maxf(best, float(UPGRADES[id].get("keep", 0.0)))
	return best


static func defense_points() -> int:
	var d := 0
	for id in Campaign.home_upgrades:
		if UPGRADES.has(id):
			d += int(UPGRADES[id].get("def", 0))
	return d


static func passive_income() -> int:
	var n := 0
	for id in Campaign.home_upgrades:
		if UPGRADES.has(id):
			n += int(UPGRADES[id].get("income", 0))
	return n


static func has_ride() -> bool:
	for id in Campaign.home_upgrades:
		if UPGRADES.has(id) and UPGRADES[id].get("ride", false):
			return true
	return false


## "Small house" ... "Palace estate".
static func house_name() -> String:
	var name := "Small house"
	for id in [&"level_2", &"level_3", &"level_4", &"level_5"]:
		if id in Campaign.home_upgrades:
			name = String(UPGRADES[id]["name"])
	return name
