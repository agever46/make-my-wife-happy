class_name DowntownLayout
extends RefCounted
## The second, harder bank. Same constants as BankLayout. Two vault doors: the outer vault (x 3-6) holds gold, the inner vault (x 0-2) the big money.

const MAP := [
	"vvvvvvvbbbbbbbpprrrRrr", # z 0
	"vvvvvvvbbbbbbbpprrrrrr",
	"vvvvvvvbbbbbbbpprrrRrr",
	"vvvvvvvbbbbbbbpprrrrrr",
	"vvvvvvvbbbbbbbpprrrRrr",
	"vvvvvvvbbbbbbDpprrrrrr", # z 5  door row 1
	"vvvvvvvbbbbbbDpprrrRrr", # z 6  door row 2
	"vvvvvvvbbbbbbbpprrrrrr",
	"vvvvvvvbbbbbbbpprrrRrr",
	"vvvvvvvbbbbbbbpprrrrrr",
	"vvvvvvvbbbbbbbpprrrRrr", # z 10
]
const INTERIOR := "vbD"
const FLOORS := {
	"v": [Color(0.55, 0.5, 0.42), Color(0.5, 0.45, 0.38)],
	"b": [Color(0.78, 0.86, 0.9), Color(0.68, 0.78, 0.84)],
	"D": [Color(0.78, 0.86, 0.9), Color(0.68, 0.78, 0.84)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}

const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55

const PARTITIONS := [
	{"x": 7.0, "z0": 0.0, "z1": 3.5},
	{"x": 7.0, "z0": 6.5, "z1": 11.0},
	{"x": 3.0, "z0": 0.0, "z1": 3.5},
	{"x": 3.0, "z0": 6.5, "z1": 11.0},
]

const STATIONS := [
	{"id": &"vault_door", "model": "Interact_VaultDoor", "cell": Vector2(6.75, 3.5), "size": Vector2(0.5, 3.0), "rot": 90.0, "height": 2.2, "bubble": 2.7, "zone_margin": 1.3},
	{"id": &"vault_door_2", "model": "Interact_VaultDoor", "cell": Vector2(2.75, 3.5), "size": Vector2(0.5, 3.0), "rot": 90.0, "height": 2.2, "bubble": 2.7, "zone_margin": 1.3},
	{"id": &"cash_1", "model": "Interact_CashRegister", "cell": Vector2(8, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9, "loot": 300},
	{"id": &"cash_2", "model": "Interact_CashRegister", "cell": Vector2(9, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9, "loot": 300},
	{"id": &"cash_3", "model": "Interact_CashRegister", "cell": Vector2(10, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9, "loot": 300},
	{"id": &"cash_4", "model": "Interact_CashRegister", "cell": Vector2(11, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9, "loot": 300},
	{"id": &"cash_5", "model": "Interact_CashRegister", "cell": Vector2(12, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9, "loot": 300},
	{"id": &"vault_cash_1", "model": "Interact_MoneyPile", "cell": Vector2(5, 1), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5, "loot": 2200},
	{"id": &"vault_cash_2", "model": "Interact_MoneyPile", "cell": Vector2(5, 8.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5, "loot": 2200},
	{"id": &"vault_cash_3", "model": "Interact_MoneyPile", "cell": Vector2(0.8, 0.8), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5, "loot": 3600},
	{"id": &"vault_cash_4", "model": "Interact_MoneyPile", "cell": Vector2(0.8, 4.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5, "loot": 3600},
	{"id": &"vault_cash_5", "model": "Interact_MoneyPile", "cell": Vector2(0.8, 8.7), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5, "loot": 3600},
	{"id": &"getaway_car", "model": "Interact_Car", "cell": Vector2(17.4, 4.6), "size": Vector2(1.2, 2.2), "rot": -90.0, "height": 1.3, "bubble": 2.1, "zone_margin": 1.1},
]

const PROPS := [
	{"model": "Prop_Counter", "cell": Vector2(13, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Crate", "cell": Vector2(9, 5.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(11.5, 6.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(9, 8.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Bench", "cell": Vector2(10, 7.2), "size": Vector2(2, 0.7), "rot": 0.0, "height": 0.9},
	{"model": "Prop_Crate", "cell": Vector2(4, 2.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(4.5, 7), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(1, 2.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(1.5, 6.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
]

const PLAYER_START := Vector2(14.6, 5.0)
## Number of guards on the first heist here; one more each time you have been to a bank before.
const BASE_GUARDS := 3

const GUARDS := [
	{"kind": "guard", "route": [Vector2(10.5, 7.2), Vector2(12.5, 7.2), Vector2(12.5, 9.5), Vector2(9.5, 9.5)]},
	{"kind": "guard", "route": [Vector2(9.5, 1.2), Vector2(12.5, 1.2), Vector2(12.5, 2.2), Vector2(9.5, 2.2)]},
	{"kind": "guard", "route": [Vector2(5.5, 5.0), Vector2(5.5, 9.5), Vector2(4.0, 9.5), Vector2(4.0, 5.0)]},
	{"kind": "guard", "route": [Vector2(5.5, 1.0), Vector2(4.0, 1.0), Vector2(4.0, 3.0), Vector2(5.5, 3.0)]},
	{"kind": "guard", "route": [Vector2(1.5, 1.2), Vector2(1.5, 9.5), Vector2(2.0, 5.0), Vector2(1.5, 1.2)]},
	{"kind": "guard", "route": [Vector2(8.5, 5.0), Vector2(8.5, 8.0), Vector2(8.5, 5.0), Vector2(11.5, 5.0)]},
]
const POLICE_SPAWNS := [Vector2(21.0, 2.5), Vector2(21.0, 9.0), Vector2(21.0, 5.8), Vector2(21.0, 0.8)]
