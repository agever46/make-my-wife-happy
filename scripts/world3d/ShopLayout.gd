class_name ShopLayout
extends RefCounted
## The gun shop, as data. Same constants as BankLayout. w = wooden floor, D = door, p = sidewalk, r / R = road.
## Weapons hang on the north wall; the shopkeeper stands behind the counter; the car on the street takes you home.

const MAP := [
	"wwwwwwwwwwwwwwpprrrRrr", # z 0
	"wwwwwwwwwwwwwwpprrrrrr",
	"wwwwwwwwwwwwwwpprrrRrr",
	"wwwwwwwwwwwwwwpprrrrrr",
	"wwwwwwwwwwwwwwpprrrRrr",
	"wwwwwwwwwwwwwDpprrrrrr", # z 5  door row 1
	"wwwwwwwwwwwwwDpprrrRrr", # z 6  door row 2
	"wwwwwwwwwwwwwwpprrrrrr",
	"wwwwwwwwwwwwwwpprrrRrr",
	"wwwwwwwwwwwwwwpprrrrrr",
	"wwwwwwwwwwwwwwpprrrRrr", # z 10
]
const INTERIOR := "wD"
const FLOORS := {
	"w": [Color(0.62, 0.42, 0.28), Color(0.56, 0.37, 0.24)],
	"D": [Color(0.62, 0.42, 0.28), Color(0.56, 0.37, 0.24)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}

const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55
const PARTITIONS := []

const STATIONS := [
	{"id": &"rack_shotgun", "model": "Interact_WeaponRack", "cell": Vector2(3, 0.9), "size": Vector2(1.6, 0.6), "rot": 0.0, "height": 1.3, "bubble": 2.1, "weapon": &"shotgun", "zone_margin": 1.0},
	{"id": &"rack_smg", "model": "Interact_WeaponRack", "cell": Vector2(6, 0.9), "size": Vector2(1.6, 0.6), "rot": 0.0, "height": 1.3, "bubble": 2.1, "weapon": &"smg", "zone_margin": 1.0},
	{"id": &"rack_rifle", "model": "Interact_WeaponRack", "cell": Vector2(9, 0.9), "size": Vector2(1.6, 0.6), "rot": 0.0, "height": 1.3, "bubble": 2.1, "weapon": &"rifle", "zone_margin": 1.0},
	{"id": &"vest_stand", "model": "Interact_VestStand", "cell": Vector2(12, 0.9), "size": Vector2(1.0, 0.8), "rot": 0.0, "height": 1.6, "bubble": 2.3, "zone_margin": 1.0},
	{"id": &"shop_car", "model": "Interact_Car", "cell": Vector2(17, 8.5), "size": Vector2(2.0, 1.0), "rot": 90.0, "height": 1.0, "bubble": 1.8, "zone_margin": 1.2},
	{"id": &"shopkeeper", "model": "Char_Shopkeeper", "cell": Vector2(2.5, 6.5), "size": Vector2(0.8, 0.8), "rot": 270.0, "height": 1.6, "bubble": 2.3, "solid": false, "shadow": true, "zone_margin": 1.2},
]
const PROPS := [
	{"model": "Prop_Counter", "cell": Vector2(3, 4.8), "size": Vector2(1, 1), "rot": 90.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(3, 5.8), "size": Vector2(1, 1), "rot": 90.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(3, 6.8), "size": Vector2(1, 1), "rot": 90.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(3, 7.8), "size": Vector2(1, 1), "rot": 90.0, "height": 1.0},
	{"model": "Prop_Crate", "cell": Vector2(9, 7), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(10, 7.8), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Bench", "cell": Vector2(7, 9.5), "size": Vector2(2, 0.7), "rot": 0.0, "height": 0.9},
]
const PLAYER_START := Vector2(14.6, 5.0)
