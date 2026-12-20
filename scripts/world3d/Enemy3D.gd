class_name Enemy3D
extends CharacterBody3D
## A bank guard or a police officer. Guards patrol until they see you (or an alarm goes off); police are always after you.
## Cartoon violence: when their health runs out they are KNOCKED OUT (they fall over, stars circle their heads) and drop some cash.

signal knocked_out(enemy: Enemy3D)

enum Kind { GUARD, COP }

const KIND_STATS := {
	Kind.GUARD: {"model": "Char_Guard", "health": 30.0, "speed": 3.0, "fire": 1.4, "damage": 6.0, "sight": 8.5, "range": 5.0, "drop": 60},
	Kind.COP: {"model": "Char_Cop", "health": 40.0, "speed": 3.6, "fire": 1.15, "damage": 5.0, "sight": 15.0, "range": 6.0, "drop": 90},
}
const BULLET_SPEED := 14.0
const AIM_TIME := 0.35

var kind: Kind = Kind.GUARD
var health := 30.0
var max_health := 30.0
var alerted := false
var ko := false
var route: Array[Vector3] = []
## Optional other look (e.g. "Char_Agent" in the agency).
var model_override := ""

var _stats: Dictionary
var _model: Node3D
var _visual: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _route_index := 0
var _wait := 0.0
var _fire_cd := 0.6
var _aim_left := -1.0
var _phase := 0.0
var _strafe := 1.0
var _strafe_time := 0.0
var _bar: MeshInstance3D
const HURT_SOUNDS := ["enemy_hurt_1", "enemy_hurt_2", "enemy_hurt_3", "enemy_hurt_4"]
var _bar_mat: ShaderMaterial
var _stars: Node3D


func setup(enemy_kind: Kind, patrol: Array[Vector3]) -> void:
	kind = enemy_kind
	_stats = KIND_STATS[kind].duplicate()
	# The risk level of this heist makes the police and guards softer or tougher.
	var diff: Dictionary = Campaign.heist.diff if Campaign.heist != null and "diff" in Campaign.heist else {}
	if not diff.is_empty():
		if kind == Kind.COP:
			_stats["speed"] = diff["cop_speed"]
			_stats["damage"] = diff["cop_damage"]
			_stats["fire"] = diff["cop_fire"]
			_stats["health"] = diff["cop_health"]
			_stats["sight"] = diff["cop_sight"]
		else:
			_stats["damage"] = diff["guard_damage"]
			_stats["fire"] = diff["guard_fire"]
			_stats["health"] = diff["guard_health"]
	health = _stats["health"]
	max_health = health
	route = patrol
	alerted = kind == Kind.COP


func _ready() -> void:
	add_to_group("enemies")
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = Bullet3D.LAYER_ENEMY
	collision_mask = Bullet3D.LAYER_WORLD | Bullet3D.LAYER_ENEMY
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.6
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.8, 0.0)
	add_child(shape)
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	_model = ModelLoader.spawn(model_override if model_override != "" else _stats["model"])
	_visual.add_child(_model)
	for leg_name in ["LegL", "LegR"]:
		var leg := _model.find_child(leg_name, true, false) as Node3D
		if leg != null:
			_legs.append(leg)
	for arm_name in ["ArmL", "ArmR"]:
		var arm := _model.find_child(arm_name, true, false) as Node3D
		if arm != null:
			_arms.append(arm)
	PlaceholderFactory.attach_gun(_model, &"pistol") # gun in the right hand, like the husband
	add_child(ContactShadow.make(Vector2(0.55, 0.4), 0.2, 0.55))
	_make_health_bar()


