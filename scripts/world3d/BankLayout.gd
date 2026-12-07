class_name BankLayout
extends RefCounted
## The bank for the heist, as data (same constants as HouseLayout, so HouseBuilder can build it).
##   v = vault floor   b = marble lobby   D = front door (marble)   p = sidewalk   r = road   R = road with a lane marking
## The vault is the west part (x 0-6); the lobby (x 7-13) has the tellers' counter; the door is in the east wall.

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
	"v": [Color(0.5, 0.54, 0.62), Color(0.44, 0.48, 0.56)],
	"b": [Color(0.9, 0.87, 0.82), Color(0.8, 0.77, 0.73)],
	"D": [Color(0.9, 0.87, 0.82), Color(0.8, 0.77, 0.73)],
	"p": [Color(0.7, 0.68, 0.64), Color(0.64, 0.62, 0.58)],
}

const WALL_THICKNESS := 0.4
const WALL_HEIGHT := 2.4
const FRONT_WALL_HEIGHT := 0.55

## The wall between the vault and the lobby has a 3 m gap, closed by the vault door.
const PARTITIONS := [
	{"x": 7.0, "z0": 0.0, "z1": 3.5},
	{"x": 7.0, "z0": 6.5, "z1": 11.0},
]

const STATIONS := [
	{"id": &"vault_door", "model": "Interact_VaultDoor", "cell": Vector2(6.75, 3.5), "size": Vector2(0.5, 3.0), "rot": 90.0, "height": 2.2, "bubble": 2.7, "zone_margin": 1.3},
	{"id": &"cash_1", "loot": 200, "model": "Interact_CashRegister", "cell": Vector2(9, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9},
	{"id": &"cash_2", "loot": 200, "model": "Interact_CashRegister", "cell": Vector2(10, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9},
	{"id": &"cash_3", "loot": 200, "model": "Interact_CashRegister", "cell": Vector2(11, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9},
	{"id": &"cash_4", "loot": 200, "model": "Interact_CashRegister", "cell": Vector2(12, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.2, "bubble": 1.9},
	{"id": &"vault_cash_1", "loot": 1000, "model": "Interact_MoneyPile", "cell": Vector2(1, 1), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5},
	{"id": &"vault_cash_2", "loot": 1000, "model": "Interact_MoneyPile", "cell": Vector2(2, 8.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5},
	{"id": &"vault_cash_3", "loot": 1000, "model": "Interact_MoneyPile", "cell": Vector2(4, 4.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.7, "bubble": 1.5},
	{"id": &"getaway_car", "model": "Interact_Car", "cell": Vector2(17.4, 4.6), "size": Vector2(1.2, 2.2), "rot": -90.0, "height": 1.3, "bubble": 2.1, "zone_margin": 1.1},
]

## Crates and counters: also COVER. Bullets fly at 0.8 m, so anything taller than that stops them.
const PROPS := [
	{"model": "Prop_Counter", "cell": Vector2(8, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(13, 3), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Crate", "cell": Vector2(9, 6), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(11, 8), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(8, 9), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Bench", "cell": Vector2(10, 5.2), "size": Vector2(2, 0.7), "rot": 0.0, "height": 0.9},
	{"model": "Prop_Crate", "cell": Vector2(3, 2), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(4, 7), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(1, 4.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
]

const PLAYER_START := Vector2(14.6, 5.0)

## Guards patrol these loops (cells). The first heist uses the first two, later heists add more.
const GUARDS := [
	{"kind": "guard", "route": [Vector2(10.5, 7.2), Vector2(12.5, 7.2), Vector2(12.5, 9.5), Vector2(9.5, 9.5)]},
	{"kind": "guard", "route": [Vector2(9.5, 1.2), Vector2(12.5, 1.2), Vector2(12.5, 2.2), Vector2(9.5, 2.2)]},
	{"kind": "guard", "route": [Vector2(5.5, 6.0), Vector2(5.5, 9.5), Vector2(2.0, 9.5), Vector2(2.0, 6.0)]},
	{"kind": "guard", "route": [Vector2(5.5, 1.0), Vector2(2.5, 1.0), Vector2(2.5, 3.0), Vector2(5.5, 3.0)]},
	{"kind": "guard", "route": [Vector2(8.5, 5.0), Vector2(8.5, 8.0), Vector2(8.5, 5.0), Vector2(11.5, 5.0)]},
]

## Police arrive from the road, east of the sidewalk, and run for the door.
const POLICE_SPAWNS := [Vector2(21.0, 2.5), Vector2(21.0, 9.0), Vector2(21.0, 5.8), Vector2(21.0, 0.8)]
