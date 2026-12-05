class_name BrokerLayout
extends RefCounted
## Mr. Whisper's Info Shop: a dim little office. Hold E at the desk to sell the files you stole. Same constants as BankLayout.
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
	"w": [Color(0.3, 0.26, 0.34), Color(0.26, 0.22, 0.3)],
	"D": [Color(0.3, 0.26, 0.34), Color(0.26, 0.22, 0.3)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}
const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55
const PARTITIONS := []
const STATIONS := [
	{"id": &"sell_desk", "model": "Prop_Counter", "cell": Vector2(6.0, 4.0), "size": Vector2(1.0, 1.0), "rot": 0.0, "height": 1.0, "bubble": 2.0, "zone_margin": 1.6},
	{"id": &"broker_npc", "model": "Char_Broker", "cell": Vector2(6.1, 2.4), "size": Vector2(0.8, 0.8), "rot": 0.0, "height": 1.7, "bubble": 2.4, "solid": false, "shadow": true, "zone_margin": 1.2},
	{"id": &"broker_car", "model": "Interact_Car", "cell": Vector2(17, 8.5), "size": Vector2(2.0, 1.0), "rot": 90.0, "height": 1.0, "bubble": 1.8, "zone_margin": 1.2},
]
const PROPS := [
	{"model": "Prop_Counter", "cell": Vector2(5.0, 4.0), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(7.0, 4.0), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Crate", "cell": Vector2(1.0, 1.0), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(11.5, 8.0), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Bench", "cell": Vector2(2.0, 8.5), "size": Vector2(2, 0.7), "rot": 0.0, "height": 0.9},
]
const PLAYER_START := Vector2(14.6, 5.0)