func _physics_process(delta: float) -> void:
	if ko:
		velocity = Vector3.ZERO
		if _stars != null:
			_stars.rotation.y += delta * 5.0
		return
	if not GameManager.is_playing():
		velocity = Vector3.ZERO
		return
	var player := _player()
	var wish := Vector3.ZERO
	var sees := false
	if player != null and not player.dead:
		var to_player := player.global_position - global_position
		to_player.y = 0.0
		sees = to_player.length() < _stats["sight"] and _line_of_sight(player)
		if sees or (Campaign.heist != null and Campaign.heist.alarm and kind == Kind.GUARD):
			alerted = true
		if alerted:
			wish = _combat_move(to_player, sees, delta)
			_face(to_player)
			_try_shoot(to_player, sees, delta)
	if not alerted:
		wish = _patrol(delta)
	var speed: float = _stats["speed"]
	velocity = velocity.lerp(wish * speed, 1.0 - exp(-9.0 * delta))
	velocity.y = 0.0
	move_and_slide()
	position.y = 0.0
	_animate(delta)


# --- behaviour -----------------------------------------------------------------------

func _patrol(delta: float) -> Vector3:
	if route.is_empty():
		return Vector3.ZERO
	if _wait > 0.0:
		_wait -= delta
		return Vector3.ZERO
	var target := route[_route_index]
	var to := target - global_position
	to.y = 0.0
	if to.length() < 0.3:
		_route_index = (_route_index + 1) % route.size()
		_wait = 0.8
		return Vector3.ZERO
	_face(to)
	return to.normalized() * 0.55


func _combat_move(to_player: Vector3, sees: bool, delta: float) -> Vector3:
	var dist := to_player.length()
	var dir := to_player.normalized()
	var preferred: float = _stats["range"]
	_strafe_time -= delta
	if _strafe_time <= 0.0:
		_strafe_time = randf_range(0.8, 1.8)
		_strafe = -_strafe
	var side := Vector3(-dir.z, 0.0, dir.x) * _strafe
	if not sees or dist > preferred + 1.5:
		return dir
	if dist < preferred - 1.8:
		return -dir * 0.8 + side * 0.4
	return side * 0.5


func _try_shoot(to_player: Vector3, sees: bool, delta: float) -> void:
	_fire_cd -= delta
	if _aim_left > 0.0:
		_aim_left -= delta
		if _aim_left <= 0.0:
			_aim_left = -1.0
			_shoot(to_player)
		return
	if sees and _fire_cd <= 0.0 and to_player.length() < float(_stats["range"]) + 5.0:
		_aim_left = AIM_TIME # a short wind-up so a shot can be dodged
		_flash_aim()


func _shoot(to_player: Vector3) -> void:
	_fire_cd = _stats["fire"] * randf_range(0.9, 1.3)
	var dir := to_player.normalized().rotated(Vector3.UP, deg_to_rad(randf_range(-7.0, 7.0)))
	Bullet3D.fire(get_parent(), _muzzle_position(dir), dir, BULLET_SPEED, _stats["damage"], &"enemy")
	Sfx.play("shot_enemy", -6.0, 0.06)
	_visual.scale = Vector3(1.0, 1.0, 0.9)


## Bullets leave from the gun's muzzle in the hand, not from the belly.
func _muzzle_position(dir: Vector3) -> Vector3:
	var muzzle := _model.find_child("Muzzle", true, false) as Node3D
	if muzzle != null:
		return muzzle.global_position
	return global_position + Vector3(0.0, 1.25, 0.0) + dir * 0.55


func _flash_aim() -> void:
	var tw := create_tween()
	_visual.scale = Vector3(1.08, 0.95, 1.08)
	tw.tween_property(_visual, "scale", Vector3.ONE, AIM_TIME)


func _face(dir: Vector3) -> void:
	if dir.length() > 0.01:
		_visual.rotation.y = lerp_angle(_visual.rotation.y, atan2(dir.x, dir.z), 0.25)


func _line_of_sight(target: Node3D) -> bool:
	var from := global_position + Vector3(0.0, Bullet3D.HEIGHT, 0.0)
	var to := target.global_position + Vector3(0.0, Bullet3D.HEIGHT, 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, to, Bullet3D.LAYER_WORLD)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _player() -> Player3D:
	return get_tree().get_first_node_in_group("players") as Player3D


