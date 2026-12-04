class_name BrickBlueprints
extends RefCounted
## What the kids ask the husband to build. Pure data: the quest steps are generated from it (QuestDB) and the
## 3D build table draws it (BuildPlate3D). All bricks and names are our own: generic building bricks on a stud grid.
##
## A brick: pos = (x, layer, z) in studs on the 6 x 6 base plate, size = (width, depth) in studs, color = a key of COLORS.
## Bricks are listed bottom-up, in the order they have to be placed.

const COLORS := {
	&"red": {"name": "RED", "color": Color(0.93, 0.32, 0.3)},
	&"blue": {"name": "BLUE", "color": Color(0.27, 0.52, 0.92)},
	&"yellow": {"name": "YELLOW", "color": Color(0.98, 0.8, 0.25)},
	&"green": {"name": "GREEN", "color": Color(0.35, 0.78, 0.45)},
}

const BLUEPRINTS := {
	&"tower": {
		"title": "TOWER", "icon": &"brick_blue",
		"bricks": [
			{"pos": Vector3i(2, 0, 2), "size": Vector2i(2, 2), "color": &"red"},
			{"pos": Vector3i(2, 1, 2), "size": Vector2i(2, 2), "color": &"blue"},
			{"pos": Vector3i(2, 2, 2), "size": Vector2i(2, 2), "color": &"yellow"},
			{"pos": Vector3i(2, 3, 2), "size": Vector2i(2, 2), "color": &"green"},
			{"pos": Vector3i(2, 4, 2), "size": Vector2i(2, 2), "color": &"red"},
		],
	},
	&"house": {
		"title": "HOUSE", "icon": &"brick_red",
		"bricks": [
			{"pos": Vector3i(1, 0, 2), "size": Vector2i(4, 2), "color": &"yellow"},
			{"pos": Vector3i(1, 1, 2), "size": Vector2i(4, 2), "color": &"yellow"},
			{"pos": Vector3i(1, 2, 2), "size": Vector2i(4, 2), "color": &"red"},
			{"pos": Vector3i(2, 3, 2), "size": Vector2i(2, 2), "color": &"red"},
			{"pos": Vector3i(2, 4, 2), "size": Vector2i(2, 1), "color": &"green"},
		],
	},
	&"bridge": {
		"title": "BRIDGE", "icon": &"brick_green",
		"bricks": [
			{"pos": Vector3i(0, 0, 2), "size": Vector2i(2, 2), "color": &"red"},
			{"pos": Vector3i(4, 0, 2), "size": Vector2i(2, 2), "color": &"red"},
			{"pos": Vector3i(0, 1, 2), "size": Vector2i(6, 2), "color": &"blue"},
			{"pos": Vector3i(2, 2, 2), "size": Vector2i(2, 2), "color": &"yellow"},
			{"pos": Vector3i(2, 3, 2), "size": Vector2i(2, 2), "color": &"green"},
		],
	},
}

## Size of one stud and of one brick layer in metres (the base plate is 6 x 6 studs).
const STUD := 0.2
const LAYER := 0.12
const PLATE_STUDS := 6


static func ids() -> Array:
	return BLUEPRINTS.keys()


static func item_for(color: StringName) -> StringName:
	return StringName("brick_" + String(color))
