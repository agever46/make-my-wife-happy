class_name PlaceholderFactory
extends RefCounted
## Clean stand-in models made of beveled boxes with flat colours. Same names and sizes as the planned Blender models.
## Every model: origin bottom-centre on the floor, front = +Z.

static var _mats := {}


static func make(model_name: String) -> Node3D:
	var root := Node3D.new()
	root.name = model_name
	if model_name.begins_with("Char_Husband_"):
		_husband(root)
		_recolor_outfit(root, StringName(model_name.trim_prefix("Char_Husband_")))
		return root
	match model_name:
		"Char_Husband": _husband(root)
		"Char_Wife": _wife(root)
		"Char_Disguise": _disguise(root)
		"Car_taxi": _taxi_car(root)
		"Prop_Plant": _plant(root)
		"Prop_AlarmBox": _alarm_box(root)
		"Prop_Camera": _camera_prop(root)
		"Car_heli": _heli(root)
		"Interact_SprayRack": _spray_rack(root)
		"Interact_WashStand": _wash_stand(root)
		"Car_police_heli": _heli(root, true)
		"Car_riot": _riot_truck(root)
		"Car_tank": _tank(root)
		"Prop_Bookshelf": _bookshelf(root)
		"Prop_Safe": _safe(root)
		"Interact_Fridge": _fridge(root)
		"Interact_CoffeeMachine": _coffee_machine(root)
		"Interact_TrashCan": _trash_can(root)
		"Interact_Dumpster": _dumpster(root)
		"Prop_Counter": _counter(root)
		"Prop_Couch": _couch(root)
		"Prop_CoffeeTable": _coffee_table(root)
		"Prop_Rug": _rug(root)
		"Prop_TV": _tv(root)
		"Interact_WashingMachine": _washing_machine(root)
		"Interact_Sink": _sink(root)
		"Interact_Stain": _stain(root)
		"Interact_Clothesline": _clothesline(root)
		"Interact_Mailbox": _mailbox(root)
		"Interact_LeashHook": _leash_hook(root)
		"Interact_Dog": _dog(root)
		"Interact_Car": _car(root)
		"Interact_Stove": _stove(root)
		"Interact_ToyBox": _toy_box(root)
		"Interact_Pantry": _pantry(root)
		"Char_Guard": _armed_person(root, Color(0.35, 0.38, 0.45), Color(0.2, 0.22, 0.28), Color(0.15, 0.17, 0.22), false)
		"Char_Cop": _armed_person(root, Color(0.2, 0.35, 0.8), Color(0.12, 0.2, 0.5), Color(0.1, 0.16, 0.4), true)
		"Interact_VaultDoor": _vault_door(root)
		"Interact_WeaponRack": _weapon_rack(root)
		"Interact_VestStand": _vest_stand(root)
		"Interact_GiftStand": _gift_stand(root)
		"Interact_UpgradeBench": _upgrade_bench(root)
		"Interact_Podium": _podium(root)
		"Interact_SlotMachine": _slot_machine(root)
		"Prop_Roulette": _roulette(root)
		"Interact_ServerRack": _server_rack(root)
		"Char_Agent": _armed_person(root, Color(0.1, 0.1, 0.14), Color(0.12, 0.12, 0.16), Color(0.06, 0.06, 0.08), false)
		"Char_Broker": _armed_person(root, Color(0.55, 0.38, 0.3), Color(0.25, 0.22, 0.2), Color(0.35, 0.25, 0.3), false, false)
		"Interact_ToolChest": _tool_chest(root)
		"Car_starter", "Car_sedan", "Car_sports", "Car_super": _car_variant(root, model_name)
		"Car_police": _police_car(root)
		"Char_Ped_A": _armed_person(root, Color(0.92, 0.42, 0.5), Color(0.28, 0.33, 0.5), Color(0.3, 0.2, 0.15), false, false)
		"Char_Ped_B": _armed_person(root, Color(0.4, 0.75, 0.55), Color(0.35, 0.3, 0.28), Color(0.15, 0.12, 0.1), false, false)
		"Char_Ped_C": _armed_person(root, Color(0.98, 0.8, 0.35), Color(0.25, 0.25, 0.32), Color(0.7, 0.45, 0.2), false, false)
		"Char_Shopkeeper": _armed_person(root, Color(0.8, 0.45, 0.2), Color(0.3, 0.25, 0.22), Color(0.85, 0.7, 0.3), false, false)
		"Interact_CashRegister": _cash_register(root)
		"Interact_MoneyPile": _money_pile(root)
		"Interact_Van": _van(root)
		"Prop_Crate": _crate(root)
		"Prop_Bench": _bench(root)
		"Interact_BuildTable": _build_table(root)
		"Interact_BrickBox": _brick_box(root)
		"Interact_TomatoBed": _garden_bed(root, Vector2(1.0, 0.7), "tomato")
		"Interact_CarrotBed": _garden_bed(root, Vector2(0.9, 0.7), "carrot")
		"Interact_HerbBed": _garden_bed(root, Vector2(1.0, 0.6), "herb")
		"Prop_DiningTable": _dining_table(root)
		"Prop_Chair": _chair(root)
		"Prop_Bus": _bus(root)
		"Char_Kid_A": _kid(root, Color(0.98, 0.6, 0.25), Color(0.25, 0.15, 0.1), true)
		"Char_Kid_B": _kid(root, Color(0.35, 0.75, 0.45), Color(0.8, 0.55, 0.25), false)
		_:
			box(root, "Unknown", Vector3(0.8, 0.8, 0.8), Vector3.ZERO, Color(1.0, 0.0, 1.0))
	return root


# --- helpers -----------------------------------------------------------------

static func mat(color: Color, emission: float = 0.0) -> StandardMaterial3D:
	var key := "%s|%s" % [color, emission]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.62
	m.metallic_specular = 0.4
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	_mats[key] = m
	return m


