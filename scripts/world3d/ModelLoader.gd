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
}


static func spawn(model_name: String) -> Node3D:
	for ext in ["glb", "gltf"]:
		var path := "%s%s.%s" % [DIR, model_name, ext]
		if ResourceLoader.exists(path):
			var scene := load(path) as PackedScene
			if scene != null:
				var node := scene.instantiate() as Node3D
				if node != null:
					if FIXES.has(model_name):
						var wrapper := Node3D.new()
						wrapper.add_child(node)
						node.rotation.y = deg_to_rad(float(FIXES[model_name]["yaw"]))
						node.scale = Vector3.ONE * float(FIXES[model_name]["scale"])
						node.position.y = float(FIXES[model_name].get("lift", 0.0))
						node = wrapper
					node.name = model_name
					return node
	return PlaceholderFactory.make(model_name)
