class_name CameraRig
extends Node3D
## Angled camera for the diorama look (like Overcooked). It follows player 1 smoothly and stays inside the map,
## so the husband and the stations around him are big enough to see.
## Zoom: mouse wheel, or + / - keys. The zoom level is remembered between runs.

const SETTINGS_PATH := "user://settings.cfg"

@export var target := Vector3(11.0, 0.0, 5.0)
@export_range(30.0, 75.0) var pitch_degrees: float = 55.0
@export_range(20.0, 70.0) var fov: float = 38.0
@export var min_distance: float = 8.0
@export var max_distance: float = 25.0
@export var default_distance: float = 15.0
## How quickly the camera catches up with the player (higher = tighter).
@export var follow_speed: float = 5.0
@export var zoom_step: float = 1.5
## Metres of the map edge allowed to show beyond the map (so the walls are not cut off exactly at the border).
@export var edge_margin: float = 1.5
## The camera looks this many metres north of the player, so the back row (counters, fridge, couch) stays below the HUD.
@export var look_ahead_north: float = 1.6

## Size of the map in metres (x, z); the camera stays inside it. The city is much bigger than a house.
var map_size := Vector2(-1, -1)
## Added to the zoom distance, e.g. while driving fast.
var extra_distance := 0.0

## Turning the top view (where `rotatable` is on, and everywhere the chase camera exists, home included):
## Q / R, or hold the RIGHT (or middle) mouse button and drag. So the mouse can always turn the camera,
## even after V switched the chase camera off.
## Lets you walk round a building to see its door. `yaw` is in radians, 0 = the normal view.
var rotatable := false
var yaw := 0.0
var _yaw_goal := 0.0
var _dragging := false

## Chase camera (third person, behind the character, like a shooter): only where `chase_available` is on
## (home, the city and the heists, see `enable_chase`).
## The mouse looks around (captured while playing), V switches back to the top view; the choice is remembered.
## While the top view is on, a hint at the bottom of the screen says how to get the mouse camera back (V),
## because a stray V press otherwise looks like a broken camera that even a restart does not fix.
## On foot the keys walk relative to the view (`yaw`, the city copies it to `Player3D.input_yaw`); in the car the view swings behind the car
## (`follow_yaw`) unless the mouse was moved in the last second. Wheel / + / - zoom.
var chase_available := false
var chase := false
## Set by the city while driving: the yaw that puts the camera behind the car. null on foot.
var follow_yaw: Variant = null
## The city turns this off while a menu (phone, console) needs the mouse.
var capture_allowed := true

## Per-scene values (the heist rooms are small and the husband there is full size, so it sets its own).
var chase_distance_foot := 4.2
var chase_height_foot := 1.55
## true in the heist: a wall between the camera and the character is cut away (hidden, shadow kept) instead of pulling the camera in
## (the rooms are small and the walls tall, the camera would sit on the character's back). Walls join the group "cut_away".
var chase_fade_walls := false
var _faded: Array[MeshInstance3D] = []
## false where the wheel does something else (the heist: it switches weapons).
var chase_wheel_zoom := true

const CHASE_FOV := 68.0
const CHASE_SENS := 0.003
const CHASE_DIST_CAR := 7.0
const CHASE_PITCH_FOOT := 0.2 # radians the camera sits above the look-at point
const CHASE_PITCH_CAR := 0.3
const CHASE_SHOULDER := 0.7 # metres to the right, so the character is left of the centre
const CHASE_SKIN := 0.25 # keep this far from a wall the camera would go through

var _pitch_adjust := 0.0
var _chase_zoom := 1.0
var _idle := 99.0 # seconds since the last mouse movement
var _captured := false
var _chase_focus := Vector3.ZERO