## A beveled box whose BOTTOM-CENTRE is at `base`.
static func box(parent: Node3D, part_name: String, size: Vector3, base: Vector3, color: Color, bevel: float = 0.04, emission: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	mi.mesh = Bevel.box(size, bevel)
	mi.material_override = mat(color, emission)
	mi.position = base + Vector3(0.0, size.y * 0.5, 0.0)
	parent.add_child(mi)
	return mi


## A soft sphere (heads, hands, hair, cheeks): chunky rounded forms like the Old Beater.
static func ball(parent: Node3D, part_name: String, radius: float, pos: Vector3, color: Color, squash: Vector3 = Vector3.ONE, emission: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 24
	sm.rings = 16
	mi.mesh = sm
	mi.material_override = mat(color, emission)
	mi.position = pos
	mi.scale = squash
	parent.add_child(mi)
	return mi


## Eyes with a highlight, nose and cheeks on a head pivot whose skull centre is near y=0.17.
static func _face(head: Node3D, half_w: float, eye_y: float, front_z: float, mouth: Color) -> void:
	for side in [-1.0, 1.0]:
		ball(head, "EyeL" if side < 0.0 else "EyeR", 0.032, Vector3(side * half_w * 0.45, eye_y, front_z), Color(0.1, 0.09, 0.1), Vector3(1, 1.25, 0.55))
		ball(head, "Glint", 0.011, Vector3(side * half_w * 0.45 + 0.012, eye_y + 0.016, front_z + 0.014), Color(1, 1, 1), Vector3.ONE, 0.6)
		ball(head, "Cheek", 0.038, Vector3(side * half_w * 0.72, eye_y - 0.085, front_z - 0.012), Color(0.98, 0.62, 0.55), Vector3(1, 0.7, 0.4))
		ball(head, "Ear", 0.045, Vector3(side * (half_w + 0.012), eye_y - 0.02, 0), SKIN, Vector3(0.45, 1, 0.8))
	ball(head, "Nose", 0.032, Vector3(0, eye_y - 0.055, front_z + 0.012), SKIN.darkened(0.07), Vector3(0.85, 1.1, 0.8))
	box(head, "Mouth", Vector3(0.085, 0.022, 0.02), Vector3(0, eye_y - 0.135, front_z - 0.004), mouth, 0.008)


static func pivot(parent: Node3D, node_name: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	n.position = pos
	parent.add_child(n)
	return n


# --- characters --------------------------------------------------------------

const SKIN := Color(0.96, 0.78, 0.64)
const HAIR := Color(0.36, 0.22, 0.14)


static func _husband(r: Node3D) -> void:
	for side in [-1.0, 1.0]:
		var leg := pivot(r, "LegL" if side < 0.0 else "LegR", Vector3(side * 0.12, 0.8, 0.0))
		box(leg, "Leg", Vector3(0.18, 0.68, 0.2), Vector3(0, -0.8 + 0.12, 0), Color(0.5, 0.5, 0.56))
		box(leg, "Slipper", Vector3(0.2, 0.12, 0.34), Vector3(0, -0.8, 0.06), Color(0.6, 0.45, 0.36), 0.05)
		var arm := pivot(r, "ArmL" if side < 0.0 else "ArmR", Vector3(side * 0.34, 1.38, 0.0))
		box(arm, "Sleeve", Vector3(0.16, 0.2, 0.18), Vector3(0, -0.2, 0), Color(0.25, 0.5, 0.9))
		box(arm, "Forearm", Vector3(0.13, 0.34, 0.15), Vector3(0, -0.54, 0), SKIN, 0.05)
		ball(arm, "Hand", 0.075, Vector3(0, -0.58, 0), SKIN, Vector3(0.9, 1.1, 0.95))
	box(r, "Torso", Vector3(0.52, 0.6, 0.3), Vector3(0, 0.8, 0), Color(0.25, 0.5, 0.9), 0.11)
	box(r, "TorsoStripe", Vector3(0.53, 0.09, 0.31), Vector3(0, 0.92, 0), Color(0.95, 0.8, 0.35), 0.04)
	box(r, "Collar", Vector3(0.3, 0.07, 0.2), Vector3(0, 1.38, 0.02), Color(0.16, 0.36, 0.72), 0.03)
	var head := pivot(r, "Head", Vector3(0, 1.42, 0))
	ball(head, "Skull", 0.19, Vector3(0, 0.17, 0), SKIN, Vector3(0.98, 0.96, 0.92))
	ball(head, "Hair", 0.195, Vector3(0, 0.235, -0.025), HAIR, Vector3(1.0, 0.78, 0.96))
	box(head, "Fringe", Vector3(0.34, 0.06, 0.09), Vector3(0, 0.27, 0.135), HAIR, 0.03)
	_face(head, 0.185, 0.19, 0.16, Color(0.55, 0.3, 0.28))
	box(head, "Stubble", Vector3(0.24, 0.07, 0.02), Vector3(0, 0.015, 0.15), Color(0.62, 0.5, 0.42), 0.01)


## The costume-shop look: the husband in a pink dress, a blond wig and sunglasses.
static func _disguise(r: Node3D) -> void:
	_husband(r)
	for n in ["Torso", "Hair", "Fringe", "Stubble"]:
		var old := r.find_child(n, true, false)
		if old != null:
			old.get_parent().remove_child(old)
			old.free()
	var pink := Color(0.95, 0.4, 0.62)
	var blond := Color(0.95, 0.8, 0.3)
	box(r, "Torso", Vector3(0.52, 0.6, 0.3), Vector3(0, 0.8, 0), pink, 0.06)
	box(r, "Skirt", Vector3(0.7, 0.42, 0.42), Vector3(0, 0.4, 0), pink, 0.08)
	var head := r.find_child("Head", true, false) as Node3D
	box(head, "Wig", Vector3(0.42, 0.14, 0.4), Vector3(0, 0.3, -0.01), blond, 0.05)
	box(head, "WigBack", Vector3(0.42, 0.5, 0.12), Vector3(0, -0.12, -0.2), blond, 0.05)
	box(head, "Shades", Vector3(0.3, 0.07, 0.03), Vector3(0, 0.17, 0.175), Color(0.08, 0.08, 0.1), 0.01)
	box(head, "Lips", Vector3(0.1, 0.03, 0.02), Vector3(0, 0.04, 0.168), Color(0.85, 0.15, 0.3), 0.008)


static func _wife(r: Node3D) -> void:
	# Standing, posable like the kids: hip pivots (LegL / LegR) with knees, shoulder pivots (ArmL / ArmR).
	# The couch pose and the walking / stirring animations are done by rotating these pivots (see Wife3D.gd).
	var jeans := Color(0.2, 0.26, 0.4)
	var top := Color(0.2, 0.62, 0.6)
	for side in [-1.0, 1.0]:
		var leg := pivot(r, "LegL" if side < 0.0 else "LegR", Vector3(side * 0.1, 0.78, 0.0))
		box(leg, "Thigh", Vector3(0.16, 0.38, 0.18), Vector3(0, -0.38, 0), jeans, 0.04)
		var knee := pivot(leg, "KneeL" if side < 0.0 else "KneeR", Vector3(0, -0.38, 0))
		box(knee, "Shin", Vector3(0.14, 0.28, 0.16), Vector3(0, -0.28, 0), jeans, 0.04)
		box(knee, "Shoe", Vector3(0.15, 0.1, 0.26), Vector3(0, -0.38, 0.04), Color(0.95, 0.95, 0.95), 0.04)
		var arm := pivot(r, "ArmL" if side < 0.0 else "ArmR", Vector3(side * 0.29, 1.24, 0.0))
		box(arm, "Sleeve", Vector3(0.13, 0.22, 0.15), Vector3(0, -0.22, 0), top, 0.04)
		box(arm, "Forearm", Vector3(0.11, 0.28, 0.13), Vector3(0, -0.5, 0), SKIN, 0.045)
		ball(arm, "Hand", 0.065, Vector3(0, -0.54, 0), SKIN, Vector3(0.9, 1.1, 0.95))
	box(r, "Torso", Vector3(0.44, 0.5, 0.25), Vector3(0, 0.78, 0), top, 0.1)
	box(r, "TorsoStripe", Vector3(0.45, 0.07, 0.26), Vector3(0, 0.9, 0), Color(0.98, 0.85, 0.4), 0.03)
	var head := pivot(r, "Head", Vector3(0, 1.3, 0))
	ball(head, "Skull", 0.17, Vector3(0, 0.15, 0), SKIN, Vector3(0.98, 0.98, 0.92))
	ball(head, "Hair", 0.175, Vector3(0, 0.21, -0.03), HAIR, Vector3(1.02, 0.85, 0.98))
	ball(head, "HairBack", 0.16, Vector3(0, 0.02, -0.1), HAIR, Vector3(1.0, 1.25, 0.7))
	ball(head, "Bun", 0.085, Vector3(0, 0.36, -0.1), HAIR)
	_face(head, 0.165, 0.17, 0.143, Color(0.78, 0.22, 0.3))
	box(head, "BrowL", Vector3(0.08, 0.02, 0.02), Vector3(-0.075, 0.235, 0.14), HAIR, 0.008)
	box(head, "BrowR", Vector3(0.08, 0.02, 0.02), Vector3(0.075, 0.235, 0.14), HAIR, 0.008)


# --- stations ----------------------------------------------------------------

static func _fridge(r: Node3D) -> void:
	box(r, "Body", Vector3(0.86, 1.85, 0.78), Vector3.ZERO, Color(0.92, 0.94, 0.97), 0.07)
	box(r, "DoorGap", Vector3(0.86, 0.03, 0.02), Vector3(0, 1.22, 0.39), Color(0.55, 0.58, 0.64), 0.005)
	box(r, "HandleTop", Vector3(0.05, 0.4, 0.05), Vector3(0.3, 1.3, 0.4), Color(0.6, 0.63, 0.7), 0.015)
	box(r, "HandleBottom", Vector3(0.05, 0.5, 0.05), Vector3(0.3, 0.55, 0.4), Color(0.6, 0.63, 0.7), 0.015)
	box(r, "Magnet", Vector3(0.1, 0.1, 0.02), Vector3(-0.2, 1.5, 0.4), Color(0.95, 0.4, 0.45), 0.02)


static func _counter(r: Node3D) -> void:
	box(r, "Cabinet", Vector3(0.96, 0.84, 0.82), Vector3.ZERO, Color(0.95, 0.9, 0.82), 0.05)
	box(r, "Top", Vector3(1.0, 0.07, 0.86), Vector3(0, 0.84, 0), Color(0.68, 0.48, 0.3), 0.025)
	box(r, "Handle", Vector3(0.3, 0.04, 0.03), Vector3(0, 0.6, 0.42), Color(0.55, 0.55, 0.6), 0.01)


static func _coffee_machine(r: Node3D) -> void:
	_counter(r)
	box(r, "Machine", Vector3(0.52, 0.44, 0.42), Vector3(0, 0.91, -0.05), Color(0.74, 0.76, 0.82), 0.06)
	box(r, "Top", Vector3(0.44, 0.1, 0.36), Vector3(0, 1.35, -0.05), Color(0.35, 0.37, 0.44), 0.03)
	box(r, "Spout", Vector3(0.1, 0.1, 0.1), Vector3(0, 1.02, 0.17), Color(0.2, 0.2, 0.25), 0.02)
	box(r, "Cup", Vector3(0.1, 0.1, 0.1), Vector3(0, 0.91, 0.17), Color(0.95, 0.95, 0.9), 0.025)
	box(r, "Light", Vector3(0.06, 0.06, 0.02), Vector3(0.17, 1.2, 0.17), Color(0.95, 0.25, 0.25), 0.01, 1.5)


static func _trash_can(r: Node3D) -> void:
	box(r, "Body", Vector3(0.56, 0.72, 0.56), Vector3.ZERO, Color(0.5, 0.6, 0.56), 0.08)
	box(r, "Lid", Vector3(0.62, 0.1, 0.62), Vector3(0, 0.72, 0), Color(0.3, 0.36, 0.34), 0.04)
	box(r, "Knob", Vector3(0.12, 0.06, 0.12), Vector3(0, 0.82, 0), Color(0.22, 0.26, 0.25), 0.02)
	box(r, "Pedal", Vector3(0.2, 0.05, 0.12), Vector3(0, 0.0, 0.32), Color(0.22, 0.26, 0.25), 0.02)


static func _dumpster(r: Node3D) -> void:
	box(r, "Body", Vector3(1.8, 1.0, 0.9), Vector3(0, 0.12, 0), Color(0.2, 0.58, 0.32), 0.08)
	box(r, "Lid", Vector3(1.86, 0.12, 0.96), Vector3(0, 1.12, 0), Color(0.12, 0.16, 0.15), 0.04)
	box(r, "Stripe", Vector3(1.82, 0.12, 0.92), Vector3(0, 0.6, 0), Color(0.16, 0.45, 0.26), 0.04)
	for x in [-0.75, 0.75]:
		box(r, "Wheel", Vector3(0.14, 0.14, 0.14), Vector3(x, 0.0, 0.3), Color(0.1, 0.1, 0.12), 0.04)
		box(r, "Wheel", Vector3(0.14, 0.14, 0.14), Vector3(x, 0.0, -0.3), Color(0.1, 0.1, 0.12), 0.04)


# --- living room -------------------------------------------------------------

static func _couch(r: Node3D) -> void:
	var purple := Color(0.5, 0.36, 0.72)
	var light := Color(0.62, 0.48, 0.84)
	box(r, "Base", Vector3(3.0, 0.4, 1.0), Vector3.ZERO, purple, 0.08)
	box(r, "Back", Vector3(3.0, 0.95, 0.3), Vector3(0, 0.0, -0.35), purple, 0.1)
	for x in [-1.0, 0.0, 1.0]:
		box(r, "Cushion", Vector3(0.94, 0.16, 0.72), Vector3(x * 0.96, 0.4, 0.1), light, 0.06)
	for x in [-1.4, 1.4]:
		box(r, "Arm", Vector3(0.28, 0.68, 1.0), Vector3(x, 0.0, 0.0), purple, 0.09)


static func _coffee_table(r: Node3D) -> void:
	var wood := Color(0.72, 0.5, 0.32)
	box(r, "Top", Vector3(1.2, 0.08, 0.7), Vector3(0, 0.36, 0), wood, 0.03)
	for x in [-0.5, 0.5]:
		for z in [-0.26, 0.26]:
			box(r, "Leg", Vector3(0.08, 0.36, 0.08), Vector3(x, 0.0, z), Color(0.55, 0.38, 0.24), 0.02)
	box(r, "Mug", Vector3(0.1, 0.1, 0.1), Vector3(0.3, 0.44, 0.05), Color(0.95, 0.5, 0.4), 0.03)


static func _rug(r: Node3D) -> void:
	box(r, "Border", Vector3(3.0, 0.04, 2.0), Vector3.ZERO, Color(0.86, 0.38, 0.38), 0.015)
	box(r, "Inner", Vector3(2.6, 0.05, 1.6), Vector3.ZERO, Color(0.98, 0.9, 0.76), 0.015)


static func _tv(r: Node3D) -> void:
	box(r, "Stand", Vector3(1.8, 0.5, 0.6), Vector3.ZERO, Color(0.66, 0.46, 0.3), 0.05)
	box(r, "Frame", Vector3(1.4, 0.82, 0.1), Vector3(0, 0.55, 0), Color(0.1, 0.11, 0.15), 0.04)
	box(r, "Screen", Vector3(1.28, 0.7, 0.02), Vector3(0, 0.61, 0.05), Color(0.3, 0.5, 0.75), 0.005, 0.7)


# --- chores: kitchen, yard ------------------------------------------------------

static func _washing_machine(r: Node3D) -> void:
	box(r, "Body", Vector3(0.88, 0.95, 0.8), Vector3.ZERO, Color(0.9, 0.92, 0.96), 0.07)
	box(r, "Panel", Vector3(0.88, 0.16, 0.04), Vector3(0, 0.78, 0.4), Color(0.55, 0.6, 0.75), 0.02)
	box(r, "Door", Vector3(0.5, 0.5, 0.06), Vector3(0, 0.2, 0.4), Color(0.35, 0.5, 0.7), 0.06)
	box(r, "Glass", Vector3(0.38, 0.38, 0.03), Vector3(0, 0.26, 0.44), Color(0.6, 0.8, 0.95), 0.04, 0.3)
	box(r, "Knob", Vector3(0.1, 0.1, 0.05), Vector3(0.25, 0.8, 0.43), Color(0.95, 0.5, 0.3), 0.03)


static func _sink(r: Node3D) -> void:
	_counter(r)
	box(r, "Basin", Vector3(0.6, 0.06, 0.5), Vector3(0, 0.86, 0.02), Color(0.78, 0.8, 0.86), 0.03)
	box(r, "Water", Vector3(0.5, 0.02, 0.4), Vector3(0, 0.92, 0.02), Color(0.5, 0.75, 0.95), 0.01, 0.3)
	box(r, "TapBase", Vector3(0.08, 0.3, 0.08), Vector3(0, 0.9, -0.28), Color(0.7, 0.72, 0.78), 0.02)
	box(r, "TapSpout", Vector3(0.07, 0.07, 0.24), Vector3(0, 1.14, -0.17), Color(0.7, 0.72, 0.78), 0.02)


static func _stain(r: Node3D) -> void:
	var c := Color(0.32, 0.2, 0.14)
	box(r, "Blob1", Vector3(0.7, 0.03, 0.55), Vector3.ZERO, c, 0.012)
	box(r, "Blob2", Vector3(0.45, 0.03, 0.7), Vector3(0.1, 0, 0.05), c, 0.012)
	box(r, "Blob3", Vector3(0.25, 0.03, 0.25), Vector3(-0.35, 0, -0.2), c, 0.012)
	box(r, "Blob4", Vector3(0.18, 0.03, 0.18), Vector3(0.38, 0, 0.3), c, 0.012)


static func _clothesline(r: Node3D) -> void:
	for x in [-0.9, 0.9]:
		box(r, "Pole", Vector3(0.1, 1.9, 0.1), Vector3(x, 0, 0), Color(0.6, 0.45, 0.3), 0.03)
	box(r, "Line", Vector3(1.8, 0.03, 0.03), Vector3(0, 1.75, 0), Color(0.9, 0.9, 0.85), 0.01)
	var colors := [Color(0.95, 0.4, 0.5), Color(0.4, 0.7, 0.95), Color(0.98, 0.85, 0.35)]
	for i in 3:
		box(r, "Cloth", Vector3(0.36, 0.5, 0.04), Vector3(-0.55 + i * 0.55, 1.25, 0), colors[i], 0.02)


static func _mailbox(r: Node3D) -> void:
	box(r, "Post", Vector3(0.12, 0.9, 0.12), Vector3.ZERO, Color(0.6, 0.45, 0.3), 0.03)
	box(r, "Box", Vector3(0.45, 0.3, 0.7), Vector3(0, 0.9, 0), Color(0.85, 0.3, 0.3), 0.07)
	box(r, "Flag", Vector3(0.04, 0.3, 0.12), Vector3(0.24, 0.98, -0.1), Color(0.98, 0.85, 0.3), 0.01)


static func _leash_hook(r: Node3D) -> void:
	box(r, "Board", Vector3(0.7, 0.9, 0.08), Vector3(0, 0.7, -0.14), Color(0.62, 0.42, 0.26), 0.03)
	box(r, "Hook", Vector3(0.06, 0.06, 0.12), Vector3(0, 1.3, -0.06), Color(0.8, 0.8, 0.85), 0.015)
	box(r, "Leash", Vector3(0.05, 0.5, 0.03), Vector3(0, 0.8, -0.08), Color(0.9, 0.25, 0.3), 0.01)


static func _dog(r: Node3D) -> void:
	var fur := Color(0.85, 0.62, 0.35)
	box(r, "Body", Vector3(0.4, 0.38, 0.7), Vector3(0, 0.22, 0), fur, 0.07)
	box(r, "Head", Vector3(0.32, 0.3, 0.32), Vector3(0, 0.45, 0.4), fur, 0.07)
	box(r, "Snout", Vector3(0.16, 0.12, 0.14), Vector3(0, 0.46, 0.6), Color(0.95, 0.85, 0.7), 0.03)
	box(r, "Nose", Vector3(0.06, 0.05, 0.04), Vector3(0, 0.52, 0.68), Color(0.1, 0.1, 0.12), 0.01)
	box(r, "EarL", Vector3(0.08, 0.2, 0.1), Vector3(-0.18, 0.5, 0.38), Color(0.6, 0.4, 0.22), 0.03)
	box(r, "EarR", Vector3(0.08, 0.2, 0.1), Vector3(0.18, 0.5, 0.38), Color(0.6, 0.4, 0.22), 0.03)
	box(r, "Tail", Vector3(0.07, 0.07, 0.3), Vector3(0, 0.45, -0.45), fur, 0.02)
	for x in [-0.14, 0.14]:
		box(r, "FrontLeg", Vector3(0.1, 0.22, 0.1), Vector3(x, 0.0, 0.25), fur, 0.03)
		box(r, "BackLeg", Vector3(0.1, 0.22, 0.1), Vector3(x, 0.0, -0.25), fur, 0.03)


static func _car(r: Node3D) -> void:
	box(r, "Body", Vector3(1.9, 0.5, 0.92), Vector3(0, 0.22, 0), Color(0.9, 0.4, 0.3), 0.08)
	box(r, "Cabin", Vector3(1.0, 0.4, 0.8), Vector3(-0.1, 0.72, 0), Color(0.95, 0.55, 0.45), 0.08)
	box(r, "Window", Vector3(0.92, 0.26, 0.82), Vector3(-0.1, 0.79, 0), Color(0.6, 0.8, 0.92), 0.05, 0.2)
	box(r, "Trunk", Vector3(0.04, 0.3, 0.7), Vector3(-0.95, 0.4, 0), Color(0.7, 0.28, 0.2), 0.01)
	for x in [-0.6, 0.6]:
		for z in [-0.42, 0.42]:
			box(r, "Wheel", Vector3(0.34, 0.34, 0.12), Vector3(x, 0.0, z), Color(0.12, 0.12, 0.15), 0.05)


# --- dinner ---------------------------------------------------------------------

static func _stove(r: Node3D) -> void:
	_counter(r)
	box(r, "Cooktop", Vector3(0.84, 0.04, 0.7), Vector3(0, 0.91, 0), Color(0.15, 0.15, 0.18), 0.015)
	for x in [-0.2, 0.2]:
		for z in [-0.15, 0.15]:
			box(r, "Burner", Vector3(0.22, 0.02, 0.22), Vector3(x, 0.95, z), Color(0.35, 0.35, 0.4), 0.01)
	box(r, "Pot", Vector3(0.34, 0.26, 0.34), Vector3(-0.2, 0.95, 0.15), Color(0.75, 0.78, 0.85), 0.05)
	box(r, "PotHandle", Vector3(0.14, 0.04, 0.05), Vector3(-0.42, 1.12, 0.15), Color(0.2, 0.2, 0.24), 0.01)
	box(r, "Knob", Vector3(0.07, 0.07, 0.04), Vector3(0.22, 0.75, 0.42), Color(0.95, 0.5, 0.3), 0.02)
	box(r, "Knob", Vector3(0.07, 0.07, 0.04), Vector3(-0.22, 0.75, 0.42), Color(0.95, 0.5, 0.3), 0.02)


static func _dining_table(r: Node3D) -> void:
	var wood := Color(0.7, 0.48, 0.3)
	box(r, "Top", Vector3(1.95, 0.08, 0.92), Vector3(0, 0.72, 0), wood, 0.03)
	box(r, "Cloth", Vector3(1.9, 0.02, 0.5), Vector3(0, 0.8, 0), Color(0.98, 0.9, 0.75), 0.008)
	for x in [-0.85, 0.85]:
		for z in [-0.38, 0.38]:
			box(r, "Leg", Vector3(0.09, 0.72, 0.09), Vector3(x, 0.0, z), Color(0.55, 0.38, 0.24), 0.02)


static func _chair(r: Node3D) -> void:
	var wood := Color(0.62, 0.42, 0.26)
	box(r, "Seat", Vector3(0.5, 0.06, 0.5), Vector3(0, 0.42, 0), wood, 0.02)
	box(r, "Back", Vector3(0.5, 0.5, 0.06), Vector3(0, 0.48, -0.22), wood, 0.02)
	for x in [-0.2, 0.2]:
		for z in [-0.2, 0.2]:
			box(r, "Leg", Vector3(0.05, 0.42, 0.05), Vector3(x, 0.0, z), Color(0.5, 0.34, 0.2), 0.01)


static func _bus(r: Node3D) -> void:
	var yellow := Color(0.98, 0.78, 0.15)
	box(r, "Body", Vector3(2.1, 1.1, 5.0), Vector3(0, 0.3, 0), yellow, 0.12)
	box(r, "Roof", Vector3(1.96, 0.18, 4.7), Vector3(0, 1.4, 0), Color(0.99, 0.84, 0.3), 0.06)
	box(r, "Stripe", Vector3(2.14, 0.1, 5.04), Vector3(0, 0.78, 0), Color(0.15, 0.15, 0.18), 0.02)
	box(r, "Hood", Vector3(1.9, 0.5, 0.9), Vector3(0, 0.3, 2.7), yellow, 0.1)
	for z in [-1.7, -0.9, -0.1, 0.7]:
		box(r, "WindowL", Vector3(0.04, 0.4, 0.55), Vector3(-1.06, 0.95, z), Color(0.55, 0.78, 0.92), 0.01, 0.2)
		box(r, "WindowR", Vector3(0.04, 0.4, 0.55), Vector3(1.06, 0.95, z), Color(0.55, 0.78, 0.92), 0.01, 0.2)
	box(r, "Door", Vector3(0.05, 0.9, 0.7), Vector3(-1.07, 0.35, 1.5), Color(0.3, 0.55, 0.7), 0.01)
	box(r, "StopSign", Vector3(0.05, 0.3, 0.3), Vector3(-1.12, 0.85, 0.35), Color(0.9, 0.2, 0.2), 0.02)
	box(r, "Windshield", Vector3(1.8, 0.45, 0.04), Vector3(0, 0.9, 2.28), Color(0.55, 0.78, 0.92), 0.01, 0.2)
	for x in [-1.0, 1.0]:
		for z in [-1.6, 1.6]:
			box(r, "Wheel", Vector3(0.18, 0.5, 0.5), Vector3(x, 0.0, z), Color(0.1, 0.1, 0.12), 0.06)


static func _kid(r: Node3D, shirt: Color, hair: Color, pigtails: bool) -> void:
	var inner := Node3D.new()
	inner.name = "KidBody"
	inner.scale = Vector3.ONE * 0.7
	r.add_child(inner)
	for side in [-1.0, 1.0]:
		var leg := pivot(inner, "LegL" if side < 0.0 else "LegR", Vector3(side * 0.11, 0.8, 0.0))
		box(leg, "Thigh", Vector3(0.18, 0.4, 0.2), Vector3(0, -0.4, 0), Color(0.3, 0.4, 0.7))
		var knee := pivot(leg, "KneeL" if side < 0.0 else "KneeR", Vector3(0, -0.4, 0))
		box(knee, "Shin", Vector3(0.17, 0.28, 0.18), Vector3(0, -0.28, 0), Color(0.3, 0.4, 0.7))
		box(knee, "Shoe", Vector3(0.2, 0.12, 0.32), Vector3(0, -0.4, 0.06), Color(0.95, 0.95, 0.95), 0.05)
		var arm := pivot(inner, "ArmL" if side < 0.0 else "ArmR", Vector3(side * 0.3, 1.34, 0.0))
		box(arm, "Sleeve", Vector3(0.15, 0.2, 0.17), Vector3(0, -0.2, 0), shirt)
		box(arm, "Forearm", Vector3(0.12, 0.32, 0.14), Vector3(0, -0.52, 0), SKIN, 0.05)
		ball(arm, "Hand", 0.07, Vector3(0, -0.56, 0), SKIN, Vector3(0.9, 1.1, 0.95))
	box(inner, "Torso", Vector3(0.46, 0.58, 0.28), Vector3(0, 0.8, 0), shirt, 0.11)
	var head := pivot(inner, "Head", Vector3(0, 1.4, 0))
	ball(head, "Skull", 0.22, Vector3(0, 0.2, 0), SKIN, Vector3(0.98, 0.96, 0.92))
	ball(head, "Hair", 0.225, Vector3(0, 0.28, -0.03), hair, Vector3(1.0, 0.75, 0.96))
	_face(head, 0.215, 0.22, 0.185, Color(0.75, 0.25, 0.3))
	if pigtails:
		ball(head, "PigtailL", 0.09, Vector3(-0.26, 0.08, 0.0), hair, Vector3(0.8, 1.7, 0.8))
		ball(head, "PigtailR", 0.09, Vector3(0.26, 0.08, 0.0), hair, Vector3(0.8, 1.7, 0.8))
		ball(head, "BowL", 0.045, Vector3(-0.24, 0.3, 0.05), Color(0.95, 0.4, 0.62), Vector3(1.4, 0.7, 0.7))
		ball(head, "BowR", 0.045, Vector3(0.24, 0.3, 0.05), Color(0.95, 0.4, 0.62), Vector3(1.4, 0.7, 0.7))


static func _toy_box(r: Node3D) -> void:
	box(r, "Box", Vector3(0.9, 0.5, 0.7), Vector3.ZERO, Color(0.35, 0.6, 0.9), 0.07)
	box(r, "Rim", Vector3(0.96, 0.08, 0.76), Vector3(0, 0.5, 0), Color(0.25, 0.45, 0.8), 0.03)
	box(r, "BlockA", Vector3(0.22, 0.22, 0.22), Vector3(-0.2, 0.58, 0.0), Color(0.95, 0.4, 0.4), 0.04)
	box(r, "BlockB", Vector3(0.2, 0.2, 0.2), Vector3(0.12, 0.58, 0.1), Color(0.98, 0.85, 0.3), 0.04)
	box(r, "BlockC", Vector3(0.18, 0.18, 0.18), Vector3(0.0, 0.78, -0.05), Color(0.5, 0.85, 0.5), 0.04)


# --- cooking: pantry and garden ------------------------------------------------------

static func _pantry(r: Node3D) -> void:
	var wood := Color(0.72, 0.5, 0.32)
	box(r, "Body", Vector3(0.9, 1.7, 0.55), Vector3.ZERO, wood, 0.05)
	box(r, "DoorL", Vector3(0.42, 0.9, 0.04), Vector3(-0.22, 0.1, 0.29), Color(0.82, 0.6, 0.4), 0.02)
	box(r, "DoorR", Vector3(0.42, 0.9, 0.04), Vector3(0.22, 0.1, 0.29), Color(0.82, 0.6, 0.4), 0.02)
	box(r, "Handle", Vector3(0.04, 0.16, 0.04), Vector3(-0.05, 0.5, 0.33), Color(0.3, 0.2, 0.15), 0.01)
	box(r, "Handle", Vector3(0.04, 0.16, 0.04), Vector3(0.05, 0.5, 0.33), Color(0.3, 0.2, 0.15), 0.01)
	for i in 3:
		box(r, "Jar", Vector3(0.2, 0.26, 0.2), Vector3(-0.28 + i * 0.28, 1.12, 0.12), Color(0.9, 0.85, 0.7), 0.04)
		box(r, "JarLid", Vector3(0.22, 0.05, 0.22), Vector3(-0.28 + i * 0.28, 1.38, 0.12), Color(0.8, 0.3, 0.3), 0.02)
	box(r, "PastaBox", Vector3(0.24, 0.3, 0.12), Vector3(0.0, 1.4, -0.1), Color(0.98, 0.83, 0.4), 0.03)


static func _garden_bed(r: Node3D, size: Vector2, kind: String) -> void:
	box(r, "Frame", Vector3(size.x, 0.22, size.y), Vector3.ZERO, Color(0.6, 0.42, 0.26), 0.04)
	box(r, "Soil", Vector3(size.x - 0.12, 0.05, size.y - 0.12), Vector3(0, 0.2, 0), Color(0.33, 0.22, 0.16), 0.01)
	var cols := 3
	for i in cols:
		for j in 2:
			var px := (i - 1) * (size.x - 0.3) / 2.0
			var pz := (j - 0.5) * (size.y - 0.3)
			match kind:
				"tomato":
					box(r, "Plant", Vector3(0.22, 0.4, 0.22), Vector3(px, 0.22, pz), Color(0.3, 0.65, 0.3), 0.05)
					box(r, "Tomato", Vector3(0.12, 0.12, 0.12), Vector3(px + 0.08, 0.42, pz + 0.08), Color(0.9, 0.2, 0.18), 0.03)
					box(r, "Tomato", Vector3(0.1, 0.1, 0.1), Vector3(px - 0.07, 0.3, pz + 0.1), Color(0.92, 0.25, 0.2), 0.03)
				"carrot":
					box(r, "Tops", Vector3(0.22, 0.28, 0.22), Vector3(px, 0.22, pz), Color(0.35, 0.72, 0.3), 0.05)
					box(r, "Carrot", Vector3(0.07, 0.07, 0.07), Vector3(px, 0.25, pz), Color(0.98, 0.55, 0.15), 0.02)
				_:
					box(r, "Leaf", Vector3(0.26, 0.3, 0.26), Vector3(px, 0.22, pz), Color(0.35, 0.78, 0.4), 0.07)


# --- brick building -----------------------------------------------------------------

static func _build_table(r: Node3D) -> void:
	var wood := Color(0.78, 0.55, 0.35)
	box(r, "Top", Vector3(1.5, 0.06, 1.5), Vector3(0, 0.66, 0), wood, 0.03)
	for x in [-0.65, 0.65]:
		for z in [-0.65, 0.65]:
			box(r, "Leg", Vector3(0.08, 0.66, 0.08), Vector3(x, 0.0, z), Color(0.6, 0.42, 0.27), 0.02)
	# The base plate: a flat green board with a grid of studs (6 x 6).
	var plate := BrickBlueprints.PLATE_STUDS * BrickBlueprints.STUD
	box(r, "BasePlate", Vector3(plate + 0.1, 0.06, plate + 0.1), Vector3(0, 0.72, 0), Color(0.3, 0.66, 0.42), 0.02)
	var stud_mat := mat(Color(0.34, 0.72, 0.46))
	var stud_mesh := CylinderMesh.new()
	stud_mesh.top_radius = Brick3D.STUD_RADIUS
	stud_mesh.bottom_radius = Brick3D.STUD_RADIUS
	stud_mesh.height = 0.02
	stud_mesh.radial_segments = 8
	var half := BrickBlueprints.PLATE_STUDS * 0.5
	for ix in BrickBlueprints.PLATE_STUDS:
		for iz in BrickBlueprints.PLATE_STUDS:
			var stud := MeshInstance3D.new()
			stud.mesh = stud_mesh
			stud.material_override = stud_mat
			stud.position = Vector3((ix + 0.5 - half) * BrickBlueprints.STUD, 0.78 + 0.01, (iz + 0.5 - half) * BrickBlueprints.STUD)
			stud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			r.add_child(stud)


static func _brick_box(r: Node3D) -> void:
	box(r, "Crate", Vector3(0.8, 0.34, 0.6), Vector3.ZERO, Color(0.9, 0.62, 0.35), 0.05)
	box(r, "Rim", Vector3(0.86, 0.06, 0.66), Vector3(0, 0.34, 0), Color(0.8, 0.52, 0.28), 0.03)
	var colors := [Color(0.93, 0.32, 0.3), Color(0.27, 0.52, 0.92), Color(0.98, 0.8, 0.25), Color(0.35, 0.78, 0.45)]
	for i in 4:
		var brick := Brick3D.make(2 if i % 2 == 0 else 1, 1, colors[i])
		brick.position = Vector3(-0.22 + i * 0.15, 0.4, (i % 2 - 0.5) * 0.2)
		brick.rotation.y = 0.3 * (i - 1.5)
		r.add_child(brick)


# --- heist: people, bank and street ------------------------------------------------------

## A grown-up with the same pivots as the husband (LegL / LegR / ArmL / ArmR / Head), a cap and a toy-like gun in the right hand.
static func _armed_person(r: Node3D, shirt: Color, pants: Color, cap: Color, is_cop: bool, with_gun: bool = true) -> void:
	for side in [-1.0, 1.0]:
		var leg := pivot(r, "LegL" if side < 0.0 else "LegR", Vector3(side * 0.12, 0.8, 0.0))
		box(leg, "Leg", Vector3(0.18, 0.68, 0.2), Vector3(0, -0.8 + 0.12, 0), pants)
		box(leg, "Boot", Vector3(0.2, 0.12, 0.34), Vector3(0, -0.8, 0.06), Color(0.1, 0.1, 0.12), 0.05)
		var arm := pivot(r, "ArmL" if side < 0.0 else "ArmR", Vector3(side * 0.34, 1.38, 0.0))
		box(arm, "Sleeve", Vector3(0.16, 0.5, 0.18), Vector3(0, -0.5, 0), shirt)
		ball(arm, "Hand", 0.075, Vector3(0, -0.56, 0), SKIN, Vector3(0.9, 1.1, 0.95))
	box(r, "Torso", Vector3(0.54, 0.6, 0.3), Vector3(0, 0.8, 0), shirt, 0.11)
	box(r, "Vest", Vector3(0.46, 0.42, 0.06), Vector3(0, 0.94, 0.14), shirt.darkened(0.35), 0.03)
	box(r, "Belt", Vector3(0.56, 0.07, 0.32), Vector3(0, 0.82, 0), Color(0.12, 0.1, 0.1), 0.02)
	if is_cop:
		box(r, "Badge", Vector3(0.09, 0.09, 0.02), Vector3(0.14, 1.2, 0.16), Color(0.98, 0.84, 0.3), 0.02)
	var head := pivot(r, "Head", Vector3(0, 1.42, 0))
	ball(head, "Skull", 0.19, Vector3(0, 0.17, 0), SKIN, Vector3(0.98, 0.96, 0.92))
	ball(head, "Cap", 0.2, Vector3(0, 0.26, -0.01), cap, Vector3(1.02, 0.62, 0.98))
	box(head, "Visor", Vector3(0.34, 0.035, 0.17), Vector3(0, 0.27, 0.19), cap.darkened(0.15), 0.015)
	_face(head, 0.185, 0.18, 0.16, Color(0.6, 0.2, 0.2))
	if with_gun:
		attach_gun(r)


## The Meshy model of a weapon (assets/models/Weapon_<id>.glb: barrel to +Z, origin at the grip, real size),
## or null when the file is missing (callers then fall back to the box gun).
static func weapon_model(weapon: StringName) -> Node3D:
	var path := "res://assets/models/Weapon_%s.glb" % weapon
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var model := packed.instantiate() as Node3D
	if model != null:
		model.name = "Model"
	return model


## Barrel-tip distance from the grip per weapon (the GLB bounds: barrel along +Z).
const MUZZLE_LENGTH := {&"pistol": 0.32, &"smg": 0.38, &"shotgun": 0.64, &"rifle": 0.76}


## Marks where bullets leave the gun, so GunController can spawn them at the muzzle.
static func _add_muzzle(gun: Node3D, _weapon: StringName, offset: Vector3) -> void:
	var muzzle := Marker3D.new()
	muzzle.name = "Muzzle"
	muzzle.position = offset
	gun.add_child(muzzle)


## A chunky cartoon gun in the right hand (ArmR pivot). Replaces the gun it already holds.
static func attach_gun(model: Node3D, weapon: StringName = &"pistol") -> void:
	var arm := model.find_child("ArmR", true, false) as Node3D
	if arm == null:
		# Rigged Meshy character: hang the gun on the right-hand bone. The GunAim
		# clip (husband) raises the arm to aim; other rigged characters swing it.
		var skeleton := model.find_child("Skeleton3D", true, false) as Skeleton3D
		if skeleton == null:
			return
		var bone := -1
		for i in skeleton.get_bone_count():
			var bone_name := skeleton.get_bone_name(i).to_lower()
			if bone_name.contains("righthand") and not bone_name.contains("finger") \
					and not bone_name.contains("thumb") and not bone_name.contains("index") \
					and not bone_name.contains("middle") and not bone_name.contains("ring") \
					and not bone_name.contains("pinky"):
				bone = i
				break
		if bone < 0:
			return
		var attach := skeleton.find_child("GunAttach", false, false) as BoneAttachment3D
		if attach == null:
			attach = BoneAttachment3D.new()
			attach.name = "GunAttach"
			skeleton.add_child(attach)
			attach.bone_idx = bone
		var old_bone_gun := attach.find_child("Gun", false, false)
		if old_bone_gun != null:
			old_bone_gun.queue_free()
			old_bone_gun.name = "GunOld"
		var bone_gun := Node3D.new()
		bone_gun.name = "Gun"
		attach.add_child(bone_gun)
		var bone_held := weapon_model(weapon)
		# One-hand hold: the GunAim clip's left arm hangs at the side, and the
		# gun is turned in the right hand so the barrel points forward from
		# the fist (unrotated, the hand bone aimed it at the sky).
		var gun_scale := 1.35 if weapon == &"pistol" else 1.3
		bone_gun.scale = Vector3.ONE * gun_scale
		bone_gun.rotation.x = -PI * 0.5
		bone_gun.position = Vector3(0, 0.02, 0.0) # grip inside the fist
		if bone_held != null:
			bone_gun.add_child(bone_held)
		# Grip at the origin, barrel along +Z; after the -90 degree turn the
		# bore sits ~0.12 above the grip along local -Y.
		_add_muzzle(bone_gun, weapon, Vector3(0, -0.12, MUZZLE_LENGTH.get(weapon, 0.32)))
		return
	var old := arm.find_child("Gun", false, false)
	if old != null:
		old.queue_free()
		old.name = "GunOld"
	var gun := Node3D.new()
	gun.name = "Gun"
	arm.add_child(gun)
	var held := weapon_model(weapon)
	if held != null:
		# The model's origin is the grip and its barrel points to +Z. The arm points along its own -Y and is raised
		# forward when aiming (rotation.x = -1.45), so turn the gun by 90 degrees: the barrel then follows the arm.
		held.rotation.x = PI * 0.5
		held.position = Vector3(0, -0.62, 0)
		gun.add_child(held)
		# The 90-degree turn maps the barrel (+Z) onto the arm's -Y and the bore height onto +Z.
		_add_muzzle(gun, weapon, Vector3(0, -0.62 - MUZZLE_LENGTH.get(weapon, 0.32), 0.12))
		return
	var dark := Color(0.2, 0.2, 0.25)
	var wood := Color(0.45, 0.28, 0.16)
	match weapon:
		&"shotgun":
			box(gun, "Barrel", Vector3(0.09, 0.1, 0.62), Vector3(0, -0.7, 0.3), dark, 0.02)
			box(gun, "Pump", Vector3(0.12, 0.12, 0.2), Vector3(0, -0.74, 0.3), wood, 0.03)
			box(gun, "Stock", Vector3(0.09, 0.14, 0.24), Vector3(0, -0.72, -0.08), wood, 0.03)
		&"smg":
			box(gun, "Body", Vector3(0.1, 0.14, 0.4), Vector3(0, -0.72, 0.2), dark, 0.025)
			box(gun, "Mag", Vector3(0.07, 0.24, 0.08), Vector3(0, -0.94, 0.2), Color(0.3, 0.3, 0.36), 0.015)
			box(gun, "Grip", Vector3(0.07, 0.16, 0.08), Vector3(0, -0.84, 0.05), wood, 0.02)
		&"rifle":
			box(gun, "Barrel", Vector3(0.07, 0.09, 0.7), Vector3(0, -0.7, 0.34), dark, 0.02)
			box(gun, "Scope", Vector3(0.06, 0.07, 0.22), Vector3(0, -0.62, 0.28), Color(0.25, 0.4, 0.5), 0.02)
			box(gun, "Stock", Vector3(0.1, 0.16, 0.28), Vector3(0, -0.72, -0.1), wood, 0.03)
		_:
			box(gun, "Barrel", Vector3(0.08, 0.1, 0.34), Vector3(0, -0.7, 0.17), dark, 0.02)
			box(gun, "Grip", Vector3(0.07, 0.16, 0.08), Vector3(0, -0.82, 0.05), wood, 0.02)
	_add_muzzle(gun, weapon, Vector3(0, -0.7, MUZZLE_LENGTH.get(weapon, 0.32)))


static func _vault_door(r: Node3D) -> void:
	box(r, "Frame", Vector3(0.5, 2.2, 3.0), Vector3.ZERO, Color(0.45, 0.48, 0.55), 0.06)
	box(r, "Disc", Vector3(0.12, 1.7, 1.7), Vector3(0.3, 0.25, 0), Color(0.7, 0.73, 0.8), 0.08)
	box(r, "Wheel", Vector3(0.1, 0.5, 0.1), Vector3(0.38, 0.9, 0), Color(0.95, 0.8, 0.3), 0.03)
	box(r, "WheelB", Vector3(0.1, 0.1, 0.5), Vector3(0.38, 1.1, 0), Color(0.95, 0.8, 0.3), 0.03)
	box(r, "Lock", Vector3(0.1, 0.22, 0.22), Vector3(0.38, 0.55, 0.55), Color(0.9, 0.3, 0.3), 0.03, 1.2)


static func _cash_register(r: Node3D) -> void:
	_counter(r)
	box(r, "Register", Vector3(0.45, 0.22, 0.4), Vector3(0, 0.91, -0.05), Color(0.35, 0.4, 0.45), 0.04)
	box(r, "Screen", Vector3(0.3, 0.16, 0.04), Vector3(0, 1.1, -0.15), Color(0.5, 0.9, 0.7), 0.01, 0.6)
	box(r, "Drawer", Vector3(0.4, 0.06, 0.12), Vector3(0, 0.88, 0.2), Color(0.8, 0.82, 0.86), 0.02)


static func _money_pile(r: Node3D) -> void:
	for i in 3:
		box(r, "Stack", Vector3(0.5, 0.18, 0.28), Vector3(0, i * 0.18, 0), Color(0.45, 0.78, 0.5), 0.03)
		box(r, "Band", Vector3(0.1, 0.19, 0.29), Vector3(0, i * 0.18, 0), Color(0.95, 0.9, 0.7), 0.01)
	box(r, "Gold", Vector3(0.3, 0.12, 0.16), Vector3(0.0, 0.54, 0.0), Color(0.98, 0.8, 0.25), 0.03, 0.4)
	box(r, "Bag", Vector3(0.26, 0.3, 0.26), Vector3(0.36, 0.0, 0.2), Color(0.35, 0.3, 0.25), 0.07)


static func _van(r: Node3D) -> void:
	box(r, "Body", Vector3(1.4, 0.9, 2.8), Vector3(0, 0.28, 0), Color(0.3, 0.33, 0.4), 0.1)
	box(r, "Cab", Vector3(1.3, 0.5, 0.9), Vector3(0, 1.0, 0.8), Color(0.4, 0.44, 0.52), 0.08)
	box(r, "Windshield", Vector3(1.2, 0.34, 0.04), Vector3(0, 1.05, 1.27), Color(0.55, 0.78, 0.92), 0.01, 0.2)
	box(r, "Stripe", Vector3(1.44, 0.1, 2.84), Vector3(0, 0.62, 0), Color(0.95, 0.75, 0.2), 0.02)
	for x in [-0.7, 0.7]:
		for z in [-0.9, 0.9]:
			box(r, "Wheel", Vector3(0.16, 0.5, 0.5), Vector3(x, 0.0, z), Color(0.1, 0.1, 0.12), 0.06)


static func _crate(r: Node3D) -> void:
	box(r, "Crate", Vector3(0.9, 0.95, 0.9), Vector3.ZERO, Color(0.72, 0.52, 0.32), 0.05)
	box(r, "BandA", Vector3(0.94, 0.08, 0.94), Vector3(0, 0.2, 0), Color(0.5, 0.35, 0.22), 0.02)
	box(r, "BandB", Vector3(0.94, 0.08, 0.94), Vector3(0, 0.7, 0), Color(0.5, 0.35, 0.22), 0.02)


static func _bench(r: Node3D) -> void:
	box(r, "Seat", Vector3(1.9, 0.1, 0.6), Vector3(0, 0.4, 0), Color(0.55, 0.35, 0.25), 0.03)
	box(r, "Back", Vector3(1.9, 0.5, 0.08), Vector3(0, 0.5, -0.26), Color(0.5, 0.32, 0.22), 0.03)
	for x in [-0.8, 0.8]:
		box(r, "Leg", Vector3(0.1, 0.4, 0.5), Vector3(x, 0.0, 0), Color(0.3, 0.3, 0.35), 0.02)


# --- gun shop -----------------------------------------------------------------------------------

static func _weapon_rack(r: Node3D) -> void:
	box(r, "Board", Vector3(1.6, 1.1, 0.12), Vector3(0, 0.45, -0.22), Color(0.5, 0.33, 0.22), 0.04)
	box(r, "Shelf", Vector3(1.6, 0.06, 0.4), Vector3(0, 0.45, -0.05), Color(0.62, 0.42, 0.28), 0.02)
	for i in 3:
		box(r, "Peg", Vector3(0.05, 0.1, 0.1), Vector3(-0.5 + i * 0.5, 1.05, -0.12), Color(0.85, 0.85, 0.9), 0.015)
	# a decorative gun lying on the shelf
	box(r, "Gun", Vector3(1.0, 0.1, 0.12), Vector3(0, 0.51, 0.0), Color(0.22, 0.22, 0.28), 0.03)
	box(r, "Grip", Vector3(0.14, 0.1, 0.1), Vector3(0.55, 0.51, 0.0), Color(0.45, 0.28, 0.16), 0.03)


static func _vest_stand(r: Node3D) -> void:
	box(r, "Pole", Vector3(0.08, 1.3, 0.08), Vector3.ZERO, Color(0.4, 0.4, 0.45), 0.02)
	box(r, "Base", Vector3(0.6, 0.06, 0.5), Vector3.ZERO, Color(0.3, 0.3, 0.35), 0.02)
	box(r, "Vest", Vector3(0.6, 0.62, 0.3), Vector3(0, 0.9, 0), Color(0.31, 0.43, 0.67), 0.07)
	box(r, "Strap", Vector3(0.08, 0.64, 0.32), Vector3(0, 0.9, 0), Color(0.4, 0.54, 0.8), 0.02)


static func _gift_stand(r: Node3D) -> void:
	box(r, "Plinth", Vector3(1.34, 0.1, 1.34), Vector3.ZERO, Color(0.55, 0.35, 0.45), 0.04)
	box(r, "Base", Vector3(1.2, 0.72, 1.2), Vector3(0, 0.1, 0), Color(0.96, 0.9, 0.92), 0.06)
	box(r, "FrontPanel", Vector3(0.9, 0.44, 0.05), Vector3(0, 0.24, 0.6), Color(0.9, 0.62, 0.72), 0.02)
	box(r, "Trim", Vector3(1.3, 0.08, 1.3), Vector3(0, 0.82, 0), Color(0.95, 0.76, 0.3), 0.03, 0.25)
	box(r, "Glass", Vector3(1.0, 0.42, 1.0), Vector3(0, 0.9, 0), Color(0.78, 0.92, 0.98), 0.05, 0.35)
	box(r, "Cushion", Vector3(0.72, 0.09, 0.72), Vector3(0, 0.9, 0), Color(0.78, 0.18, 0.36), 0.04)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			ball(r, "CornerBall", 0.055, Vector3(sx * 0.6, 0.94, sz * 0.6), Color(0.98, 0.82, 0.35), Vector3.ONE, 0.4)


# --- cars (nose towards +Z) and the garage ------------------------------------------------------------

static func _car_variant(r: Node3D, model_name: String) -> void:
	var wheel := Color(0.1, 0.1, 0.12)
	var glass := Color(0.6, 0.8, 0.92)
	match model_name:
		"Car_starter":
			box(r, "Body", Vector3(0.95, 0.4, 1.9), Vector3(0, 0.2, 0), Color(0.62, 0.42, 0.3), 0.07)
			box(r, "Cabin", Vector3(0.8, 0.34, 0.9), Vector3(0, 0.6, -0.15), Color(0.7, 0.5, 0.36), 0.07)
			box(r, "Window", Vector3(0.82, 0.22, 0.7), Vector3(0, 0.66, -0.15), glass, 0.04, 0.15)
			box(r, "Door", Vector3(0.96, 0.3, 0.5), Vector3(0, 0.25, 0.05), Color(0.45, 0.55, 0.62), 0.04) # a door from another car
			box(r, "Rust", Vector3(0.5, 0.05, 0.4), Vector3(0.15, 0.6, 0.6), Color(0.45, 0.25, 0.15), 0.02)
			box(r, "Bumper", Vector3(0.9, 0.12, 0.1), Vector3(0, 0.12, 0.98), Color(0.5, 0.5, 0.52), 0.03)
			_wheels(r, 0.42, 0.62, wheel)
		"Car_sedan":
			box(r, "Body", Vector3(1.0, 0.42, 2.1), Vector3(0, 0.2, 0), Color(0.3, 0.5, 0.88), 0.08)
			box(r, "Cabin", Vector3(0.88, 0.38, 1.1), Vector3(0, 0.6, -0.1), Color(0.34, 0.55, 0.92), 0.08)
			box(r, "Window", Vector3(0.9, 0.24, 0.95), Vector3(0, 0.66, -0.1), glass, 0.04, 0.15)
			box(r, "Light", Vector3(0.7, 0.08, 0.04), Vector3(0, 0.38, 1.06), Color(1.0, 0.95, 0.7), 0.01, 0.8)
			_wheels(r, 0.44, 0.7, wheel)
		"Car_sports":
			box(r, "Body", Vector3(1.05, 0.34, 2.25), Vector3(0, 0.18, 0), Color(0.92, 0.2, 0.22), 0.1)
			box(r, "Cabin", Vector3(0.82, 0.28, 0.85), Vector3(0, 0.5, -0.1), Color(0.18, 0.2, 0.26), 0.08)
			box(r, "Stripe", Vector3(0.18, 0.04, 2.2), Vector3(0, 0.37, 0.0), Color(0.97, 0.97, 0.97), 0.01)
			box(r, "Spoiler", Vector3(1.0, 0.06, 0.2), Vector3(0, 0.58, -1.05), Color(0.15, 0.15, 0.18), 0.02)
			box(r, "SpoilerLegL", Vector3(0.05, 0.14, 0.08), Vector3(-0.35, 0.4, -1.05), Color(0.15, 0.15, 0.18), 0.01)
			box(r, "SpoilerLegR", Vector3(0.05, 0.14, 0.08), Vector3(0.35, 0.4, -1.05), Color(0.15, 0.15, 0.18), 0.01)
			box(r, "Light", Vector3(0.7, 0.06, 0.04), Vector3(0, 0.3, 1.14), Color(1.0, 0.95, 0.7), 0.01, 0.9)
			_wheels(r, 0.46, 0.75, wheel)
		_:
			box(r, "Body", Vector3(1.1, 0.3, 2.4), Vector3(0, 0.16, 0), Color(0.98, 0.82, 0.15), 0.12)
			box(r, "Cabin", Vector3(0.78, 0.24, 0.8), Vector3(0, 0.44, -0.15), Color(0.15, 0.17, 0.22), 0.1)
			box(r, "Wing", Vector3(1.15, 0.05, 0.28), Vector3(0, 0.62, -1.1), Color(0.12, 0.12, 0.15), 0.02)
			box(r, "WingLegL", Vector3(0.05, 0.2, 0.08), Vector3(-0.4, 0.4, -1.1), Color(0.12, 0.12, 0.15), 0.01)
			box(r, "WingLegR", Vector3(0.05, 0.2, 0.08), Vector3(0.4, 0.4, -1.1), Color(0.12, 0.12, 0.15), 0.01)
			box(r, "Glow", Vector3(0.9, 0.04, 0.04), Vector3(0, 0.3, 1.2), Color(0.4, 0.9, 1.0), 0.01, 2.0)
			box(r, "GlowRear", Vector3(0.9, 0.04, 0.04), Vector3(0, 0.3, -1.2), Color(1.0, 0.3, 0.3), 0.01, 2.0)
			_wheels(r, 0.48, 0.8, wheel)


## Ordinary traffic in the city (3 shapes, any body colour): 0 = small hatchback, 1 = sedan, 2 = van. Front = +Z, like the other cars.
## A file res://assets/models/Car_traffic_<kind>.glb would replace it (see Traffic.gd).
static func traffic_car(kind: int, color: Color) -> Node3D:
	var r := Node3D.new()
	r.name = "Car_traffic_%d" % kind
	var glass := Color(0.6, 0.8, 0.92)
	var dark := Color(0.1, 0.1, 0.12)
	match kind:
		0:
			box(r, "Body", Vector3(0.96, 0.4, 1.8), Vector3(0, 0.2, 0), color, 0.07)
			box(r, "Cabin", Vector3(0.84, 0.36, 1.05), Vector3(0, 0.6, -0.15), color.lightened(0.08), 0.07)
			box(r, "Window", Vector3(0.86, 0.22, 0.9), Vector3(0, 0.66, -0.15), glass, 0.04, 0.15)
			box(r, "Light", Vector3(0.6, 0.07, 0.04), Vector3(0, 0.36, 0.92), Color(1.0, 0.95, 0.7), 0.01, 0.7)
			_wheels(r, 0.42, 0.6, dark)
		1:
			box(r, "Body", Vector3(1.0, 0.42, 2.1), Vector3(0, 0.2, 0), color, 0.08)
			box(r, "Cabin", Vector3(0.88, 0.38, 1.1), Vector3(0, 0.6, -0.1), color.lightened(0.08), 0.08)
			box(r, "Window", Vector3(0.9, 0.24, 0.95), Vector3(0, 0.66, -0.1), glass, 0.04, 0.15)
			box(r, "Light", Vector3(0.7, 0.08, 0.04), Vector3(0, 0.38, 1.06), Color(1.0, 0.95, 0.7), 0.01, 0.7)
			_wheels(r, 0.44, 0.7, dark)
		_:
			box(r, "Body", Vector3(1.1, 0.7, 2.4), Vector3(0, 0.18, 0), color, 0.08)
			box(r, "Windscreen", Vector3(0.92, 0.28, 0.06), Vector3(0, 0.62, 0.88), glass, 0.03, 0.15)
			box(r, "Stripe", Vector3(1.12, 0.1, 2.0), Vector3(0, 0.45, -0.1), color.darkened(0.25), 0.02)
			box(r, "Light", Vector3(0.8, 0.08, 0.04), Vector3(0, 0.38, 1.2), Color(1.0, 0.95, 0.7), 0.01, 0.7)
			_wheels(r, 0.48, 0.75, dark)
	return r


static func _wheels(r: Node3D, x: float, z: float, color: Color) -> void:
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var mi := MeshInstance3D.new()
			mi.name = "Wheel"
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.17
			cyl.bottom_radius = 0.17
			cyl.height = 0.15
			cyl.radial_segments = 24
			mi.mesh = cyl
			mi.material_override = mat(color)
			mi.position = Vector3(sx * x, 0.17, sz * z)
			mi.rotation_degrees = Vector3(0, 0, 90)
			r.add_child(mi)
			ball(r, "Hubcap", 0.07, Vector3(sx * (x + 0.06), 0.17, sz * z), Color(0.82, 0.84, 0.88), Vector3(0.45, 1, 1))


static func _upgrade_bench(r: Node3D) -> void:
	box(r, "Bench", Vector3(1.3, 0.8, 0.7), Vector3.ZERO, Color(0.45, 0.48, 0.55), 0.05)
	box(r, "Top", Vector3(1.4, 0.07, 0.8), Vector3(0, 0.8, 0), Color(0.7, 0.55, 0.35), 0.03)
	box(r, "Part", Vector3(0.4, 0.3, 0.3), Vector3(-0.25, 0.87, 0), Color(0.75, 0.78, 0.85), 0.05)
	box(r, "Wrench", Vector3(0.5, 0.05, 0.1), Vector3(0.3, 0.87, 0.1), Color(0.85, 0.3, 0.25), 0.02)


static func _tool_chest(r: Node3D) -> void:
	box(r, "Chest", Vector3(1.0, 1.0, 0.6), Vector3.ZERO, Color(0.85, 0.25, 0.2), 0.06)
	for i in 3:
		box(r, "Drawer", Vector3(0.9, 0.2, 0.04), Vector3(0, 0.12 + i * 0.3, 0.31), Color(0.7, 0.18, 0.15), 0.02)
		box(r, "Handle", Vector3(0.3, 0.04, 0.05), Vector3(0, 0.2 + i * 0.3, 0.34), Color(0.85, 0.85, 0.88), 0.01)
	box(r, "Lid", Vector3(1.04, 0.08, 0.64), Vector3(0, 1.0, 0), Color(0.6, 0.15, 0.12), 0.03)


static func _podium(r: Node3D) -> void:
	box(r, "Base", Vector3(2.0, 0.25, 2.8), Vector3.ZERO, Color(0.92, 0.94, 0.98), 0.06)
	box(r, "Rim", Vector3(2.08, 0.06, 2.88), Vector3(0, 0.2, 0), Color(0.35, 0.5, 0.8), 0.02)


# --- casino, agency, broker -----------------------------------------------------------------------

static func _slot_machine(r: Node3D) -> void:
	box(r, "Body", Vector3(0.9, 1.7, 0.7), Vector3.ZERO, Color(0.85, 0.2, 0.3), 0.08)
	box(r, "Screen", Vector3(0.64, 0.4, 0.04), Vector3(0, 1.05, 0.36), Color(1.0, 0.97, 0.88), 0.01, 0.8)
	for i in 3:
		box(r, "Reel", Vector3(0.16, 0.26, 0.05), Vector3(-0.2 + i * 0.2, 1.12, 0.38), Color(0.9, 0.2, 0.25), 0.02, 0.5)
	box(r, "Tray", Vector3(0.5, 0.1, 0.2), Vector3(0, 0.5, 0.4), Color(0.95, 0.8, 0.25), 0.03, 0.4)
	box(r, "Crown", Vector3(0.9, 0.18, 0.7), Vector3(0, 1.7, 0), Color(0.98, 0.82, 0.25), 0.05, 1.0)
	box(r, "Lever", Vector3(0.06, 0.4, 0.06), Vector3(0.5, 0.9, 0), Color(0.8, 0.8, 0.85), 0.02)
	box(r, "Knob", Vector3(0.14, 0.14, 0.14), Vector3(0.5, 1.3, 0), Color(0.95, 0.25, 0.25), 0.05)


static func _roulette(r: Node3D) -> void:
	box(r, "Table", Vector3(2.0, 0.9, 1.2), Vector3.ZERO, Color(0.25, 0.15, 0.1), 0.06)
	box(r, "Felt", Vector3(1.9, 0.06, 1.1), Vector3(0, 0.9, 0), Color(0.1, 0.5, 0.3), 0.02)
	box(r, "Wheel", Vector3(0.7, 0.1, 0.7), Vector3(-0.5, 0.96, 0), Color(0.2, 0.15, 0.12), 0.05)
	box(r, "WheelTop", Vector3(0.4, 0.06, 0.4), Vector3(-0.5, 1.06, 0), Color(0.9, 0.2, 0.25), 0.03)
	for i in 3:
		box(r, "Chip", Vector3(0.14, 0.06, 0.14), Vector3(0.3 + i * 0.22, 0.96, 0.1), [Color(0.95, 0.9, 0.3), Color(0.9, 0.25, 0.3), Color(0.3, 0.5, 0.95)][i], 0.03)


static func _server_rack(r: Node3D) -> void:
	box(r, "Rack", Vector3(0.9, 2.0, 0.8), Vector3.ZERO, Color(0.16, 0.18, 0.24), 0.06)
	for i in 5:
		box(r, "Unit", Vector3(0.78, 0.28, 0.04), Vector3(0, 0.15 + i * 0.36, 0.41), Color(0.28, 0.3, 0.38), 0.01)
		box(r, "Light", Vector3(0.06, 0.06, 0.03), Vector3(0.28, 0.25 + i * 0.36, 0.44), Color(0.3, 1.0, 0.5) if i % 2 == 0 else Color(0.4, 0.7, 1.0), 0.01, 2.0)
		box(r, "Light", Vector3(0.06, 0.06, 0.03), Vector3(0.18, 0.25 + i * 0.36, 0.44), Color(1.0, 0.8, 0.3), 0.01, 1.5)


## The husband in the colours of a bought outfit (Outfits.gd): shirt on torso and sleeves, trousers on the legs.
static func _recolor_outfit(r: Node3D, outfit_id: StringName) -> void:
	var o := Outfits.get_outfit(outfit_id)
	for node in r.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.name.begins_with("Torso") or mi.name.begins_with("Sleeve"):
			mi.material_override = mat(o["shirt"])
		elif mi.name.begins_with("Leg"):
			mi.material_override = mat(o["pants"])
	if outfit_id == &"suit":
		box(r, "Tie", Vector3(0.08, 0.34, 0.03), Vector3(0, 0.95, 0.155), Color(0.8, 0.15, 0.2), 0.01)
	elif outfit_id == &"hoodie":
		box(r.find_child("Head", true, false), "Hood", Vector3(0.44, 0.16, 0.4), Vector3(0, 0.27, -0.02), Color(0.12, 0.12, 0.15), 0.06)
		box(r.find_child("Head", true, false), "HoodBack", Vector3(0.42, 0.4, 0.1), Vector3(0, -0.1, -0.2), Color(0.12, 0.12, 0.15), 0.05)


static func _alarm_box(r: Node3D) -> void:
	box(r, "Box", Vector3(0.3, 0.4, 0.14), Vector3(0, 1.2, 0), Color(0.85, 0.2, 0.2), 0.03)
	box(r, "Light", Vector3(0.12, 0.08, 0.16), Vector3(0, 1.66, 0), Color(1.0, 0.8, 0.2), 0.02, 2.5)


static func _camera_prop(r: Node3D) -> void:
	box(r, "Pole", Vector3(0.1, 1.9, 0.1), Vector3.ZERO, Color(0.35, 0.37, 0.42), 0.02)
	box(r, "Cam", Vector3(0.25, 0.2, 0.45), Vector3(0, 1.9, 0.1), Color(0.2, 0.2, 0.25), 0.04)
	box(r, "Lens", Vector3(0.1, 0.1, 0.05), Vector3(0, 1.95, 0.35), Color(0.9, 0.2, 0.2), 0.01, 2.0)


static func _spray_rack(r: Node3D) -> void:
	box(r, "Shelf", Vector3(1.2, 0.9, 0.5), Vector3.ZERO, Color(0.4, 0.42, 0.48), 0.05)
	for i in 3:
		box(r, "Can", Vector3(0.18, 0.4, 0.18), Vector3(-0.4 + i * 0.4, 0.9, 0.0), Color(0.35, 0.36, 0.42), 0.04)
		box(r, "Cap", Vector3(0.12, 0.1, 0.12), Vector3(-0.4 + i * 0.4, 1.3, 0.0), Color(0.9, 0.5, 0.15), 0.02)


static func _wash_stand(r: Node3D) -> void:
	box(r, "Base", Vector3(1.2, 0.2, 0.8), Vector3.ZERO, Color(0.35, 0.55, 0.8), 0.05)
	box(r, "Pole", Vector3(0.12, 1.5, 0.12), Vector3(0.4, 0.2, 0.0), Color(0.6, 0.62, 0.68), 0.02)
	box(r, "Nozzle", Vector3(0.5, 0.12, 0.12), Vector3(0.15, 1.6, 0.0), Color(0.6, 0.62, 0.68), 0.02)
	box(r, "Bucket", Vector3(0.4, 0.4, 0.4), Vector3(-0.3, 0.2, 0.0), Color(0.2, 0.5, 0.9), 0.06)


static func _riot_truck(r: Node3D) -> void:
	box(r, "Body", Vector3(1.3, 0.8, 3.0), Vector3(0, 0.25, 0), Color(0.3, 0.38, 0.6), 0.1)
	box(r, "Cab", Vector3(1.2, 0.6, 1.0), Vector3(0, 0.8, 0.9), Color(0.2, 0.25, 0.4), 0.08)
	box(r, "Window", Vector3(1.22, 0.3, 0.7), Vector3(0, 0.95, 1.0), Color(0.6, 0.8, 0.92), 0.04, 0.15)
	box(r, "Tank", Vector3(1.0, 0.7, 1.5), Vector3(0, 1.0, -0.8), Color(0.75, 0.78, 0.85), 0.2)
	box(r, "Cannon", Vector3(0.18, 0.18, 0.9), Vector3(0, 1.45, 0.1), Color(0.2, 0.2, 0.25), 0.03)
	box(r, "LightRed", Vector3(0.3, 0.1, 0.18), Vector3(-0.3, 1.45, 1.0), Color(1.0, 0.15, 0.15), 0.02, 3.0)
	box(r, "LightBlue", Vector3(0.3, 0.1, 0.18), Vector3(0.3, 1.45, 1.0), Color(0.2, 0.4, 1.0), 0.02, 3.0)
	_wheels(r, 0.55, 1.1, Color(0.1, 0.1, 0.12))


static func _tank(r: Node3D) -> void:
	box(r, "Hull", Vector3(1.6, 0.6, 3.0), Vector3(0, 0.3, 0), Color(0.38, 0.45, 0.3), 0.12)
	box(r, "TrackL", Vector3(0.4, 0.5, 3.2), Vector3(-0.85, 0.0, 0), Color(0.15, 0.17, 0.12), 0.1)
	box(r, "TrackR", Vector3(0.4, 0.5, 3.2), Vector3(0.85, 0.0, 0), Color(0.15, 0.17, 0.12), 0.1)
	box(r, "Turret", Vector3(1.1, 0.5, 1.3), Vector3(0, 0.9, -0.1), Color(0.42, 0.5, 0.33), 0.15)
	box(r, "Barrel", Vector3(0.16, 0.16, 1.8), Vector3(0, 1.05, 1.0), Color(0.25, 0.3, 0.2), 0.03)


static func _heli(r: Node3D, police := false) -> void:
	box(r, "Body", Vector3(1.0, 0.8, 2.2), Vector3(0, 0.3, 0), Color(0.15, 0.17, 0.22) if not police else Color(0.2, 0.25, 0.5), 0.2)
	if police:
		box(r, "Spot", Vector3(0.3, 0.2, 0.3), Vector3(0, 0.0, 0.5), Color(1.0, 1.0, 0.8), 0.04, 3.0)
	box(r, "Glass", Vector3(0.9, 0.5, 0.8), Vector3(0, 0.6, 0.7), Color(0.6, 0.8, 0.92), 0.1, 0.2)
	box(r, "Tail", Vector3(0.2, 0.25, 1.6), Vector3(0, 0.7, -1.7), Color(0.15, 0.17, 0.22), 0.04)
	box(r, "Skid", Vector3(0.1, 0.1, 2.0), Vector3(-0.5, 0.0, 0.0), Color(0.5, 0.5, 0.55), 0.02)
	box(r, "Skid", Vector3(0.1, 0.1, 2.0), Vector3(0.5, 0.0, 0.0), Color(0.5, 0.5, 0.55), 0.02)
	var rotor := pivot(r, "Rotor", Vector3(0, 1.2, 0.2))
	box(rotor, "BladeA", Vector3(3.6, 0.04, 0.2), Vector3.ZERO, Color(0.1, 0.1, 0.12), 0.01)
	box(rotor, "BladeB", Vector3(0.2, 0.04, 3.6), Vector3.ZERO, Color(0.1, 0.1, 0.12), 0.01)


static func _plant(r: Node3D) -> void:
	box(r, "Pot", Vector3(0.36, 0.34, 0.36), Vector3.ZERO, Color(0.8, 0.45, 0.3), 0.06)
	box(r, "Leaves", Vector3(0.5, 0.5, 0.5), Vector3(0, 0.3, 0), Color(0.3, 0.7, 0.35), 0.2)
	box(r, "LeavesTop", Vector3(0.3, 0.35, 0.3), Vector3(0, 0.7, 0), Color(0.4, 0.8, 0.42), 0.12)


static func _bookshelf(r: Node3D) -> void:
	box(r, "Frame", Vector3(1.3, 1.7, 0.4), Vector3.ZERO, Color(0.55, 0.38, 0.24), 0.04)
	var cols := [Color(0.8, 0.25, 0.25), Color(0.25, 0.5, 0.8), Color(0.9, 0.75, 0.25), Color(0.3, 0.65, 0.4)]
	for shelf in 3:
		for i in 6:
			box(r, "Book", Vector3(0.14, 0.38, 0.28), Vector3(-0.5 + i * 0.2, 0.1 + shelf * 0.52, 0.06), cols[(i + shelf) % 4], 0.01)


static func _safe(r: Node3D) -> void:
	box(r, "Body", Vector3(0.8, 0.9, 0.7), Vector3.ZERO, Color(0.42, 0.45, 0.5), 0.06)
	box(r, "Door", Vector3(0.62, 0.72, 0.04), Vector3(0, 0.09, 0.35), Color(0.55, 0.58, 0.64), 0.02)
	box(r, "Dial", Vector3(0.16, 0.16, 0.05), Vector3(0, 0.37, 0.38), Color(0.95, 0.8, 0.3), 0.03)
	box(r, "Handle", Vector3(0.05, 0.3, 0.05), Vector3(0.2, 0.3, 0.38), Color(0.9, 0.9, 0.95), 0.015)


static func _taxi_car(r: Node3D) -> void:
	box(r, "Body", Vector3(1.0, 0.42, 2.1), Vector3(0, 0.2, 0), Color(0.98, 0.82, 0.15), 0.08)
	box(r, "Cabin", Vector3(0.88, 0.36, 1.1), Vector3(0, 0.6, -0.1), Color(0.98, 0.82, 0.15), 0.08)
	box(r, "Window", Vector3(0.9, 0.22, 0.95), Vector3(0, 0.66, -0.1), Color(0.6, 0.8, 0.92), 0.04, 0.15)
	box(r, "Checker", Vector3(1.02, 0.08, 1.8), Vector3(0, 0.3, 0.0), Color(0.15, 0.15, 0.18), 0.01)
	box(r, "TaxiSign", Vector3(0.4, 0.14, 0.2), Vector3(0, 0.98, -0.1), Color(1.0, 1.0, 0.8), 0.02, 1.5)
	_wheels(r, 0.44, 0.7, Color(0.1, 0.1, 0.12))


static func _police_car(r: Node3D) -> void:
	box(r, "Body", Vector3(1.0, 0.42, 2.1), Vector3(0, 0.2, 0), Color(0.93, 0.95, 0.98), 0.08)
	box(r, "Cabin", Vector3(0.88, 0.36, 1.1), Vector3(0, 0.6, -0.1), Color(0.2, 0.25, 0.4), 0.08)
	box(r, "Window", Vector3(0.9, 0.22, 0.95), Vector3(0, 0.66, -0.1), Color(0.6, 0.8, 0.92), 0.04, 0.15)
	box(r, "Stripe", Vector3(1.02, 0.1, 1.2), Vector3(0, 0.3, 0.3), Color(0.15, 0.25, 0.7), 0.02)
	box(r, "LightBar", Vector3(0.7, 0.08, 0.2), Vector3(0, 0.97, -0.1), Color(0.15, 0.15, 0.2), 0.02)
	box(r, "LightRed", Vector3(0.3, 0.1, 0.18), Vector3(-0.2, 1.02, -0.1), Color(1.0, 0.15, 0.15), 0.02, 3.0)
	box(r, "LightBlue", Vector3(0.3, 0.1, 0.18), Vector3(0.2, 1.02, -0.1), Color(0.2, 0.4, 1.0), 0.02, 3.0)
	_wheels(r, 0.44, 0.7, Color(0.1, 0.1, 0.12))
