class_name AgencyLayout
extends RefCounted
## The Bureau of Nosy Affairs, a (made-up, cartoon) secret agency. Same constants as BankLayout. s = steel floor, D = door.
## Two security doors lead to the server rooms; the servers hold files (memos, photos, BLACK FILES) that you sell to the broker.
const MAP := [
	"sssssssssssssspprrrRrr", # z 0
	"sssssssssssssspprrrrrr",
	"sssssssssssssspprrrRrr",
	"sssssssssssssspprrrrrr",
	"sssssssssssssspprrrRrr",
	"ssssssssssssssDpprrrrr", # z 5  door row 1
	"ssssssssssssssDpprrRrr", # z 6  door row 2
	"sssssssssssssspprrrrrr",
	"sssssssssssssspprrrRrr",
	"sssssssssssssspprrrrrr",
	"sssssssssssssspprrrRrr", # z 10
]
const INTERIOR := "sD"
const FLOORS := {
	"s": [Color(0.42, 0.5, 0.62), Color(0.37, 0.45, 0.57)],
	"D": [Color(0.42, 0.5, 0.62), Color(0.37, 0.45, 0.57)],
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
## intel = which file the server holds (memo / photos / blackfile).
const STATIONS := [
	{"id": &"vault_door", "model": "Interact_VaultDoor", "cell": Vector2(6.75, 3.5), "size": Vector2(0.5, 3.0), "rot": 90.0, "height": 2.2, "bubble": 2.7, "zone_margin": 1.3},
	{"id": &"vault_door_2", "model": "Interact_VaultDoor", "cell": Vector2(2.75, 3.5), "size": Vector2(0.5, 3.0), "rot": 90.0, "height": 2.2, "bubble": 2.7, "zone_margin": 1.3},
	{"id": &"server_1", "intel": &"memo", "model": "Interact_ServerRack", "cell": Vector2(8.0, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_2", "intel": &"memo", "model": "Interact_ServerRack", "cell": Vector2(11.0, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_3", "intel": &"memo", "model": "Interact_ServerRack", "cell": Vector2(4.0, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_4", "intel": &"memo", "model": "Interact_ServerRack", "cell": Vector2(5.5, 9.4), "size": Vector2(1, 1), "rot": 180.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_5", "intel": &"photos", "model": "Interact_ServerRack", "cell": Vector2(0.6, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_6", "intel": &"photos", "model": "Interact_ServerRack", "cell": Vector2(1.6, 9.4), "size": Vector2(1, 1), "rot": 180.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_7", "intel": &"photos", "model": "Interact_ServerRack", "cell": Vector2(0.6, 4.5), "size": Vector2(1, 1), "rot": 90.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_8", "intel": &"blackfile", "model": "Interact_ServerRack", "cell": Vector2(1.8, 0.4), "size": Vector2(1, 1), "rot": 0.0, "height": 2.0, "bubble": 2.8},
	{"id": &"server_9", "intel": &"blackfile", "model": "Interact_ServerRack", "cell": Vector2(1.0, 7.0), "size": Vector2(1, 1), "rot": 90.0, "height": 2.0, "bubble": 2.8},
	{"id": &"getaway_car", "model": "Interact_Car", "cell": Vector2(17.4, 4.6), "size": Vector2(1.2, 2.2), "rot": -90.0, "height": 1.3, "bubble": 2.1, "zone_margin": 1.1},
]
const PROPS := [
	{"model": "Prop_Counter", "cell": Vector2(9, 4.2), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Counter", "cell": Vector2(10, 4.2), "size": Vector2(1, 1), "rot": 0.0, "height": 1.0},
	{"model": "Prop_Crate", "cell": Vector2(9.0, 7.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(12.0, 8.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(12.0, 5.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(4.5, 4.7), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(3.5, 7.2), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
	{"model": "Prop_Crate", "cell": Vector2(5.5, 2.5), "size": Vector2(1, 1), "rot": 0.0, "height": 0.95},
]
const PLAYER_START := Vector2(15.7, 5.0)
const BASE_GUARDS := 5
const GUARD_MODEL := "Char_Agent"
const GUARDS := [
	{"kind": "guard", "route": [Vector2(9.5, 7.2), Vector2(13.0, 7.2), Vector2(13.0, 9.8), Vector2(9.5, 9.8)]},
	{"kind": "guard", "route": [Vector2(8.5, 2.0), Vector2(13.0, 2.0), Vector2(13.0, 3.2), Vector2(8.5, 3.2)]},
	{"kind": "guard", "route": [Vector2(5.5, 5.5), Vector2(5.5, 9.0), Vector2(4.0, 9.0), Vector2(4.0, 5.5)]},
	{"kind": "guard", "route": [Vector2(5.5, 1.0), Vector2(4.0, 1.0), Vector2(4.0, 3.0), Vector2(5.5, 3.0)]},
	{"kind": "guard", "route": [Vector2(1.5, 2.0), Vector2(1.5, 9.0), Vector2(2.0, 5.5), Vector2(1.5, 2.0)]},
	{"kind": "guard", "route": [Vector2(11.5, 5.0), Vector2(8.5, 5.0), Vector2(8.5, 8.0), Vector2(11.5, 8.0)]},
	{"kind": "guard", "route": [Vector2(13.0, 5.0), Vector2(13.0, 7.0), Vector2(10.0, 7.0), Vector2(10.0, 5.0)]},
]
const POLICE_SPAWNS := [Vector2(21.0, 2.5), Vector2(21.0, 9.0), Vector2(21.0, 5.8), Vector2(21.0, 0.8)]
