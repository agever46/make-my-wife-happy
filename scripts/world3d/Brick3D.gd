class_name Brick3D
extends RefCounted
## Builds one generic building brick: a beveled box with round studs on top. Origin = bottom centre.
## Original design (soft bevel, pastel-ish colours); nothing here imitates a third-party product.

const STUD_RADIUS := 0.055
const STUD_HEIGHT := 0.035

static var _stud_mesh: CylinderMesh
static var _materials := {}


static func make(width: int, depth: int, color: Color, ghost: bool = false) -> Node3D:
	var root := Node3D.new()
	root.name = "Brick%dx%d" % [width, depth]
	var size := Vector3(width * BrickBlueprints.STUD - 0.012, BrickBlueprints.LAYER, depth * BrickBlueprints.STUD - 0.012)
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.mesh = Bevel.box(size, 0.014)
	body.material_override = _material(color, ghost)
	body.position = Vector3(0.0, size.y * 0.5, 0.0)
	root.add_child(body)
	if _stud_mesh == null:
		_stud_mesh = CylinderMesh.new()
		_stud_mesh.top_radius = STUD_RADIUS
		_stud_mesh.bottom_radius = STUD_RADIUS
		_stud_mesh.height = STUD_HEIGHT
		_stud_mesh.radial_segments = 10
		_stud_mesh.rings = 1
	for ix in width:
		for iz in depth:
			var stud := MeshInstance3D.new()
			stud.mesh = _stud_mesh
			stud.material_override = body.material_override
			stud.position = Vector3(
				(ix - (width - 1) * 0.5) * BrickBlueprints.STUD,
				size.y + STUD_HEIGHT * 0.5,
				(iz - (depth - 1) * 0.5) * BrickBlueprints.STUD)
			if ghost:
				stud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(stud)
	if ghost:
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


static func _material(color: Color, ghost: bool) -> StandardMaterial3D:
	var key := "%s|%s" % [color, ghost]
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.roughness = 0.45
	if ghost:
		m.albedo_color = Color(color.r, color.g, color.b, 0.3)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 0.35
	else:
		m.albedo_color = color
	_materials[key] = m
	return m
