class_name Weapons
extends RefCounted
## The guns of the gun shop. Cartoon weapons: all the numbers live here.
## interval = seconds between shots, spread = random angle in degrees, pellets = bullets per shot.

const ALL := {
	&"pistol": {"name": "Pistol", "price": 0, "damage": 15.0, "interval": 0.22, "speed": 24.0, "spread": 2.5, "pellets": 1, "icon": &"pistol",
		"blurb": "Reliable. Every husband starts with one."},
	&"shotgun": {"name": "Shotgun", "price": 1500, "damage": 9.0, "interval": 0.75, "speed": 20.0, "spread": 11.0, "pellets": 5, "icon": &"shotgun",
		"blurb": "Five pellets, wide spray. Great up close."},
	&"smg": {"name": "SMG", "price": 2500, "damage": 7.0, "interval": 0.075, "speed": 26.0, "spread": 6.0, "pellets": 1, "icon": &"smg",
		"blurb": "Bullet storm. A bit wild."},
	&"rifle": {"name": "Rifle", "price": 4000, "damage": 36.0, "interval": 0.38, "speed": 36.0, "spread": 0.8, "pellets": 1, "icon": &"rifle",
		"blurb": "One or two hits. Accurate and fast."},
}
## Order of the number keys 1-4.
const ORDER: Array[StringName] = [&"pistol", &"shotgun", &"smg", &"rifle"]

const VEST_PRICE := 800
const VEST_BONUS := 50.0


static func get_def(id: StringName) -> Dictionary:
	return ALL.get(id, ALL[&"pistol"])
