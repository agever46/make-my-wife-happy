class_name ModelLoader
extends RefCounted
## Spawns a model by name. If res://assets/models/<name>.glb (or .gltf) exists, that Blender export is used,
## otherwise a built-in placeholder with the same name and size. Drop a file in with the right name and it replaces the placeholder.
## Blender conventions: origin at the bottom-centre of the object on the floor, model front towards +Y in Blender
## (becomes +Z in Godot after glTF export), 1 Blender unit = 1 m, applied scale and rotation.
## Names: Interact_<Thing> for stations, Prop_<Thing> for furniture, Char_<Who> for characters.
## Optional child node names that get animated if they exist: LegL, LegR, ArmL, ArmR (pivot at hip/shoulder), Head, BrowL, BrowR.

const DIR := "res://assets/models/"
## Per-file corrections for models whose export does not follow the conventions above (yaw in degrees, uniform scale).
## Car_starter.glb (Meshy): length along X with the nose at -X, 2.46 m long -> turned to the nose at +Z and scaled to ~1.9 m.
const FIXES := {
	"Car_starter": {"yaw": 90.0, "scale": 0.78},
	# Meshy cars (2026-12-19): length along X, nose at -X, origin at the centre, ~0.96 m long
	# -> turned to nose at +Z, scaled to ~1.92 m and lifted so the wheels sit on the floor.
	"Car_sedan": {"yaw": 90.0, "scale": 2.0, "lift": 0.52},
	"Car_sports": {"yaw": 90.0, "scale": 2.0, "lift": 0.42},
	"Car_police": {"yaw": 90.0, "scale": 2.0, "lift": 0.52},
	"Car_taxi": {"yaw": 90.0, "scale": 2.0, "lift": 0.55},
	# Meshy home furniture (Phase E, 2026-12-20): origin at centre, front +Z,
	# scaled to each HouseLayout cell footprint/height and lifted to the floor.
	"Prop_Couch": {"yaw": 0.0, "scale": 2.55, "lift": 0.520},
	"Prop_CoffeeTable": {"yaw": 0.0, "scale": 1.15, "lift": 0.243},
	"Prop_TV": {"yaw": 0.0, "scale": 1.45, "lift": 0.670},
	"Prop_DiningTable": {"yaw": 0.0, "scale": 1.75, "lift": 0.396},
	"Prop_Chair": {"yaw": 0.0, "scale": 1.0, "lift": 0.476},
	"Prop_Counter": {"yaw": 0.0, "scale": 1.05, "lift": 0.430},
	"Interact_Fridge": {"yaw": 0.0, "scale": 1.85, "lift": 0.881},
	"Interact_Stove": {"yaw": 0.0, "scale": 1.05, "lift": 0.500},
	"Interact_Sink": {"yaw": 0.0, "scale": 1.1, "lift": 0.524},
	"Interact_Pantry": {"yaw": 0.0, "scale": 1.5, "lift": 0.714},
	"Interact_WashingMachine": {"yaw": 0.0, "scale": 1.0, "lift": 0.477},
	"Interact_CoffeeMachine": {"yaw": 0.0, "scale": 1.35, "lift": 0.643},
}


## Model names that reuse another model's file (Meshy characters, 2026-12-20):
## Char_Ped_C shares the pedestrian man's GLB instead of duplicating a 10 MB file.
const ALIASES := {"Char_Ped_C": "Char_Ped_B"}


static func spawn(model_name: String) -> Node3D:
	var file_name: String = ALIASES.get(model_name, model_name)
	for ext in ["glb", "gltf"]:
		var path := "%s%s.%s" % [DIR, file_name, ext]
		if ResourceLoader.exists(path):
			var scene := load(path) as PackedScene
			if scene != null:
				var node := scene.instantiate() as Node3D
				if node != null:
					if FIXES.has(file_name):
						var wrapper := Node3D.new()
						wrapper.add_child(node)
						node.rotation.y = deg_to_rad(float(FIXES[file_name]["yaw"]))
						node.scale = Vector3.ONE * float(FIXES[file_name]["scale"])
						node.position.y = float(FIXES[file_name].get("lift", 0.0))
						node = wrapper
					node.name = model_name
					return node
	return PlaceholderFactory.make(model_name)


## Drive a rigged Meshy character's Walking/Running (or GunAim while aiming) animation from its ground speed (m/s).
## Code placeholder characters have no AnimationPlayer, so this is a no-op for them and
## their LegL/ArmL pivot swinging keeps working as before.
static func drive_animation(model: Node3D, speed: float, aiming: bool = false) -> void:
	if model == null:
		return
	var ap := (model.get_meta("anim_player") if model.has_meta("anim_player") else null) as AnimationPlayer
	if ap == null:
		ap = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap == null:
			return
		model.set_meta("anim_player", ap)
		for anim_name in ["Walking", "Running", "GunAim", "Sitting"]:
			if ap.has_animation(anim_name):
				ap.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
	var want := "Walking"
	var rate := 1.0
	# Playback rate from ground speed so feet plant instead of moonwalking:
	# rate = speed * clip_length / metres-per-cycle (two steps per cycle).
	# Standing still must NOT play the walk clip slowly (running in place):
	# use the static Idle pose, and freeze GunAim on its stance frame.
	if aiming and ap.has_animation("GunAim"):
		want = "GunAim"
		rate = clampf(speed * ap.get_animation("GunAim").length / 4.2, 0.0, 2.2)
	elif speed < 0.15 and ap.has_animation("Idle"):
		want = "Idle"
	elif speed >= 2.6 and ap.has_animation("Running"):
		want = "Running"
		rate = clampf(speed * ap.get_animation("Running").length / 2.6, 0.4, 2.0)
	elif speed >= 0.15:
		rate = clampf(speed * ap.get_animation("Walking").length / 1.5, 0.3, 2.0) if ap.has_animation("Walking") else clampf(speed / 1.4, 0.5, 1.8)
	if not ap.has_animation(want):
		return
	if ap.current_animation != want:
		ap.play(want, 0.2)
	if want == "GunAim" and speed < 0.25:
		# Aim stance while standing: hold the neutral frame, legs still.
		var stance := ap.get_animation("GunAim").length * 0.22
		if absf(ap.current_animation_position - stance) > 0.05:
			ap.seek(stance, true)
		rate = 0.0
	ap.speed_scale = rate