# --- damage and knock-out ---------------------------------------------------------

func take_damage(amount: float, _dir: Vector3 = Vector3.ZERO) -> void:
	if ko:
		return
	health -= amount
	alerted = true
	_bar.visible = true
	_bar_mat.set_shader_parameter("progress", clampf(health / max_health, 0.0, 1.0))
	_visual.scale = Vector3(1.15, 0.88, 1.15)
	var tw := create_tween()
	tw.tween_property(_visual, "scale", Vector3.ONE, 0.18)
	if health <= 0.0:
		_knock_out()


func _knock_out() -> void:
	ko = true
	# Stop the walk/run clip dead: he falls over, he does not keep running on the floor.
	# Static Idle pose (arms at sides) instead of the A-pose stop() would reset to.
	var ap := _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		if ap.has_animation("Idle"):
			ap.play("Idle")
			ap.seek(0.5, true)
		else:
			ap.stop()
		ap.speed_scale = 0.0
	velocity = Vector3.ZERO
	# one cry of pain, only when he goes down (not on every bullet): one of four, never the same twice in a row
	Sfx.play_random(HURT_SOUNDS, -3.0, 0.04)
	remove_from_group("enemies")
	collision_layer = 0
	_bar.visible = false
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_visual, "rotation:x", -1.5, 0.3)
	tw.tween_property(_visual, "position:y", 0.18, 0.3) # lying ON the floor, not sunk under it
	for leg in _legs:
		leg.rotation.x = 0.0
	for arm in _arms:
		arm.rotation.x = -0.3
	# Stars circle the head.
	_stars = Node3D.new()
	_stars.position = Vector3(0.0, 1.9, 0.0)
	for i in 3:
		var star := PlaceholderFactory.box(_stars, "Star", Vector3(0.14, 0.14, 0.14), Vector3(cos(i * TAU / 3.0) * 0.32, 0.0, sin(i * TAU / 3.0) * 0.32), Color(1.0, 0.85, 0.2), 0.04, 1.5)
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_stars)
	knocked_out.emit(self)
	await get_tree().create_timer(5.0).timeout
	if is_inside_tree():
		var fade := create_tween()
		fade.tween_property(self, "scale", Vector3.ZERO, 0.4)
		fade.tween_callback(queue_free)


func drop_value() -> int:
	return int(_stats["drop"])


# --- visuals ---------------------------------------------------------------------------

func _animate(delta: float) -> void:
	if ko:
		return
	var speed := velocity.length()
	_phase += TAU * speed / 1.9 * delta
	var swing := sin(_phase) * 0.7 * clampf(speed / 3.0, 0.0, 1.0)
	if _legs.size() == 2:
		_legs[0].rotation.x = swing
		_legs[1].rotation.x = -swing
	if _arms.size() == 2:
		# The gun arm points at the player while fighting; the other swings.
		_arms[0].rotation.x = -swing * 0.8
		_arms[1].rotation.x = -1.45 if alerted else swing * 0.8
	_visual.position.y = absf(sin(_phase)) * 0.04 * clampf(speed / 3.0, 0.0, 1.0)
	ModelLoader.drive_animation(_model, speed, alerted) # GunAim clip: arm raised, gun pointing at the player


func _make_health_bar() -> void:
	_bar_mat = ShaderMaterial.new()
	_bar_mat.shader = preload("res://shaders/billboard_bar.gdshader")
	_bar_mat.set_shader_parameter("bar_size", Vector2(0.7, 0.12))
	_bar_mat.set_shader_parameter("progress", 1.0)
	_bar_mat.render_priority = 3
	var quad := QuadMesh.new()
	quad.size = Vector2(0.7, 0.12)
	_bar = MeshInstance3D.new()
	_bar.mesh = quad
	_bar.material_override = _bar_mat
	_bar.position = Vector3(0.0, 2.05, 0.0)
	_bar.visible = false
	_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bar)
