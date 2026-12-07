class_name CasinoLayout
extends RefCounted
## The Lucky Palace Casino. Same constants as BankLayout. c = carpet, v = vault (high-roller room), D = door.
## Loot: slot machines along the north wall, two cash cages, and the high-roller vault behind a heavy door.
const MAP := [
	"vvvvvvvccccccccpprrRrr", # z 0
	"vvvvvvvccccccccpprrrrr",
	"vvvvvvvccccccccpprrRrr",
	"vvvvvvvccccccccpprrrrr",
	"vvvvvvvccccccccpprrRrr",
	"vvvvvvvcccccccDpprrrrr", # z 5  door row 1
	"vvvvvvvcccccccDpprrRrr", # z 6  door row 2
	"vvvvvvvccccccccpprrrrr",
	"vvvvvvvccccccccpprrRrr",
	"vvvvvvvccccccccpprrrrr",
	"vvvvvvvccccccccpprrRrr", # z 10
]
const INTERIOR := "vcD"
const FLOORS := {
	"v": [Color(0.45, 0.4, 0.55), Color(0.4, 0.35, 0.5)],
	"c": [Color(0.62, 0.15, 0.25), Color(0.55, 0.12, 0.22)],
	"D": [Color(0.62, 0.15, 0.25), Color(0.55, 0.12, 0.22)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}
const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55
## Interior goes to x = 14 here (the carpet is one cell wider than the bank), the door is at the end of that.
const PARTITIONS := [
	{"x": 7.0, "z0": 0.0, "z1": 3.5},
	{"x": 7.0, "z0": 6.5, "z1": 11.0},
]

const STATIONS := [
	{"id": &"vault_door", "model": "Interact_VaultDoor", "cell": Vector2(6.75, 3.5), "size": Vector2(0.5, 3.0), "rot": 90.0, "height": 2.2, "bubble": 2.7, "zone_margin": 1.3},
	{"id": &"slot_1", "loot": 400, "model": "Interact_SlotMachine", "cell": Vector2(8.0, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 1.8, "bubble": 2.6},
	{"id": &"slot_2", "loot": 400, "model": "Interact_SlotMachine", "cell": Vector2(9.4, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 1.8, "bubble": 2.6},
	{"id": &"slot_3", "loot": 400, "model": "Interact_SlotMachine", "cell": Vector2(10.8, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 1.8, "bubble": 2.6},
	{"id": &"slot_4", "loot": 400, "model": "Interact_SlotMachine", "cell": Vector2(12.2, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 1.8, "bubble": 2.6},
	{"id": &"slot_5", "loot": 400, "model": "Interact_SlotMachine", "cell": Vector2(13.6, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 1.8, "bubble": 2.6},
	{"id": &"cash_1", "loot": 900, "model": "Interact_CashRegister", "cell": Vector2(9, 3.3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9},
	{"id": &"cash_2", "loot": 900, "model": "Interact_CashRegister", "cell": Vector2(12, 3.3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9},
	{"id": &"vault_cash_1", "loot": 3500, "model": "Interact_MoneyPile", "cell": Vector2(1, 1), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5},
	{"id": &"vault_cash_2", "loot": 3500, "model": "Interact_MoneyPile", "cell": Vector2(4, 1.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5},
	{"id": &"vault_cash_3", "loot": 3500, "model": "Interact_MoneyPile", "cell": Vector2(1.5, 8.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5},
	{"id": &"vault_cash_4", "loot": 3500, "model": "Interact_MoneyPile", "cell": Vector2(4, 5.0), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5},
	{"id": &"getaway_car", "model": "Interact_Car", "cell": Vector2(17.4, 4.6), "size": Vector2(1.2, 2.2), "rot": -90.0, "height": 1.3, "bubble": 2.1, "zone_margin": 1.1},
]
## Roulette tables and benches are cover.
const PROPS := [
	{"model": "Prop_Roulette", "cell": Vector2(9.0, 6.0), "size": Vector2(2.0, 1.2), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Roulette", "cell": Vector2(11.5, 8.5), "size": Vector2(2.0, 1.2), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Roulette", "cell": Vector2(8.0, 8.8), "size": Vector2(2.0, 1.2), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Counter", "cell": Vector2(8, 3.3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(10, 3.3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(11, 3.3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(13, 3.3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Crate", "cell": Vector2(2.5, 3.0), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(3.0, 7.0), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
]
const PLAYER_START := Vector2(15.7, 5.0)
const BASE_GUARDS := 4
const GUARDS := [
	{"kind": "guard", "route": [Vector2(9.5, 7.5), Vector2(13.0, 7.5), Vector2(13.0, 9.8), Vector2(9.5, 9.8)]},
	{"kind": "guard", "route": [Vector2(8.5, 2.0), Vector2(13.5, 2.0), Vector2(13.5, 2.6), Vector2(8.5, 2.6)]},
	{"kind": "guard", "route": [Vector2(8.5, 5.0), Vector2(11.5, 5.0), Vector2(11.5, 6.8), Vector2(8.5, 6.8)]},
	{"kind": "guard", "route": [Vector2(5.5, 6.5), Vector2(5.5, 9.5), Vector2(2.0, 9.5), Vector2(2.0, 6.5)]},
	{"kind": "guard", "route": [Vector2(5.5, 1.0), Vector2(2.0, 1.0), Vector2(2.0, 3.0), Vector2(5.5, 3.0)]},
	{"kind": "guard", "route": [Vector2(13.0, 5.0), Vector2(13.0, 8.0), Vector2(10.0, 8.0), Vector2(10.0, 5.0)]},
]
const POLICE_SPAWNS := [Vector2(21.0, 2.5), Vector2(21.0, 9.0), Vector2(21.0, 5.8), Vector2(21.0, 0.8)]
