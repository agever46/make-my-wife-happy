class_name Camo
extends RefCounted
## Camouflage paint for a car: every part gets a speckled asphalt-grey material, so the car looks like part of the road.
## Turning it off removes the override and the car has its own colours again (the "wash").

static var _material: StandardMaterial3D


static func apply(model: Node3D, on: bool) -> void:
	if model == null:
		return
	for node in model.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = _paint() if on else null


static func _paint() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		var noise := FastNoiseLite.new()
		noise.frequency = 0.08
		var tex := NoiseTexture2D.new()
		tex.noise = noise
		tex.width = 128
		tex.height = 128
		tex.color_ramp = Gradient.new()
		tex.color_ramp.colors = PackedColorArray([Color(0.25, 0.25, 0.3), Color(0.36, 0.36, 0.41)])
		_material.albedo_texture = tex
		_material.roughness = 1.0
		_material.metallic = 0.0
		_material.uv1_scale = Vector3(3.0, 3.0, 3.0)
	return _material