var camera: Camera3D
var _hint: Label
var distance: float = 15.0
var _distance_goal: float = 15.0
var _focus := Vector3(11.0, 0.0, 5.0)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # keep following / zooming while the console or pause is open
	add_to_group("camera_rig")
	distance = _load_distance()
	_distance_goal = distance
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.fov = fov
	camera.current = true
	add_child(camera)
	_build_hint()
	_focus = _clamped_focus(_player_position() - Vector3(0.0, 0.0, look_ahead_north), distance)
	_apply()


## Small line at the bottom of the screen, only while the mouse camera is off / not captured.
func _build_hint() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 9
	add_child(layer)
	_hint = Label.new()
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.position = Vector2(-320, -64)
	_hint.size = Vector2(640, 40)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_color", Color.WHITE)
	_hint.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.05))
	_hint.add_theme_constant_override("outline_size", 8)
	layer.add_child(_hint)


## True while the chase camera should own the mouse right now.
func _want_capture() -> bool:
	return chase and capture_allowed and GameManager.is_playing() and not get_tree().paused


## Camera input lives in _input, not _unhandled_input: a HUD panel under the cursor must not
## swallow mouse motion and freeze the camera.
func _input(event: InputEvent) -> void:
	if not chase_available and not rotatable:
		return
	# V only while actually playing with no menu / phone / console open (those turn
	# capture_allowed off), so typing or clicking in a menu can never kill the mouse camera.
	if chase_available and capture_allowed and GameManager.is_playing() and not get_tree().paused \
			and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V:
		set_chase(not chase)
		get_viewport().set_input_as_handled()
		return
	if chase:
		# Look around whenever the chase camera should own the mouse, even if the OS just
		# released the capture (Alt-Tab, Esc, click outside): _process re-captures it, and
		# in the meantime the relative motion still turns the view instead of doing nothing.
		if event is InputEventMouseMotion and _want_capture():
			var motion := event as InputEventMouseMotion
			yaw -= motion.relative.x * CHASE_SENS
			_yaw_goal = yaw
			_pitch_adjust = clampf(_pitch_adjust + motion.relative.y * CHASE_SENS, -0.35, 0.9)
			_idle = 0.0
		return
	# Top view: right / middle drag turns it (home included, see the note at `rotatable`).
	if not capture_allowed or not GameManager.is_playing() or get_tree().paused:
		_dragging = false
		return
	if event is InputEventMouseButton and (event.button_index == MOUSE_BUTTON_MIDDLE or event.button_index == MOUSE_BUTTON_RIGHT):
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		_yaw_goal -= event.relative.x * 0.008


func _unhandled_input(event: InputEvent) -> void:
	if (rotatable or chase_available) and not chase and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_Q:
			_yaw_goal += PI / 4.0
		elif event.physical_keycode == KEY_R:
			_yaw_goal -= PI / 4.0
	if event is InputEventMouseButton and event.pressed:
		if chase and not chase_wheel_zoom:
			pass
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(-zoom_step)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(zoom_step)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD]:
			_zoom(-zoom_step)
		elif event.keycode in [KEY_MINUS, KEY_KP_SUBTRACT]:
			_zoom(zoom_step)


## Where the middle of the screen points at on the plane `height` metres above the ground (the chase camera aims with it,
## so the shot goes where the crosshair is although the camera sits over the shoulder). Falls back to a point far ahead when the view
## looks at the sky or at a spot right next to `from`.
func aim_point(height: float, from: Vector3) -> Vector3:
	var origin := camera.global_position
	var dir := -camera.global_transform.basis.z
	if dir.y < -0.01:
		var p := origin + dir * ((height - origin.y) / dir.y)
		var flat := Vector2(p.x - from.x, p.z - from.z).length()
		if flat > 1.5 and flat < 40.0:
			return p
	var ahead := Vector3(dir.x, 0.0, dir.z).normalized()
	return from + ahead * 30.0


func set_distance(value: float) -> void:
	_distance_goal = clampf(value, min_distance, max_distance)
	_save_distance()


func _zoom(amount: float) -> void:
	if chase:
		_chase_zoom = clampf(_chase_zoom + amount * 0.08, 0.6, 2.2)
		return
	set_distance(_distance_goal + amount)


