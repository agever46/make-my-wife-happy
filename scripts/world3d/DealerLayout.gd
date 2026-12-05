class_name DealerLayout
extends RefCounted
## The car dealer: four cars on podiums, a salesman, the car outside takes you back to the street. Same constants as BankLayout.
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
	"b": [Color(0.86, 0.88, 0.92), Color(0.76, 0.8, 0.86)],
	"D": [Color(0.86, 0.88, 0.92), Color(0.76, 0.8, 0.86)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}
const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55
const PARTITIONS := []

const STATIONS := [
	{"id": &"car_starter", "model": "Interact_Podium", "cell": Vector2(2.0, 1.2), "size": Vector2(2.0, 2.8), "rot": 0.0, "height": 0.25, "bubble": 2.3, "car": &"starter", "zone_margin": 1.0, "shadow": false},
	{"id": &"car_sedan", "model": "Interact_Podium", "cell": Vector2(5.5, 1.2), "size": Vector2(2.0, 2.8), "rot": 0.0, "height": 0.25, "bubble": 2.3, "car": &"sedan", "zone_margin": 1.0, "shadow": false},
	{"id": &"car_sports", "model": "Interact_Podium", "cell": Vector2(9.0, 1.2), "size": Vector2(2.0, 2.8), "rot": 0.0, "height": 0.25, "bubble": 2.3, "car": &"sports", "zone_margin": 1.0, "shadow": false},
	{"id": &"car_super", "model": "Interact_Podium", "cell": Vector2(2.0, 6.2), "size": Vector2(2.0, 2.8), "rot": 0.0, "height": 0.25, "bubble": 2.3, "car": &"super", "zone_margin": 1.0, "shadow": false},
	{"id": &"dealer_car", "model": "Interact_Car", "cell": Vector2(17, 8.5), "size": Vector2(2.0, 1.0), "rot": 90.0, "height": 1.0, "bubble": 1.8, "zone_margin": 1.2},
	{"id": &"salesman", "model": "Char_Shopkeeper", "cell": Vector2(8.0, 8.0), "size": Vector2(0.8, 0.8), "rot": 180.0, "height": 1.6, "bubble": 2.3, "solid": false, "shadow": true, "zone_margin": 1.2},
]
const PROPS := [
	{"model": "Prop_Bench", "cell": Vector2(11.0, 6.5), "size": Vector2(2, 0.7), "rot": 0.0, "height": 0.9},
	{"model": "Prop_Counter", "cell": Vector2(7.0, 8.9), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(8.0, 8.9), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
]
const PLAYER_START := Vector2(14.6, 5.0)
