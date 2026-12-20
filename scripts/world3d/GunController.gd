class_name GunController
extends Node
## Gives the husband a gun for the heist: aims at the mouse cursor on the floor (top view) or at the crosshair in the middle of the screen (chase camera), shoots while the left mouse button is held.
## Child of the Player3D. Bullets leave from the gun's muzzle, at hand height.

var player: Player3D
var aim_direction := Vector3(0, 0, 1)
var _cooldown := 0.0
var _arm: Node3D


func _ready() -> void:
	player = get_parent() as Player3D
	player.mouse_control = false # the left button shoots here
	await get_tree().process_frame
	var model := player.get_node("Visual") as Node3D
	_arm = model.find_child("ArmR", true, false) as Node3D
	_apply_weapon()
	Campaign.inventory_changed.connect(_apply_weapon)


var weapon: Dictionary = Weapons.get_def(&"pistol")


func _apply_weapon() -> void:
	weapon = Weapons.get_def(Campaign.equipped)
	PlaceholderFactory.attach_gun(player.get_node("Visual") as Node3D, Campaign.equipped)
	_arm = (player.get_node("Visual") as Node3D).find_child("ArmR", true, false) as Node3D


func _unhandled_input(event: InputEvent) -> void:
	if not GameManager.is_playing():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < Weapons.ORDER.size():
			Campaign.equip(Weapons.ORDER[index])
	elif event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		var mine: Array[StringName] = []
		for id in Weapons.ORDER:
			if Campaign.owns(id):
				mine.append(id)
		var i := mine.find(Campaign.equipped)
		var step := 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
		Campaign.equip(mine[posmod(i + step, mine.size())])


func _physics_process(delta: float) -> void:
	if player == null:
		return
	if player.dead or not GameManager.is_playing():
		player.look_override = null
		player.gun_aiming = false
		return
	var rig := get_tree().get_first_node_in_group("camera_rig") as CameraRig
	var point = rig.aim_point(Bullet3D.HEIGHT, player.global_position) if rig != null and rig.chase else _floor_point()
	if point != null:
		var to: Vector3 = point - player.global_position
		to.y = 0.0
		if to.length() > 0.2:
			aim_direction = to.normalized()
	player.look_override = aim_direction
	player.gun_aiming = true # GunAim clip raises the arm to aim
	if _arm != null:
		_arm.rotation.x = -1.45 # arm up, pointing where we look
	_cooldown -= delta
	if _cooldown <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not get_tree().paused:
		_fire()


## Where the bullet leaves: the gun's muzzle marker (on the hand bone / ArmR gun),
## falling back to the gun node, then to chest height in front of the player.
func _muzzle_position() -> Vector3:
	var visual := player.get_node("Visual") as Node3D
	var muzzle := visual.find_child("Muzzle", true, false) as Node3D
	if muzzle != null:
		return muzzle.global_position
	var gun := visual.find_child("Gun", true, false) as Node3D
	if gun != null:
		return gun.global_position + aim_direction * 0.35
	return player.global_position + Vector3(0, 1.25, 0) + aim_direction * 0.5


func _fire() -> void:
	_cooldown = weapon["interval"]
	var from := _muzzle_position()
	for i in int(weapon["pellets"]):
		var spread: float = weapon["spread"]
		var dir := aim_direction.rotated(Vector3.UP, deg_to_rad(randf_range(-spread, spread)))
		Bullet3D.fire(player.get_parent(), from, dir, weapon["speed"], weapon["damage"], &"player")
	Sfx.play("shot_%s" % String(Campaign.equipped), -3.0, 0.04)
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