## Turns the chase camera on for this scene (home, city, heist). The saved choice decides whether it starts on (default: on).
func enable_chase() -> void:
	chase_available = true
	var cfg := ConfigFile.new()
	var on := true
	if cfg.load(SETTINGS_PATH) == OK:
		on = bool(cfg.get_value("camera", "chase", true))
	set_chase(on, false)


func set_chase(on: bool, save: bool = true) -> void:
	if on and not chase:
		# start behind the character
		var player := get_tree().get_first_node_in_group("players") as Node3D
		var visual := player.get_node_or_null("Visual") as Node3D if player != null else null
		if follow_yaw != null:
			yaw = float(follow_yaw)
		elif visual != null:
			yaw = visual.rotation.y + PI
		_yaw_goal = yaw
		_idle = 99.0
	elif not on and chase:
		_yaw_goal = 0.0 # back to the normal top view
		_fade_walls_between(Vector3.ZERO, Vector3.ZERO, true)
	chase = on
	_dragging = false
	if save:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS_PATH)
		cfg.set_value("camera", "chase", on)
		cfg.save(SETTINGS_PATH)


func _exit_tree() -> void:
	if _captured:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta: float) -> void:
	if chase_available:
		var want := _want_capture()
		# Re-assert the capture every frame, do not only set it on a change: the OS, Esc,
		# Alt-Tab or another node (CrimeHUD) can release / hide the mouse behind our back,
		# and with change-only setting the cursor then stays free, hits the screen edge and
		# the camera looks broken until the scene changes. This heals itself next frame.
		if want:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif _captured:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_captured = want
		_update_hint(want)
		camera.fov = lerpf(camera.fov, CHASE_FOV if chase else fov, 1.0 - exp(-6.0 * delta))
		if chase:
			_process_chase(delta)
			return
	distance = lerpf(distance, _distance_goal, 1.0 - exp(-10.0 * delta))
	yaw = lerp_angle(yaw, _yaw_goal, 1.0 - exp(-8.0 * delta))
	var wanted := _clamped_focus(_player_position() - Vector3(0.0, 0.0, look_ahead_north).rotated(Vector3.UP, yaw), distance)
	_focus = _focus.lerp(wanted, 1.0 - exp(-follow_speed * delta))
	_apply()


func _update_hint(want: bool) -> void:
	if _hint == null:
		return
	if not GameManager.is_playing() or get_tree().paused or not capture_allowed:
		_hint.text = "" # a menu / phone / console / pause screen has its own UI
	elif not chase:
		_hint.text = "TOP VIEW  -  press V for the mouse camera"
	elif want and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_hint.text = "Click the game to capture the mouse"
	else:
		_hint.text = ""


func _process_chase(delta: float) -> void:
	_idle += delta
	var driving := follow_yaw != null
	if driving and _idle > 1.0:
		yaw = lerp_angle(yaw, float(follow_yaw), 1.0 - exp(-3.0 * delta))
		_pitch_adjust = lerpf(_pitch_adjust, 0.0, 1.0 - exp(-2.0 * delta))
	_yaw_goal = yaw
	var pitch := clampf((CHASE_PITCH_CAR if driving else CHASE_PITCH_FOOT) + _pitch_adjust, -0.15, 1.2)
	var dist := ((CHASE_DIST_CAR + extra_distance * 0.5) if driving else chase_distance_foot) * _chase_zoom
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wanted := _player_position() + Vector3(0.0, 1.2 if driving else chase_height_foot, 0.0) + (Vector3.ZERO if driving else right * CHASE_SHOULDER)
	_chase_focus = wanted if _chase_focus == Vector3.ZERO else _chase_focus.lerp(wanted, 1.0 - exp(-16.0 * delta))
	var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var pos := _chase_focus + dir * dist
	if chase_fade_walls:
		_fade_walls_between(_chase_focus, pos)
	else:
		# do not let a wall come between the character and the camera
		var query := PhysicsRayQueryParameters3D.create(_chase_focus, pos, Station3D.LAYER_WORLD)
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			pos = (hit["position"] as Vector3) + (hit["normal"] as Vector3) * CHASE_SKIN
			if pos.distance_to(_chase_focus) > dist:
				pos = _chase_focus + dir * dist
	camera.position = pos
	camera.rotation = Vector3(-pitch, yaw, 0.0)


