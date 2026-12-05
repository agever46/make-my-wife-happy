class_name MallLayout
extends RefCounted
## The shopping mall where the wife's gifts are sold. Same constants as BankLayout. b = marble floor, D = door, p = sidewalk, r / R = road.
## One display case per gift. Walk up, hold E to buy.

const MAP := [
	"bbbbbbbbbbbbbbpprrrRrr", # z 0
	"bbbbbbbbbbbbbbpprrrrrr",
	"bbbbbbbbbbbbbbpprrrRrr",
	"bbbbbbbbbbbbbbpprrrrrr",
	"bbbbbbbbbbbbbbpprrrRrr",
	"bbbbbbbbbbbbbDpprrrrrr", # z 5  door row 1
	"bbbbbbbbbbbbbDpprrrRrr", # z 6  door row 2
	"bbbbbbbbbbbbbbpprrrrrr",
	"bbbbbbbbbbbbbbpprrrRrr",
	"bbbbbbbbbbbbbbpprrrrrr",
	"bbbbbbbbbbbbbbpprrrRrr", # z 10
]
const INTERIOR := "bD"
const FLOORS := {
	"b": [Color(0.92, 0.86, 0.88), Color(0.82, 0.74, 0.78)],
	"D": [Color(0.92, 0.86, 0.88), Color(0.82, 0.74, 0.78)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}

const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55
const PARTITIONS := []

const STATIONS := [
	{"id": &"gift_necklace", "model": "Interact_GiftStand", "cell": Vector2(1.7, 1.3), "size": Vector2(1.2, 1.2), "rot": 0.0, "height": 1.0, "bubble": 1.9, "gift": &"necklace", "zone_margin": 1.0},
	{"id": &"gift_ring", "model": "Interact_GiftStand", "cell": Vector2(4.7, 1.3), "size": Vector2(1.2, 1.2), "rot": 0.0, "height": 1.0, "bubble": 1.9, "gift": &"ring", "zone_margin": 1.0},
	{"id": &"gift_coat", "model": "Interact_GiftStand", "cell": Vector2(7.7, 1.3), "size": Vector2(1.2, 1.2), "rot": 0.0, "height": 1.0, "bubble": 1.9, "gift": &"coat", "zone_margin": 1.0},
	{"id": &"gift_trip", "model": "Interact_GiftStand", "cell": Vector2(10.7, 1.3), "size": Vector2(1.2, 1.2), "rot": 0.0, "height": 1.0, "bubble": 1.9, "gift": &"trip", "zone_margin": 1.0},
	{"id": &"gift_car", "model": "Interact_GiftStand", "cell": Vector2(3.2, 6.3), "size": Vector2(1.2, 1.2), "rot": 0.0, "height": 1.0, "bubble": 1.9, "gift": &"car", "zone_margin": 1.0},
	{"id": &"gift_house", "model": "Interact_GiftStand", "cell": Vector2(8.2, 6.3), "size": Vector2(1.2, 1.2), "rot": 0.0, "height": 1.0, "bubble": 1.9, "gift": &"house", "zone_margin": 1.0},
	{"id": &"mall_car", "model": "Interact_Car", "cell": Vector2(17, 8.5), "size": Vector2(2.0, 1.0), "rot": 90.0, "height": 1.0, "bubble": 1.8, "zone_margin": 1.2},
	{"id": &"cashier", "model": "Char_Shopkeeper", "cell": Vector2(0.9, 9.0), "size": Vector2(0.8, 0.8), "rot": 90.0, "height": 1.6, "bubble": 2.3, "solid": false, "shadow": true, "zone_margin": 1.2},
]
const PROPS := [
	{"model": "Prop_Counter", "cell": Vector2(2, 9.0), "size": Vector2(1, 1), "rot": 90.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(3, 9.0), "size": Vector2(1, 1), "rot": 90.0, "height": 1.0},
	{"model": "Prop_Bench", "cell": Vector2(6.0, 4.2), "size": Vector2(2, 0.7), "rot": 0.0, "height": 0.9},
	{"model": "Prop_Bench", "cell": Vector2(10.5, 9.0), "size": Vector2(2, 0.7), "rot": 0.0, "height": 0.9},
]
const PLAYER_START := Vector2(14.6, 5.0)
