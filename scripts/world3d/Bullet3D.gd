class_name Bullet3D
extends Node3D
## A cartoon bullet. Flies in a straight line at the height it was fired from (the player's
## gun muzzle; enemies fire at HEIGHT, 0.8 m, so counters and crates are cover from them),
## and hits whatever is first on its way. team "player" hits enemies and walls, team "enemy" hits the player and walls.

const LAYER_PLAYER := 1
const LAYER_WORLD := 2
const LAYER_ENEMY := 8
const HEIGHT := 0.8

var velocity := Vector3.ZERO
var damage := 10.0
var team := &"player"
var _life := 1.6

static var _mesh: BoxMesh
static var _materials := {}


static func fire(parent: Node, from: Vector3, direction: Vector3, speed: float, dmg: float, shooter_team: StringName) -> Bullet3D:
	var bullet := Bullet3D.new()
	bullet.velocity = direction.normalized() * speed
	bullet.damage = dmg
	bullet.team = shooter_team
	parent.add_child(bullet)
	# Respect a real muzzle height; a ground-level origin (enemies) uses the cover height.
	bullet.global_position = Vector3(from.x, from.y if from.y > 0.05 else HEIGHT, from.z)
	bullet.look_at(bullet.global_position + bullet.velocity, Vector3.UP)
	return bullet


func _ready() -> void:
	if _mesh == null:
		_mesh = BoxMesh.new()
		_mesh.size = Vector3(0.07, 0.07, 0.36)
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh
	mi.material_override = _material(team)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _physics_process(delta: float) -> void:
	var from := global_position
	var to := from + velocity * delta
	var mask := LAYER_WORLD | (LAYER_ENEMY if team == &"player" else LAYER_PLAYER)
	var query := PhysicsRayQueryParameters3D.create(from, to, mask)
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var body: Object = hit["collider"]
		if body != null and body.has_method("take_damage"):
			body.call("take_damage", damage, velocity.normalized())
		else:
			Sfx.play("bullet_hit_wall", -8.0, 0.08)
		Bullet3D.spark(get_parent(), hit["position"])
		queue_free()
		return
	global_position = to
	_life -= delta
	if _life <= 0.0:
		queue_free()


## A little puff where a bullet hit.
static func spark(parent: Node, pos: Vector3) -> void:
	var puff := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.16, 0.16, 0.16)
	puff.mesh = mesh
	puff.material_override = _material(&"spark")
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(puff)
	puff.global_position = pos
	puff.rotation = Vector3(randf() * 3.0, randf() * 3.0, 0.0)
	var tw := puff.create_tween().set_parallel(true)
	tw.tween_property(puff, "scale", Vector3.ZERO, 0.22)
	tw.tween_property(puff, "global_position:y", pos.y + 0.2, 0.22)
	tw.chain().tween_callback(puff.queue_free)


static func _material(kind: StringName) -> StandardMaterial3D:
	if _materials.has(kind):
		return _materials[kind]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match kind:
		&"player": m.albedo_color = Color(1.0, 0.92, 0.35)
		&"enemy": m.albedo_color = Color(1.0, 0.42, 0.35)
		_: m.albedo_color = Color(1.0, 0.85, 0.5)
	_materials[kind] = m
	return m