## Hides every "cut_away" wall on the line from the camera to the character, and shows the ones that are clear again.
func _fade_walls_between(from: Vector3, to: Vector3, show_all := false) -> void:
	var now: Array[MeshInstance3D] = []
	if show_all:
		for mesh in _faded:
			if is_instance_valid(mesh):
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_faded.clear()
		return
	var space := get_world_3d().direct_space_state
	var skip: Array[RID] = []
	for i in 8:
		var query := PhysicsRayQueryParameters3D.create(from, to, Station3D.LAYER_WORLD | Station3D.LAYER_CAMERA)
		query.exclude = skip
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			break
		var body := hit["collider"] as CollisionObject3D
		skip.append(body.get_rid())
		if body.is_in_group("cut_away"):
			for mesh in body.find_children("*", "MeshInstance3D", false, false):
				now.append(mesh as MeshInstance3D)
	# anything the camera is right next to (a door post it stands beside) goes too
	for body in get_tree().get_nodes_in_group("cut_away"):
		var mesh := body.get_node_or_null("Mesh") as MeshInstance3D
		if mesh != null and (mesh.global_transform * mesh.get_aabb()).grow(1.2).has_point(to):
			for part in body.find_children("*", "MeshInstance3D", false, false):
				if not now.has(part):
					now.append(part as MeshInstance3D)
	for mesh in _faded:
		if is_instance_valid(mesh) and not now.has(mesh):
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for mesh in now:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_faded = now


func _apply() -> void:
	var pitch := deg_to_rad(pitch_degrees)
	camera.position = _focus + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * (distance + extra_distance)
	camera.rotation = Vector3(-pitch, yaw, 0.0)


func _player_position() -> Vector3:
	var player := get_tree().get_first_node_in_group("players") as Node3D
	return player.global_position if player != null else target


## Keeps the view inside the map: half the visible width / depth is subtracted from the map edges.
func _clamped_focus(wanted: Vector3, dist: float) -> Vector3:
	var view := get_viewport().get_visible_rect().size
	var aspect := view.x / maxf(view.y, 1.0)
	var half_h := tan(deg_to_rad(fov * 0.5)) * (dist + extra_distance)
	var half_w := half_h * aspect
	var half_depth := half_h / sin(deg_to_rad(pitch_degrees))
	var map_w := float(String(HouseLayout.MAP[0]).length()) if map_size.x < 0.0 else map_size.x
	var map_d := float(HouseLayout.MAP.size()) if map_size.y < 0.0 else map_size.y
	if absf(yaw) > 0.02:
		# turned view: keep the focus on the map, the exact view edges are not worked out
		return Vector3(clampf(wanted.x, 2.0, map_w - 2.0), 0.0, clampf(wanted.z, 2.0, map_d - 2.0))
	return Vector3(
		_clamp_axis(wanted.x, half_w, map_w),
		0.0,
		_clamp_axis(wanted.z, half_depth, map_d))


func _clamp_axis(value: float, half_view: float, map_size: float) -> float:
	var lo := half_view - edge_margin
	var hi := map_size - half_view + edge_margin
	if lo > hi:
		return map_size * 0.5 # the whole map fits: keep it centred
	return clampf(value, lo, hi)


func _load_distance() -> float:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		return clampf(float(cfg.get_value("camera", "distance", default_distance)), min_distance, max_distance)
	return default_distance


func _save_distance() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH) # keep other settings (e.g. audio) if the file exists
	cfg.set_value("camera", "distance", _distance_goal)
	cfg.save(SETTINGS_PATH)
