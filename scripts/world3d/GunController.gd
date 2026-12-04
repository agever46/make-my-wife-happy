class_name GunController
extends Node
## Gives the husband a gun for the heist: aims at the mouse cursor on the floor, shoots while the left mouse button is held.
## Child of the Player3D. Bullets fly at 0.8 m, so cover works.

const FIRE_INTERVAL := 0.2
const BULLET_SPEED := 24.0
const DAMAGE := 15.0
const SPREAD_DEGREES := 2.5

var player: Player3D
var aim_direction := Vector3(0, 0, 1)
var _cooldown := 0.0
var _arm: Node3D


func _ready() -> void:
	player = get_parent() as Player3D
	player.mouse_control = false # the left button shoots here
	await get_tree().process_frame
	var model := player.get_node("Visual") as Node3D
	PlaceholderFactory.attach_gun(model)
	_arm = model.find_child("ArmR", true, false) as Node3D


func _physics_process(delta: float) -> void:
	if player == null:
		return
	if player.dead or not GameManager.is_playing():
		player.look_override = null
		return
	var point = _floor_point()
	if point != null:
		var to: Vector3 = point - player.global_position
		to.y = 0.0
		if to.length() > 0.2:
			aim_direction = to.normalized()
	player.look_override = aim_direction
	if _arm != null:
		_arm.rotation.x = -1.45 # arm up, pointing where we look
	_cooldown -= delta
	if _cooldown <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not get_tree().paused:
		_fire()


func _fire() -> void:
	_cooldown = FIRE_INTERVAL
	var dir := aim_direction.rotated(Vector3.UP, deg_to_rad(randf_range(-SPREAD_DEGREES, SPREAD_DEGREES)))
	Bullet3D.fire(player.get_parent(), player.global_position + dir * 0.7, dir, BULLET_SPEED, DAMAGE, &"player")
	# A kick.
	var visual := player.get_node("Visual") as Node3D
	visual.scale = Vector3(1.0, 1.0, 0.92)
	if Campaign.heist != null:
		Campaign.heist.on_shot()


func _floor_point() -> Variant:
	var cam := player.get_viewport().get_camera_3d()
	if cam == null:
		return null
	var mouse := player.get_viewport().get_mouse_position()
	return Plane(Vector3.UP, 0.0).intersects_ray(cam.project_ray_origin(mouse), cam.project_ray_normal(mouse))
