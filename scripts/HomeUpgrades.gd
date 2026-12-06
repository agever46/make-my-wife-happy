class_name HomeUpgrades
extends RefCounted
## Things you buy for the family home. They stay for good (they are saved, and they survive the wife leaving you)
## and each one does something. The visible part is a prop that appears in the house.
## Bought in the home upgrade menu (press U at home).

const ORDER: Array[StringName] = [&"comfy_couch", &"lawyer", &"safe"]

const UPGRADES := {
	&"comfy_couch": {"name": "Comfy couch corner", "price": 600, "icon": &"house",
		"effect": "She relaxes at home: her happiness drains 15% slower",
		"props": [{"model": "Prop_Plant", "cell": Vector2(11.4, 0.9), "size": Vector2(0.6, 0.6), "rot": 0.0, "height": 1.0},
			{"model": "Prop_Plant", "cell": Vector2(7.4, 0.9), "size": Vector2(0.6, 0.6), "rot": 0.0, "height": 1.0}]},
	&"lawyer": {"name": "Lawyer on speed dial", "price": 1500, "icon": &"agency",
		"effect": "When you are busted the fine is halved and she is less upset (-30%)",
		"props": [{"model": "Prop_Bookshelf", "cell": Vector2(12.2, 0.0), "size": Vector2(1.4, 0.5), "rot": 0.0, "height": 1.8}]},
	&"safe": {"name": "Home safe", "price": 2500, "icon": &"bank",
		"effect": "If she leaves you, you keep 40% of your cash",
		"props": [{"model": "Prop_Safe", "cell": Vector2(5.8, 9.5), "size": Vector2(0.8, 0.8), "rot": 0.0, "height": 0.9}]},
}

const DECAY_PER_COUCH := 0.85
const LAWYER_FINE := 0.5
const LAWYER_PENALTY := 0.7
const SAFE_KEEP := 0.4


static func get_upgrade(id: StringName) -> Dictionary:
	return UPGRADES[id]


## Extra props for the house builder: one per bought upgrade.
static func extra_props() -> Array:
	var out: Array = []
	for id in Campaign.home_upgrades:
		if UPGRADES.has(id):
			out.append_array(UPGRADES[id]["props"])
	return out


static func decay_factor() -> float:
	var f := DECAY_PER_COUCH if &"comfy_couch" in Campaign.home_upgrades else 1.0
	for id in Campaign.properties:
		if Properties.BUILDING_KIND.get(id, &"") == &"villa":
			f *= 0.9 # a villa makes her very happy at home
	return f


static func fine_factor() -> float:
	return LAWYER_FINE if &"lawyer" in Campaign.home_upgrades else 1.0


static func penalty_factor() -> float:
	return LAWYER_PENALTY if &"lawyer" in Campaign.home_upgrades else 1.0


static func keep_factor() -> float:
	return SAFE_KEEP if &"safe" in Campaign.home_upgrades else 0.0
