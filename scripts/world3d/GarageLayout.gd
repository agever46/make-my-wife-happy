class_name GarageLayout
extends RefCounted
## The car garage: upgrade benches, the repair chest, a lift with your car, the mechanic. Same constants as BankLayout.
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
	"w": [Color(0.55, 0.57, 0.62), Color(0.5, 0.52, 0.57)],
	"D": [Color(0.55, 0.57, 0.62), Color(0.5, 0.52, 0.57)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}
const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55
const PARTITIONS := []

const STATIONS := [
	{"id": &"up_engine", "model": "Interact_UpgradeBench", "cell": Vector2(2.7, 1.0), "size": Vector2(1.4, 0.7), "rot": 0.0, "height": 0.9, "bubble": 1.9, "zone_margin": 1.0},
	{"id": &"up_tires", "model": "Interact_UpgradeBench", "cell": Vector2(5.7, 1.0), "size": Vector2(1.4, 0.7), "rot": 0.0, "height": 0.9, "bubble": 1.9, "zone_margin": 1.0},
	{"id": &"up_reliability", "model": "Interact_UpgradeBench", "cell": Vector2(8.7, 1.0), "size": Vector2(1.4, 0.7), "rot": 0.0, "height": 0.9, "bubble": 1.9, "zone_margin": 1.0},
	{"id": &"repair", "model": "Interact_ToolChest", "cell": Vector2(11.7, 1.0), "size": Vector2(1.0, 0.6), "rot": 0.0, "height": 1.1, "bubble": 2.0, "zone_margin": 1.0},
	{"id": &"camo_spray", "model": "Interact_SprayRack", "cell": Vector2(4.4, 8.3), "size": Vector2(1.2, 0.6), "rot": 0.0, "height": 0.9, "bubble": 1.9, "zone_margin": 1.0},
	{"id": &"car_wash", "model": "Interact_WashStand", "cell": Vector2(8.0, 8.3), "size": Vector2(1.2, 0.8), "rot": 0.0, "height": 1.0, "bubble": 1.9, "zone_margin": 1.0},
	{"id": &"garage_car", "model": "Interact_Car", "cell": Vector2(17, 8.5), "size": Vector2(2.0, 1.0), "rot": 90.0, "height": 1.0, "bubble": 1.8, "zone_margin": 1.2},
	{"id": &"mechanic", "model": "Char_Shopkeeper", "cell": Vector2(1.0, 8.0), "size": Vector2(0.8, 0.8), "rot": 90.0, "height": 1.6, "bubble": 2.3, "solid": false, "shadow": true, "zone_margin": 1.2},
]
const PROPS := [
	{"model": "Prop_Crate", "cell": Vector2(1.0, 4.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(12.0, 9.0), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Counter", "cell": Vector2(2.0, 8.5), "size": Vector2(1, 1), "rot": 90.0, "height": 1.0},
]
const PLAYER_START := Vector2(14.6, 5.0)
