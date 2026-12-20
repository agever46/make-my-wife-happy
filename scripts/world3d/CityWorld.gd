class_name CityWorld
extends Node3D
## The street between home, the banks and the gun shop. Drive the car with WASD / arrows, press E or SPACE to get in or out
## (the same key everywhere in the game, home included; E next to a broken engine fixes it instead),
## walk to a door to go inside. Buildings: Home, City Bank, Downtown Bank, Gun Shop.
## Everything is built here from the BUILDINGS list: roads, sidewalks, buildings, doors, trees.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

const SIZE := Vector2(180, 84)
## Street centrelines (all roads are 6 m wide): two streets along x (the main street and the south street), four along z.
const ROADS_H := [21.0, 61.0]
const ROADS_V := [15.0, 49.0, 85.0, 115.0, 145.0]
const ROAD_WIDTH := 6.0
const SIDEWALK := 4.0
const COSTUME_PRICE := 250

## Dumpsters behind the buildings: stand next to one and hold E to climb in (out of sight of the police).
const HIDE_SPOTS := [Vector3(27.5, 0.0, 1.4), Vector3(41.0, 0.0, 1.4), Vector3(58.5, 0.0, 1.4), Vector3(66.5, 0.0, 1.4),
	Vector3(27.0, 0.0, 36.5), Vector3(41.0, 0.0, 36.5), Vector3(58.5, 0.0, 36.5), Vector3(6.5, 0.0, 36.5),
	Vector3(76.0, 0.0, 1.4), Vector3(100.0, 0.0, 1.4), Vector3(129.5, 0.0, 1.4),
	Vector3(23.0, 0.0, 76.8), Vector3(58.5, 0.0, 76.8), Vector3(95.0, 0.0, 76.8), Vector3(133.5, 0.0, 76.8)]

## Bushes in the narrow gaps between buildings: cars cannot get in there. Same rules as a dumpster.
const ALLEY_SPOTS := [Vector3(27.0, 0.0, 51.0), Vector3(35.0, 0.0, 51.0), Vector3(64.0, 0.0, 51.0), Vector3(71.5, 0.0, 51.0),
	Vector3(27.0, 0.0, 70.5), Vector3(64.0, 0.0, 70.5), Vector3(34.5, 0.0, 9.0), Vector3(129.0, 0.0, 33.0)]

## door = where the door is (on the wall facing the main street), face = +1 door on the south wall (z = rect end),
## -1 door on the north wall (z = rect start). curb = where the car is parked when you arrive here.
const BASE_BUILDINGS := {
	&"home": {"title": "HOME", "icon": &"house", "rect": Rect2(22, 28, 10, 8), "door_x": 27.0, "face": -1, "height": 3.4,
		"color": Color(0.96, 0.84, 0.66), "roof": Color(0.8, 0.35, 0.3), "curb": Vector3(22.0, 0.0, 22.2), "yaw": 1.5708},
	&"city_bank": {"title": "CITY BANK", "icon": &"bank", "rect": Rect2(22, 3, 11, 11), "door_x": 27.5, "face": 1, "height": 4.2,
		"color": Color(0.9, 0.88, 0.82), "roof": Color(0.5, 0.55, 0.65), "curb": Vector3(23.0, 0.0, 19.6), "yaw": 1.5708},
	&"downtown_bank": {"title": "DOWNTOWN BANK", "icon": &"bank", "rect": Rect2(36, 3, 10, 11), "door_x": 41.0, "face": 1, "height": 5.4,
		"color": Color(0.78, 0.84, 0.9), "roof": Color(0.35, 0.4, 0.55), "curb": Vector3(36.0, 0.0, 19.6), "yaw": 1.5708},
	&"mall": {"title": "SHOPPING MALL", "icon": &"mall", "rect": Rect2(36, 28, 10, 8), "door_x": 41.0, "face": -1, "height": 4.0,
		"color": Color(0.95, 0.8, 0.85), "roof": Color(0.8, 0.4, 0.55), "curb": Vector3(36.0, 0.0, 22.2), "yaw": 1.5708},
	&"casino": {"title": "LUCKY PALACE CASINO", "icon": &"casino", "rect": Rect2(1, 3, 10, 11), "door_x": 5.5, "face": 1, "height": 5.0,
		"color": Color(0.7, 0.2, 0.35), "roof": Color(0.95, 0.8, 0.3), "curb": Vector3(2.0, 0.0, 19.6), "yaw": 1.5708},
	&"agency": {"title": "BUREAU OF NOSY AFFAIRS", "icon": &"agency", "rect": Rect2(63.5, 28, 6, 8), "door_x": 66.5, "face": -1, "height": 6.0,
		"color": Color(0.4, 0.48, 0.6), "roof": Color(0.2, 0.25, 0.35), "curb": Vector3(62.0, 0.0, 22.2), "yaw": 1.5708},
	&"broker": {"title": "MR. WHISPER'S INFO SHOP", "icon": &"broker", "rect": Rect2(64, 6, 5, 8), "door_x": 66.5, "face": 1, "height": 3.2,
		"color": Color(0.4, 0.34, 0.5), "roof": Color(0.25, 0.2, 0.3), "curb": Vector3(62.0, 0.0, 19.6), "yaw": 1.5708},
	&"garage": {"title": "AUTO GARAGE", "icon": &"wrench", "rect": Rect2(54, 28, 9, 8), "door_x": 58.5, "face": -1, "height": 3.4,
		"color": Color(0.7, 0.74, 0.8), "roof": Color(0.35, 0.4, 0.5), "curb": Vector3(54.0, 0.0, 22.2), "yaw": 1.5708},
	&"car_dealer": {"title": "CAR DEALER", "icon": &"sports_car", "rect": Rect2(2, 28, 9, 8), "door_x": 6.5, "face": -1, "height": 3.8,
		"color": Color(0.82, 0.9, 0.98), "roof": Color(0.3, 0.45, 0.75), "curb": Vector3(2.0, 0.0, 22.2), "yaw": 1.5708},
	&"costume": {"title": "COSTUMES", "icon": &"costume", "rect": Rect2(32.3, 29, 3.4, 6), "door_x": 34.0, "face": -1, "height": 3.0,
		"color": Color(0.6, 0.45, 0.8), "roof": Color(0.9, 0.5, 0.75), "curb": Vector3(33.0, 0.0, 22.2), "yaw": 1.5708},
	&"gun_shop": {"title": "GUN SHOP", "icon": &"gun_shop", "rect": Rect2(54, 6, 9, 8), "door_x": 58.5, "face": 1, "height": 3.6,
		"color": Color(0.85, 0.55, 0.4), "roof": Color(0.4, 0.3, 0.3), "curb": Vector3(54.0, 0.0, 19.6), "yaw": 1.5708},
}

## The rest of the city. [id, sign, icon, rect, door_x, face, height, colour index, what the door says]
## face +1 = door on the south wall (the building is north of its street), -1 = on the north wall.
## These are scenery for now: their doors are closed (the message tells why) until they get a function.
const PALETTE := [Color(0.95, 0.85, 0.7), Color(0.85, 0.92, 0.95), Color(0.97, 0.8, 0.8), Color(0.82, 0.93, 0.8), Color(0.98, 0.93, 0.7),
	Color(0.8, 0.8, 0.95), Color(0.95, 0.75, 0.55), Color(0.75, 0.75, 0.78)]
const EXTRA_BUILDINGS := [
	# east end of the main street, north side
	[&"pub_duck", "THE DRUNKEN DUCK", &"pub", Rect2(71, 4, 10, 10), 76.0, 1, 3.6, 6, "The pub is closed. Come back later"],
	[&"hospital", "CITY HOSPITAL", &"hospital", Rect2(89, 3, 22, 11), 100.0, 1, 6.6, 1, "The hospital is closed to visitors"],
	[&"police", "POLICE STATION", &"police", Rect2(120, 3, 19, 11), 129.5, 1, 5.0, 5, ""],
	# east end of the main street, south side
	[&"restaurant_main", "LA PASTA", &"restaurant", Rect2(71, 28, 10, 8), 76.0, -1, 3.6, 2, "The restaurant is closed"],
	[&"supermarket", "BIG SAVE SUPERMARKET", &"mall", Rect2(89, 28, 10, 8), 94.0, -1, 4.0, 3, "The supermarket is closed"],
	[&"clothes", "FASHION HOUSE", &"clothes", Rect2(100, 28, 11, 8), 105.5, -1, 3.8, 5, ""],
	[&"fire_station", "FIRE STATION", &"house", Rect2(120, 28, 9, 8), 124.5, -1, 4.4, 2, "Nobody home. The fire truck is out"],
	[&"house_e1", "HOUSE", &"house", Rect2(130, 28, 8, 8), 134.0, -1, 3.2, 0, "Somebody else lives here"],
	# south street, north side (doors on the south wall, z 54)
	[&"pizza", "TONY'S PIZZA", &"restaurant", Rect2(1, 45, 9, 9), 5.5, 1, 3.4, 2, "The pizzeria is closed"],
	[&"house_a", "HOUSE", &"house", Rect2(20, 46, 6, 8), 23.0, 1, 3.2, 4, "Somebody else lives here"],
	[&"house_b", "HOUSE", &"house", Rect2(28, 46, 6, 8), 31.0, 1, 3.2, 3, "Somebody else lives here"],
	[&"pub_anchor", "THE RUSTY ANCHOR", &"pub", Rect2(36, 45, 9, 9), 40.5, 1, 3.6, 6, "The pub is closed. Come back later"],
	[&"sushi", "SUSHI HOUSE", &"restaurant", Rect2(54, 45, 9, 9), 58.5, 1, 3.4, 1, "The restaurant is closed"],
	[&"house_c", "HOUSE", &"house", Rect2(65, 46, 6, 8), 68.0, 1, 3.2, 0, "Somebody else lives here"],
	[&"burger", "BURGER JOINT", &"restaurant", Rect2(72, 45, 9, 9), 76.5, 1, 3.4, 4, "The burger joint is closed"],
	[&"club_neon", "CLUB NEON", &"club", Rect2(90, 44, 10, 10), 95.0, 1, 4.6, 5, "The club opens at night. Not now"],
	[&"quick_lube", "QUICK LUBE GARAGE", &"wrench", Rect2(101, 45, 9, 9), 105.5, 1, 3.4, 7, "The garage is closed"],
	[&"house_d", "HOUSE", &"house", Rect2(120, 46, 6, 8), 123.0, 1, 3.2, 2, "Somebody else lives here"],
	[&"market_south", "SUPERMARKET", &"mall", Rect2(128, 44, 10, 10), 133.0, 1, 4.0, 3, "The market is closed"],
	# south street, south side (doors on the north wall, z 68)
	[&"diner", "JOE'S DINER", &"restaurant", Rect2(1, 68, 9, 8), 5.5, -1, 3.4, 4, "The diner is closed"],
	[&"house_f", "HOUSE", &"house", Rect2(20, 68, 6, 8), 23.0, -1, 3.2, 0, "Somebody else lives here"],
	[&"house_g", "HOUSE", &"house", Rect2(28, 68, 7, 8), 31.5, -1, 3.2, 1, "Somebody else lives here"],
	[&"corner_store", "CORNER STORE", &"mall", Rect2(36, 68, 9, 8), 40.5, -1, 3.4, 2, "The store is closed"],
	[&"speedy_garage", "SPEEDY GARAGE", &"wrench", Rect2(54, 68, 9, 8), 58.5, -1, 3.4, 7, "The garage is closed"],
	[&"house_h", "HOUSE", &"house", Rect2(65, 68, 6, 8), 68.0, -1, 3.2, 3, "Somebody else lives here"],
	[&"hotel", "GRAND HOTEL", &"house", Rect2(72, 68, 9, 8), 76.5, -1, 7.0, 6, "The hotel is full"],
	[&"club_jazz", "BLUE NOTE JAZZ CLUB", &"club", Rect2(90, 68, 10, 8), 95.0, -1, 4.2, 5, "The club opens at night. Not now"],
	[&"pharmacy", "PHARMACY", &"hospital", Rect2(101, 68, 9, 8), 105.5, -1, 3.6, 1, "The pharmacy is closed"],
	[&"house_i", "HOUSE", &"house", Rect2(120, 68, 8, 8), 124.0, -1, 3.2, 4, "Somebody else lives here"],
	# the rich quarter in the east: luxury villas (rank needed, see Properties.VILLAS)
	[&"villa_1", "HILLTOP VILLA", &"house", Rect2(154, 3, 11, 11), 159.5, 1, 5.2, 4, "Gated. You cannot afford it yet"],
	[&"villa_2", "ROYAL MANOR", &"house", Rect2(167, 3, 11, 11), 172.5, 1, 5.6, 6, "Gated. You cannot afford it yet"],
	[&"villa_3", "CRYSTAL ESTATE", &"house", Rect2(154, 28, 11, 10), 159.5, -1, 5.6, 1, "Gated. You cannot afford it yet"],
	[&"villa_4", "THE GRAND OAKS", &"house", Rect2(167, 28, 11, 10), 172.5, -1, 6.4, 7, "Gated. You cannot afford it yet"],
	[&"coffee_house", "COFFEE HOUSE", &"restaurant", Rect2(129, 68, 9, 8), 133.5, -1, 3.4, 6, "The coffee house is closed"],
]

## Free lots for the grey filler buildings (just scenery).
const FILLER_LOTS := [
	Rect2(0, 0, 11, 2.5), Rect2(19, 0, 2.5, 17), Rect2(47.5, 0, 5, 17), Rect2(70, 0, 11, 2.5), Rect2(112, 0, 6, 17),
	Rect2(0, 38, 11, 5), Rect2(19, 38, 26, 5), Rect2(53, 38, 28, 5), Rect2(89, 38, 22, 5), Rect2(119, 37, 20, 6),
	Rect2(0, 78, 180, 6),
]

## Every building: the hand-made ones above plus the list of the rest of the city.
static var BUILDINGS: Dictionary = _all_buildings()


static func _all_buildings() -> Dictionary:
	var all := BASE_BUILDINGS.duplicate()
	for e in EXTRA_BUILDINGS:
		var rect: Rect2 = e[3]
		var face: int = e[5]
		var curb_z: float = rect.end.y + 5.6 if face > 0 else rect.position.y - 5.8
		var color: Color = PALETTE[e[7]]
		all[e[0]] = {"title": e[1], "icon": e[2], "rect": rect, "door_x": e[4], "face": face, "height": e[6],
			"color": color, "roof": color.darkened(0.4), "curb": Vector3(rect.position.x + 1.0, 0.0, curb_z), "yaw": 1.5708, "closed": e[8]}
	return all


static func road_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for z: float in ROADS_H:
		out.append(Rect2(0, z - ROAD_WIDTH * 0.5, SIZE.x, ROAD_WIDTH))
	for x: float in ROADS_V:
		out.append(Rect2(x - ROAD_WIDTH * 0.5, 0, ROAD_WIDTH, SIZE.y))
	return out

var player: Player3D
var car: Car3D
var rig: CameraRig
var driving := false
var pursuit: Pursuit
var _wanted_label: Label
var _wanted_bar: ProgressBar
var _solid: Array[Rect2] = []
var _street_pts: Array[Vector3] = []
var phone: PhoneUI
var _menu_open := false
var _signs := {}
var _sign_timer := 0.0
## Delivery job: a restaurant gives you a meal to bring to a house, before the timer runs out.
var ambush: Ambush
var job_target: StringName = &""
var _job_time := 0.0
var _job_total := 1.0
var _job_from: StringName = &""
var patrol: PatrolCall
var _job_marker: Sprite3D
var _job_label: Label
var _hiding := false
var _hide_hold := 0.0
var _hide_msg_cooldown := 0.0
var _hide_pos := Vector3.ZERO

var pedestrians: Array[Pedestrian3D] = []
var _hint: Label
var _minimap: MiniMap
var _goal_label: Label
var _car_label: Label
var _car_bar: ProgressBar
var _door_timer := 0.0
var _door_target: StringName = &""
var _doors := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rig = get_node("CameraRig") as CameraRig
	rig.map_size = SIZE
	rig.rotatable = true # Q / R or dragging with the right / middle mouse button turn the view, to see the doors
	rig.enable_chase() # third-person camera behind the character / the car (V switches to the top view)
	_build_ground()
	for id in BUILDINGS:
		_build_building(id)
	_build_filler()
	_build_hide_spots()
	_build_trees()
	_build_street_life()
	_build_boundary()

	var arrival: Dictionary = Campaign.city_arrival
	var place: StringName = arrival["place"]
	var b: Dictionary = BUILDINGS[place]
	car = Car3D.new()
	car.name = "Car"
	add_child(car)
	car.engine_died.connect(func() -> void: EventManager.announcement.emit("ENGINE DIED!  Hold E next to the car to fix it"))
	car.hard_hit.connect(_on_car_hit)
	car.engine_fixed.connect(func() -> void: EventManager.announcement.emit("The engine is running again"))
	if Campaign.car_pos == Vector3.INF:
		car.position = b["curb"]
		car.rotation.y = b["yaw"]
	else:
		car.position = Campaign.car_pos
		car.rotation.y = Campaign.car_yaw

	car.set_camo(Campaign.camo_on)
	player = PLAYER_SCENE.instantiate() as Player3D
	player.name = "Player1"
	player.mouse_control = false
	player.body_scale = Pedestrian3D.WALKER_SCALE
	add_child(player)
	player.position = _door_front(place, 2.4)
	_apply_look()
	if arrival["in_car"]:
		_get_in()
	rig.set_distance(17.0)

	var hud := CrimeHUD.new()
	hud.name = "CrimeHUD"
	add_child(hud)
	_build_hint()
	_build_minimap()
	_spawn_pedestrians()
	var traffic := Traffic.new() # ordinary cars on the roads
	traffic.name = "Traffic"
	traffic.city = self
	add_child(traffic)
	_build_chase_hud()
	_build_job_hud()
	_refresh_signs()
	phone = PhoneUI.new()
	phone.name = "Phone"
	phone.city = self
	add_child(phone)
	if Campaign.pursuit_active:
		pursuit = Pursuit.new()
		pursuit.name = "Pursuit"
		add_child(pursuit)
		pursuit.setup(self, Campaign.pursuit_level)
		pursuit.lost_them.connect(_on_lost_them)
		pursuit.busted.connect(_on_busted)
		pursuit.found.connect(_on_found)
		EventManager.announcement.emit("POLICE CHASE!  Run to your car (E / SPACE gets in), lose them or get home")
	_family_events()
	GameManager.decay_per_second = 0.12 # she can wait while you drive


func _physics_process(delta: float) -> void:
	var fixing := car.broken and Input.is_physical_key_pressed(KEY_E) and (driving or _near_car())
	if fixing:
		car.work_on_engine(delta)
	elif car.fix_progress > 0.0:
		car.fix_progress = maxf(car.fix_progress - delta, 0.0)
	if driving:
		player.global_position = car.global_position # the camera follows the player, who rides along
		rig.extra_distance = lerpf(rig.extra_distance, clampf(absf(car.speed) * 0.35, 0.0, 6.0), 1.0 - exp(-3.0 * delta))
		_hint.text = "E / SPACE  get out" if absf(car.speed) < 5.0 else "E / SPACE  get out (slow down first)"
	else:
		rig.extra_distance = lerpf(rig.extra_distance, 0.0, 1.0 - exp(-4.0 * delta))
		_hint.text = "E / SPACE  get in the car" if _near_car() else ""
	_update_spray(delta)
	if car.broken and (driving or _near_car()):
		_hint.text = "ENGINE DEAD  -  hold E to fix  (%d%%)%s" % [int(car.fix_ratio() * 100.0), "   SPACE  get out" if driving else ""]
	_car_label.text = "%s  %d%%" % [String(Campaign.car_stats()["name"]).to_upper(), int(car.condition)]
	_car_bar.value = car.condition
	(_car_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = Color(0.95, 0.35, 0.3).lerp(Color(0.45, 0.85, 0.5), clampf(car.condition / 100.0, 0.0, 1.0))
	_check_hiding(delta)
	_hint.visible = GameManager.is_playing() and _hint.text != ""
	_check_doors(delta)
	_hit_pedestrians()
	_update_chase_hud()
	_update_job(delta)
	player.input_yaw = rig.yaw
	player.mouse_control = not rig.chase and not driving # top view (V): click-to-walk, like at home
	rig.follow_yaw = (car.rotation.y + PI) if driving else null
	rig.capture_allowed = not phone.is_open() and not DebugConsole.is_open()
	if patrol != null:
		_job_label.text = patrol.hud_text()
		_job_label.visible = true
	_sign_timer -= delta
	if _sign_timer <= 0.0:
		_sign_timer = 1.5
		_refresh_signs()
	var goal: StringName = Campaign.objective_place()
	_goal_label.text = "NEXT:  %s" % BUILDINGS[goal]["title"]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E and GameManager.is_playing() \
			and not driving and job_target == &"" and _door_target in Properties.JOB_GIVERS and (pursuit == null or not pursuit.is_active()):
		_take_job(_door_target)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E and GameManager.is_playing() \
			and not driving and _door_target == &"police" and patrol == null and job_target == &"" and Campaign.heat_cuffs() < 2 \
			and (pursuit == null or not pursuit.is_active()):
		patrol = PatrolCall.new()
		patrol.name = "Patrol"
		add_child(patrol)
		patrol.setup(self)
		patrol.finished.connect(func(_c: bool) -> void: patrol = null)
		get_viewport().set_input_as_handled()
		return
	# E or SPACE, the same everywhere: get in / out of the car (and out of a hiding place).
	# E is the exception next to a broken engine: holding it fixes the engine, so it must not
	# also throw you out of / into the car. SPACE still gets you out.
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_E, KEY_SPACE] and GameManager.is_playing():
		if _hiding:
			_leave_hide()
		elif car.broken and event.physical_keycode == KEY_E and (driving or _near_car()):
			pass # hold E = fix the engine (see _physics_process)
		elif driving:
			_get_out()
		elif _near_car():
			_get_in()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		if GameManager.state == GameManager.GameState.PLAYING:
			GameManager.pause_game()
		elif GameManager.state == GameManager.GameState.PAUSED:
			GameManager.resume_game()
	elif (event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)) \
			and (GameManager.state == GameManager.GameState.GAME_OVER or GameManager.state == GameManager.GameState.VICTORY):
		Campaign.restart_run()
	elif event is InputEventMouseButton and event.pressed and GameManager.state == GameManager.GameState.PAUSED and not DebugConsole.is_open():
		GameManager.resume_game()


# --- car and doors ---------------------------------------------------------------------------

const SPRAY_TIME := 3.0
const SPRAY_SAFE_DISTANCE := 25.0
var _spray_t := 0.0


## Hold C next to your car, with a spray can and the police far away: the car gets the colours of the street.
func _update_spray(delta: float) -> void:
	if driving or not _near_car() or Campaign.camo_on or Campaign.camo_cans <= 0:
		_spray_t = 0.0
		return
	var safe := pursuit == null or not pursuit.is_active() or pursuit.nearest_distance() > SPRAY_SAFE_DISTANCE
	if not safe:
		_spray_t = 0.0
		_hint.text = "The police are too close to spray!"
		return
	if Input.is_physical_key_pressed(KEY_C):
		_spray_t += delta
		_hint.text = "SPRAYING...  %d%%" % int(_spray_t / SPRAY_TIME * 100.0)
		if _spray_t >= SPRAY_TIME:
			_spray_t = 0.0
			if Campaign.use_camo():
				car.set_camo(true)
				EventManager.announcement.emit("CAMOUFLAGED!  Stay still and the police will not see you. A wash at the garage removes it")
	else:
		_spray_t = 0.0
		_hint.text = "HOLD C  spray the car (camo, %d left)" % Campaign.camo_cans


func _on_car_hit() -> void:
	if Campaign.camo_on:
		Campaign.camo_on = false
		car.set_camo(false)
		EventManager.announcement.emit("The paint cracked!  Your car looks like itself again")


func _near_car() -> bool:
	return player.global_position.distance_to(car.global_position) < 3.6


func _get_in() -> void:
	driving = true
	car.driven = true
	player.visible = false
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.collision_layer = 0
	player.global_position = car.global_position


func _get_out() -> void:
	if absf(car.speed) > 5.0:
		return
	driving = false
	car.driven = false
	# Step out on the left side of the car.
	var left := Vector3(cos(car.rotation.y), 0.0, -sin(car.rotation.y))
	player.global_position = car.global_position + left * 1.7
	player.visible = true
	player.process_mode = Node.PROCESS_MODE_INHERIT
	player.collision_layer = 1
	player.velocity = Vector3.ZERO


func _check_doors(delta: float) -> void:
	if driving or _hiding:
		_door_timer = 0.0
		return
	var at: StringName = &""
	for id in _doors:
		var door: Vector3 = _doors[id]
		if Vector2(player.global_position.x - door.x, player.global_position.z - door.z).length() < 1.1:
			at = id
	if at != _door_target:
		_door_target = at
		_door_timer = 0.0
		if at != &"" and _door_is_shut(at):
			Sfx.play("denied", -4.0) # stepping up to a door that will not open
	if at == &"":
		return
	if at == &"police":
		_hint.text = "E  take a PATROL CALL (catch a thief on foot, honest pay)" if Campaign.heat_cuffs() < 2 else "The police do not hire people they are looking for"
		if patrol != null:
			_hint.text = "Catch the thief!"
		_hint.visible = true
		return
	if at == &"costume":
		_costume_door(delta)
		return
	if at == &"clothes":
		_clothes_door(delta)
		return
	if job_target == at and not driving:
		_deliver()
		return
	if Properties.is_for_sale(at):
		_property_door(at, delta)
		return
	if BUILDINGS[at].has("closed"):
		var msg: String = BUILDINGS[at]["closed"]
		if msg != "":
			_hint.text = msg
			_hint.visible = true
			return
	if pursuit != null and pursuit.is_active():
		# Only home is a hiding place, and only if the police are not right behind you.
		if at != &"home" or pursuit.nearest_distance() < 15.0:
			_hint.text = "POLICE TOO CLOSE!" if at == &"home" else "No time - the police are after you!"
			_hint.visible = true
			return
	elif not Campaign.destination_unlocked_for_door(at):
		return
	_door_timer += delta
	if _door_timer > 0.45:
		Campaign.car_pos = car.global_position
		Campaign.car_yaw = car.rotation.y
		if pursuit != null and pursuit.is_active():
			Campaign.end_pursuit(true) # safe at home: the loot is yours
		Campaign.enter_building(at)
		set_physics_process(false)


func _door_is_shut(id: StringName) -> bool:
	var b: Dictionary = BUILDINGS[id]
	if b.has("closed") and String(b["closed"]) != "":
		return true
	return b.has("title") and Campaign.DESTINATIONS.has(id) and not Campaign.destination_unlocked_for_door(id)


## The costume shop: stay at the door and pay, and you walk out looking like somebody else.
func _costume_door(delta: float) -> void:
	if Campaign.disguised:
		_hint.text = "You already look different"
		_hint.visible = true
		return
	_hint.text = "COSTUME  $%d  -  stay here to change" % COSTUME_PRICE
	_hint.visible = true
	_door_timer += delta
	if _door_timer > 0.9:
		if GameManager.money < COSTUME_PRICE:
			EventManager.announcement.emit("You need $%d for a costume" % COSTUME_PRICE)
			_door_timer = -3.0
			return
		GameManager.add_money(-COSTUME_PRICE)
		Campaign.disguised = true
		_apply_look()
		EventManager.announcement.emit("New look!  On foot, the police only know you up close")
		_door_timer = 0.0


## What the player looks like now: the costume if disguised, else the outfit he bought.
func _apply_look() -> void:
	player.set_look("Char_Disguise" if Campaign.disguised else Outfits.model_name(Campaign.outfit))


## The Fashion House: stay at the door and the menu opens.
func _clothes_door(delta: float) -> void:
	if _menu_open:
		return
	_hint.text = "FASHION HOUSE  -  stay here to go in"
	_hint.visible = true
	_door_timer += delta
	if _door_timer > 0.6:
		_door_timer = 0.0
		_menu_open = true
		player.process_mode = Node.PROCESS_MODE_DISABLED
		var menu := ClothesMenu.new()
		add_child(menu)
		menu.outfit_changed.connect(_apply_look)
		menu.closed.connect(func() -> void:
			_menu_open = false
			player.process_mode = Node.PROCESS_MODE_INHERIT
			player.global_position = _door_front(&"clothes", 2.6)
			_apply_look())


# --- the Vermillion family ---------------------------------------------------------------------

## When you come out into the street, the family may make its move (see Campaign.family_level).
func _family_events() -> void:
	if Campaign.pursuit_active or not Campaign.family_active():
		return
	var lvl := Campaign.family_level()
	if lvl >= 2 and randf() < 0.35:
		car.condition = maxf(5.0, car.condition - 35.0)
		Campaign.set_car_cond(car.condition)
		EventManager.announcement.emit("Somebody got at your car: it is in bad shape!")
	if lvl >= 3 and randf() < (1.0 if lvl >= 4 else 0.4):
		ambush = Ambush.new()
		ambush.name = "Ambush"
		add_child(ambush)
		ambush.setup(self, 2 + (lvl - 3))
		EventManager.announcement.emit("GOONS in black suits are after you! Get away, or go inside")


# --- properties and the delivery job -----------------------------------------------------------

## The signs of the buildings you can buy: FOR SALE with the price, or YOURS with what is waiting in the till.
func _refresh_signs() -> void:
	for id in _signs:
		if not Properties.is_for_sale(id):
			continue
		var label: Label3D = _signs[id]
		var title: String = BUILDINGS[id]["title"]
		if Campaign.owns_property(id):
			label.text = "%s\n(YOURS  $%d waiting)" % [title, Campaign.property_waiting(id)]
			label.modulate = Color(0.6, 1.0, 0.65)
		elif Campaign.rank() < Properties.required_rank(id):
			label.text = "%s\n(needs rank %d, $%d)" % [title, Properties.required_rank(id), Properties.price(id)]
			label.modulate = Color(1.0, 0.65, 0.6)
		else:
			label.text = "%s\n(FOR SALE $%d)" % [title, Properties.price(id)]
			label.modulate = Color(1.0, 0.95, 0.55)


func _property_door(id: StringName, delta: float) -> void:
	var giver := id in Properties.JOB_GIVERS
	if Campaign.owns_property(id):
		var waiting := Campaign.property_waiting(id)
		if waiting >= 1:
			_hint.text = "COLLECT $%d  -  stay here" % waiting
			_door_timer += delta
			if _door_timer > 0.5:
				_door_timer = 0.0
				var got := Campaign.collect_property(id)
				_popup("+$%d" % got, _doors[id] + Vector3(0, 2.0, 0))
				_refresh_signs()
		else:
			_hint.text = "Your %s. The till is empty for now" % Properties.kind_name(id)
	elif Campaign.rank() < Properties.required_rank(id):
		_hint.text = "Sold only to rank %d and up  (you are rank %d)" % [Properties.required_rank(id), Campaign.rank()]
	else:
		_hint.text = "FOR SALE  $%d  (+$%d a minute)  -  stay here to buy" % [Properties.price(id), int(Properties.per_minute(id))]
		_door_timer += delta
		if _door_timer > 1.2:
			_door_timer = -2.0
			var msg := Campaign.buy_property(id)
			if msg != "Bought":
				EventManager.announcement.emit(msg)
			_refresh_signs()
	if giver and job_target == &"":
		_hint.text += "\nE  take a delivery job"
	_hint.visible = true


func _take_job(from: StringName) -> void:
	var houses := Properties.houses()
	houses.erase(from)
	var origin: Vector3 = _doors[from]
	var options: Array[StringName] = []
	for h in houses:
		var dist := Vector2(_doors[h].x - origin.x, _doors[h].z - origin.z).length()
		if dist > 30.0:
			options.append(h)
	var pick: StringName = options[randi() % options.size()]
	var dist := Vector2(_doors[pick].x - origin.x, _doors[pick].z - origin.z).length()
	job_target = pick
	_job_from = from
	_job_total = 40.0 + dist / 4.0
	_job_time = _job_total
	_job_marker = Sprite3D.new()
	_job_marker.texture = Item3D.ICONS.get(&"dinner_plate")
	_job_marker.pixel_size = 0.014
	_job_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_job_marker.shaded = false
	_job_marker.no_depth_test = true
	_job_marker.render_priority = 4
	_job_marker.position = _doors[pick] + Vector3(0, 3.4, 0)
	add_child(_job_marker)
	var tw := _job_marker.create_tween().set_loops()
	tw.tween_property(_job_marker, "position:y", 3.9, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_job_marker, "position:y", 3.4, 0.6).set_trans(Tween.TRANS_SINE)
	EventManager.announcement.emit("DELIVERY!  Bring the food to the marked house, on foot, before it gets cold")


func _deliver() -> void:
	var pay := 80 + int(70.0 * _job_time / _job_total)
	Campaign.earn_legal(pay)
	_popup("+$%d  honest money" % pay, _doors[job_target] + Vector3(0, 2.0, 0))
	EventManager.announcement.emit("Delivered!  +$%d (legal money)" % pay)
	_end_job()


func _end_job() -> void:
	job_target = &""
	if _job_marker != null:
		_job_marker.queue_free()
		_job_marker = null


func _update_job(delta: float) -> void:
	_job_label.visible = job_target != &""
	if job_target == &"":
		return
	if pursuit != null and pursuit.is_active():
		_end_job() # the police chase beats the pizza
		return
	_job_time -= delta
	if _job_time <= 0.0:
		EventManager.announcement.emit("Too slow!  The food got cold. No pay")
		_end_job()
		return
	_job_label.text = "DELIVERY to %s   %d s   ($%d)" % [String(BUILDINGS[job_target]["title"]), int(_job_time), 80 + int(70.0 * _job_time / _job_total)]


func _build_job_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 7
	add_child(layer)
	_job_label = Label.new()
	_job_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_job_label.position = Vector2(-260, 100)
	_job_label.custom_minimum_size = Vector2(520, 0)
	_job_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_job_label.add_theme_font_size_override("font_size", 22)
	_job_label.add_theme_color_override("font_color", Color(0.75, 1.0, 0.75))
	_job_label.add_theme_constant_override("outline_size", 8)
	_job_label.add_theme_color_override("font_outline_color", Color(0.1, 0.2, 0.1))
	_job_label.visible = false
	layer.add_child(_job_label)


# --- hiding ------------------------------------------------------------------------------------

func _all_spots() -> Array:
	return HIDE_SPOTS + ALLEY_SPOTS


func _build_hide_spots() -> void:
	for spot in ALLEY_SPOTS:
		var bush := Node3D.new()
		bush.position = spot
		add_child(bush)
		_box(bush, "Bush", Vector3(1.6, 1.0, 1.0), Vector3.ZERO, Color(0.22, 0.55, 0.3), 0.3)
		_box(bush, "BushTop", Vector3(1.1, 0.5, 0.8), Vector3(0.0, 0.9, 0.0), Color(0.3, 0.68, 0.36), 0.2)
		var tag := Label3D.new()
		tag.text = "HIDE"
		tag.font_size = 48
		tag.pixel_size = 0.01
		tag.outline_size = 12
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.modulate = Color(0.7, 1.0, 0.75)
		tag.position = spot + Vector3(0.0, 1.9, 0.0)
		add_child(tag)
	for spot in HIDE_SPOTS:
		var d := ModelLoader.spawn("Interact_Dumpster")
		d.position = spot
		add_child(d)
		var label := Label3D.new()
		label.text = "HIDE"
		label.font_size = 48
		label.pixel_size = 0.01
		label.outline_size = 12
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.modulate = Color(0.7, 1.0, 0.75)
		label.position = spot + Vector3(0.0, 1.9, 0.0)
		add_child(label)


func _hide_spot_near() -> Variant:
	for spot in _all_spots():
		if Vector2(player.global_position.x - spot.x, player.global_position.z - spot.z).length() < 1.6:
			return spot
	return null


func _check_hiding(delta: float) -> void:
	_hide_msg_cooldown = maxf(_hide_msg_cooldown - delta, 0.0)
	if _hiding:
		player.global_position = _hide_pos
		_hint.text = "HIDING  -  E / SPACE to come out"
		return
	if driving:
		_hide_hold = 0.0
		return
	var spot: Variant = _hide_spot_near()
	if spot == null:
		_hide_hold = 0.0
		return
	if _hint.text == "":
		_hint.text = "HOLD E  hide here"
	if Input.is_physical_key_pressed(KEY_E):
		_hide_hold += delta
		if _hide_hold > 0.5:
			_hide_hold = 0.0
			if pursuit != null and pursuit.is_active() and not pursuit.can_hide():
				if _hide_msg_cooldown <= 0.0:
					EventManager.announcement.emit("They can see you!  Get out of sight first")
					_hide_msg_cooldown = 2.0
			else:
				_enter_hide(spot as Vector3)
	else:
		_hide_hold = 0.0


func _enter_hide(spot: Vector3) -> void:
	_hiding = true
	_hide_pos = spot
	player.visible = false
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.collision_layer = 0
	player.global_position = spot
	if pursuit != null and pursuit.is_active():
		pursuit.start_hiding()


func _leave_hide() -> void:
	_hiding = false
	if pursuit != null:
		pursuit.stop_hiding()
	player.global_position = _hide_pos + Vector3(1.9, 0.0, 0.0)
	player.visible = true
	player.process_mode = Node.PROCESS_MODE_INHERIT
	player.collision_layer = 1
	player.velocity = Vector3.ZERO
	_hide_hold = -1.0


func _on_found() -> void:
	EventManager.announcement.emit("FOUND!  They pulled you out of the dumpster")
	_leave_hide()


func _door_front(id: StringName, distance: float) -> Vector3:
	var b: Dictionary = BUILDINGS[id]
	var rect: Rect2 = b["rect"]
	var z: float = rect.end.y if int(b["face"]) > 0 else rect.position.y
	return Vector3(b["door_x"], 0.0, z + float(b["face"]) * distance)


## Pedestrians on the sidewalks. The car can knock them over (cartoon tumble, they get up again).
func _spawn_pedestrians() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var layer := Node3D.new()
	layer.name = "Pedestrians"
	add_child(layer)
	var segments: Array = []
	var cross_x := [20.5, 34.5, 63.0, 77.0, 100.0, 127.0, 160.0]
	# along the streets, on both sidewalks, between the side streets
	for hz: float in ROADS_H:
		for z in [hz - 4.8, hz + 4.8]:
			var from_x := 1.0
			for vx: float in ROADS_V + [SIZE.x + 4.0]:
				var to_x := minf(vx - 4.0, SIZE.x - 1.0)
				if to_x - from_x > 6.0:
					segments.append([Vector3(from_x, 0, z), Vector3(to_x, 0, z)])
				from_x = vx + 4.0
		for cx: float in cross_x:
			segments.append([Vector3(cx, 0, hz - 5.2), Vector3(cx, 0, hz + 5.2)]) # crossings: watch out
	# along the side streets
	for vx: float in ROADS_V:
		for x in [vx - 4.2, vx + 4.2]:
			var from_z := 2.0
			for hz: float in ROADS_H + [SIZE.y + 6.0]:
				var to_z := minf(hz - 5.2, SIZE.y - 2.0)
				if to_z - from_z > 6.0:
					segments.append([Vector3(x, 0, from_z), Vector3(x, 0, to_z)])
				from_z = hz + 5.2
	# keep it lively but light: about 60 walkers
	segments.shuffle() if false else null
	var keep := 0
	for seg in segments:
		keep += 1
		if keep % 2 == 0:
			continue
		if _walk_blocked(seg[0], seg[1]):
			continue # that path runs through a building
		for i in 1:
			var ped := Pedestrian3D.new()
			layer.add_child(ped)
			ped.setup(Pedestrian3D.MODELS[rng.randi() % Pedestrian3D.MODELS.size()], seg[0], seg[1], rng.randf(), rng.randf_range(1.0, 1.8))
			ped.car = car
			pedestrians.append(ped)


## True when walking from a to b would go through a building or off the map.
func _walk_blocked(a: Vector3, b: Vector3) -> bool:
	var steps := int(a.distance_to(b) / 0.8) + 1
	for i in steps + 1:
		var p := a.lerp(b, float(i) / float(steps))
		if blocked_for_foot(Vector2(p.x, p.z), 0.35):
			return true
	return false


func _hit_pedestrians() -> void:
	if absf(car.speed) < 3.0:
		return
	var forward := car.forward() * signf(car.speed)
	for ped in pedestrians:
		if ped.knocked:
			continue
		var d := Vector2(ped.global_position.x - car.global_position.x, ped.global_position.z - car.global_position.z)
		if d.length() < 1.45:
			ped.knock_down(Vector3(forward.x + d.x * 0.3, 0.0, forward.z + d.y * 0.3))
			car.speed *= 0.93
			_popup("OOF!", ped.global_position + Vector3(0, 2.4, 0))


func _popup(text: String, pos: Vector3) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 60
	label.pixel_size = 0.008
	label.modulate = Color(1.0, 0.9, 0.4)
	label.outline_size = 14
	label.outline_modulate = Color(0.2, 0.1, 0.1)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 7
	add_child(label)
	label.global_position = pos
	var tw := label.create_tween().set_parallel(true)
	tw.tween_property(label, "global_position:y", pos.y + 1.0, 0.9)
	tw.tween_property(label, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tw.chain().tween_callback(label.queue_free)


func _build_minimap() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.96, 0.87)
	style.border_color = Color(1.0, 0.6, 0.18)
	style.set_border_width_all(4)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(6)
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 6
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.position = Vector2(-16, -16)
	layer.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	panel.add_child(col)
	_minimap = MiniMap.new()
	_minimap.world = self
	col.add_child(_minimap)
	_car_label = Label.new()
	_car_label.add_theme_font_size_override("font_size", 14)
	_car_label.add_theme_color_override("font_color", Color(0.33, 0.2, 0.14))
	_car_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_car_label)
	_car_bar = ProgressBar.new()
	_car_bar.show_percentage = false
	_car_bar.custom_minimum_size = Vector2(0, 10)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.45, 0.85, 0.5)
	fill.set_corner_radius_all(5)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.3, 0.2, 0.18)
	back.set_corner_radius_all(5)
	_car_bar.add_theme_stylebox_override("fill", fill)
	_car_bar.add_theme_stylebox_override("background", back)
	col.add_child(_car_bar)
	_goal_label = Label.new()
	_goal_label.add_theme_font_size_override("font_size", 16)
	_goal_label.add_theme_color_override("font_color", Color(0.33, 0.2, 0.14))
	_goal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_goal_label)


## The taxi takes you home. During a chase that is an escape: the loot is yours.
func take_taxi_home() -> void:
	Campaign.car_pos = car.global_position
	Campaign.car_yaw = car.rotation.y
	if pursuit != null and pursuit.is_active():
		pursuit.cleanup()
		Campaign.end_pursuit(true)
	set_physics_process(false)
	Campaign.go_home()


func _on_lost_them() -> void:
	if _hiding:
		_leave_hide()
	_apply_look()
	EventManager.announcement.emit("You lost them!  The loot is yours")
	Sfx.play("escaped", -2.0)
	pursuit.cleanup()
	Campaign.end_pursuit(true)


func _on_busted() -> void:
	EventManager.announcement.emit("BUSTED!  They got you")
	Sfx.play("busted", -2.0)
	set_physics_process(false)
	await get_tree().create_timer(1.6).timeout
	pursuit.cleanup()
	Campaign.end_pursuit(false)


## Top of the screen while the police are after you: WANTED, how close they are, and the "caught" bar.
func _build_chase_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 7
	add_child(layer)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.98, 0.9, 0.9)
	style.border_color = Color(0.9, 0.2, 0.25)
	style.set_border_width_all(5)
	style.set_corner_radius_all(20)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.position = Vector2(0, 12)
	panel.scale = Vector2(0.8, 0.8)
	panel.pivot_offset = Vector2(150, 0)
	panel.name = "ChasePanel"
	panel.visible = false
	layer.add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(300, 0)
	col.add_theme_constant_override("separation", 4)
	panel.add_child(col)
	_wanted_label = Label.new()
	_wanted_label.add_theme_font_size_override("font_size", 22)
	_wanted_label.add_theme_color_override("font_color", Color(0.75, 0.1, 0.15))
	_wanted_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_wanted_label)
	_wanted_bar = ProgressBar.new()
	_wanted_bar.max_value = 1.0
	_wanted_bar.show_percentage = false
	_wanted_bar.custom_minimum_size = Vector2(0, 14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.95, 0.25, 0.3)
	fill.set_corner_radius_all(7)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.3, 0.2, 0.18)
	back.set_corner_radius_all(7)
	_wanted_bar.add_theme_stylebox_override("fill", fill)
	_wanted_bar.add_theme_stylebox_override("background", back)
	col.add_child(_wanted_bar)


func _update_chase_hud() -> void:
	var panel := _wanted_label.get_parent().get_parent() as Control
	var on := pursuit != null and pursuit.is_active()
	panel.visible = on
	if not on:
		return
	var stars := "*".repeat(1 + int(Difficulty.LEVELS.keys().find(Campaign.pursuit_level)))
	_wanted_label.text = "WANTED  %s\nNearest car: %d m\n%s\n%s" % [stars, int(minf(pursuit.nearest_distance(), 999.0)), pursuit.status(), phone.hud_line()]
	_wanted_bar.value = pursuit.caught
	panel.modulate = Color(1, 1, 1, 0.8 + 0.2 * sin(Time.get_ticks_msec() / 120.0))


func _build_hint() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hint = Label.new()
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.position = Vector2(-160, -80)
	_hint.custom_minimum_size = Vector2(320, 0)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 28)
	_hint.add_theme_color_override("font_color", Color.WHITE)
	_hint.add_theme_constant_override("outline_size", 10)
	_hint.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.05))
	layer.add_child(_hint)


# --- building the city -------------------------------------------------------------------------

func _box(parent: Node3D, box_name: String, size: Vector3, base: Vector3, color: Color, bevel: float = 0.05, solid: bool = false) -> Node3D:
	if not solid:
		var mi := PlaceholderFactory.box(parent, box_name, size, base, color, bevel)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if size.y < 0.3 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		return mi
	var body := StaticBody3D.new()
	body.name = box_name
	body.collision_layer = Station3D.LAYER_WORLD
	body.collision_mask = 0
	body.position = Vector3(base.x, 0.0, base.z)
	parent.add_child(body)
	PlaceholderFactory.box(body, "Mesh", size, Vector3(0, base.y, 0), color, bevel)
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	shape.shape = bs
	shape.position = Vector3(0.0, base.y + size.y * 0.5, 0.0)
	body.add_child(shape)
	return body


# --- facade / street dressing helpers (graphics round 2: code-only, no colliders on decoration) ---

const WIN_GLASS := Color(0.55, 0.78, 0.94)
const WIN_LIT := Color(1.0, 0.82, 0.45)
const TRIM_WHITE := Color(0.98, 0.96, 0.9)
const LAMP_TEAL := Color(0.16, 0.34, 0.36)
const SHOP_IDS := [&"mall", &"supermarket", &"clothes", &"restaurant_main", &"pub_duck", &"pub_anchor",
	&"pizza", &"sushi", &"burger", &"diner", &"corner_store", &"market_south", &"coffee_house",
	&"pharmacy", &"costume", &"broker", &"gun_shop", &"car_dealer"]
const FORMAL_IDS := [&"city_bank", &"downtown_bank", &"agency", &"police", &"hospital", &"hotel", &"casino"]
const GARAGE_IDS := [&"garage", &"quick_lube", &"speedy_garage", &"fire_station"]

## Landmark buildings with Meshy models (Phase B, 2026-12-20): building id -> model file in assets/models.
## The model replaces the code shell; colliders, door triggers and signs stay code.
## If the GLB is missing the old code building renders (fallback).
const LANDMARK_MODELS := {&"home": "Bld_home", &"city_bank": "Bld_bank", &"mall": "Bld_mall",
	&"casino": "Bld_casino", &"police": "Bld_police", &"hospital": "Bld_hospital", &"hotel": "Bld_hotel",
	&"car_dealer": "Bld_dealer", &"garage": "Bld_garage", &"gun_shop": "Bld_gunshop"}
## Yaw (degrees) that brings each model's front to +Z, checked in a lineup render: all face +Z already
## except the dealer, whose glass showroom front faces -X and whose modelled door is on a plain
## side face; the glass front goes to the street and a code door is drawn on it at the mat (below).
const LANDMARK_YAW := {"Bld_dealer": 90.0}
## Fix round (2026-12-20): per-building display size (width, height, depth) chosen near the concept
## proportions instead of squashing/stretching to the old code rect+height. Landmarks may stand taller
## than the code building and narrower than the lot; the front is aligned to the street wall so doors,
## mats and triggers still line up. [size, front_out, x_off]: front_out pushes the facade past the wall
## line (casino/police facades sit back inside their model AABB, behind steps/plinth), x_off shifts the
## model sideways so its door lands on the door_x mat.
const LANDMARK_FIT := {
	&"home": [Vector3(10.0, 5.6, 8.0), 0.0, 0.0],
	&"city_bank": [Vector3(11.0, 6.4, 9.8), 0.0, 0.0],
	&"mall": [Vector3(10.0, 5.0, 6.6), 0.0, 0.0],
	&"casino": [Vector3(10.0, 7.0, 8.8), 0.5, 0.0],
	&"police": [Vector3(16.5, 7.2, 9.8), 0.45, 0.0],
	&"hospital": [Vector3(19.0, 6.6, 11.0), 0.0, 0.0],
	&"hotel": [Vector3(6.4, 10.5, 6.0), 0.0, 0.0],
	&"car_dealer": [Vector3(9.0, 4.0, 6.4), 0.1, 0.0],
	&"garage": [Vector3(8.6, 4.9, 8.4), 0.0, 0.0],
	&"gun_shop": [Vector3(9.0, 5.4, 7.4), 0.0, 0.0],
}


## Spawn the Meshy shell for a landmark building at its LANDMARK_FIT display size, front facing the
## street (face +1 = front to +Z, -1 = front to -Z) and aligned to the street wall. Returns a Dictionary
## {height, center, size, front_out} for sign/plinth placement, or {} when there is no model file.
func _add_landmark_model(root: Node3D, id: StringName, rect: Rect2, face: float) -> Dictionary:
	if not LANDMARK_MODELS.has(id):
		return {}
	var model_name: String = LANDMARK_MODELS[id]
	var path := "res://assets/models/%s.glb" % model_name
	if not ResourceLoader.exists(path):
		return {}
	var scene := load(path) as PackedScene
	if scene == null:
		return {}
	var node := scene.instantiate() as Node3D
	if node == null:
		return {}
	var wrap := Node3D.new()
	wrap.name = "LandmarkModel"
	root.add_child(wrap)
	node.rotation.y = deg_to_rad(float(LANDMARK_YAW.get(model_name, 0.0)) + (0.0 if face > 0.0 else 180.0))
	wrap.add_child(node)
	# Measure the rotated model, then scale to the display size and sit it on the ground.
	var aabb := AABB()
	var first := true
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var a: AABB = node.transform * (m.transform * m.get_aabb())
		aabb = a if first else aabb.merge(a)
		first = false
	if first or aabb.size.x <= 0.0 or aabb.size.y <= 0.0 or aabb.size.z <= 0.0:
		wrap.queue_free()
		return {}
	var fit: Array = LANDMARK_FIT.get(id, [Vector3(rect.size.x, 4.0, rect.size.y), 0.0, 0.0])
	var size: Vector3 = fit[0]
	var front_out: float = fit[1]
	var x_off: float = fit[2]
	var c := rect.get_center()
	var wall_z: float = rect.end.y if face > 0.0 else rect.position.y
	# Front AABB edge on the street wall line (plus front_out), centred on the lot (plus x_off).
	var centre := Vector3(c.x + x_off, 0.0, wall_z + face * (front_out - size.z * 0.5))
	wrap.scale = Vector3(size.x / aabb.size.x, size.y / aabb.size.y, size.z / aabb.size.z)
	wrap.position = Vector3(centre.x - aabb.get_center().x * wrap.scale.x,
		-aabb.position.y * wrap.scale.y, centre.z - aabb.get_center().z * wrap.scale.z)
	return {"height": size.y, "center": centre, "size": size, "front_out": front_out}


## A decorative box on a wall. `wall` is a point on the wall surface, `dir` the outward normal (axis aligned),
## `along` the offset along the wall, `off` how far the box centre sits out from the wall. Never casts a shadow:
## the building behind it already does, and hundreds of tiny casters would slow the shadow pass.
func _wall_box(parent: Node3D, part_name: String, wall: Vector3, dir: Vector2, along: float, base_y: float,
		off: float, tangent_len: float, height: float, depth: float, color: Color, bevel: float = 0.03,
		emission: float = 0.0) -> MeshInstance3D:
	var tangent := Vector2(-dir.y, dir.x)
	var centre := Vector2(wall.x, wall.z) + tangent * along + dir * off
	var size := Vector3(tangent_len, height, depth) if dir.y != 0.0 else Vector3(depth, height, tangent_len)
	var mi := PlaceholderFactory.box(parent, part_name, size, Vector3(centre.x, base_y, centre.y), color, bevel, emission)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 90.0
	mi.visibility_range_end_margin = 8.0
	return mi


## One framed window on a wall: white frame, glass (some warm-lit), sill in the accent colour.
## detail 0 = plain (filler), 1 = cross mullions (named buildings), 2 = shutters + flower box (houses).
func _facade_window(parent: Node3D, wall: Vector3, dir: Vector2, base_y: float, accent: Color, lit: bool, detail: int) -> void:
	_wall_box(parent, "WinFrame", wall, dir, 0.0, base_y, 0.05, 1.24, 1.14, 0.1, TRIM_WHITE, 0.04)
	_wall_box(parent, "WinGlass", wall, dir, 0.0, base_y + 0.1, 0.07, 1.04, 0.94, 0.12,
		WIN_LIT if lit else WIN_GLASS, 0.03, 0.85 if lit else 0.18)
	if detail >= 1:
		_wall_box(parent, "WinMullionV", wall, dir, 0.0, base_y + 0.1, 0.09, 0.07, 0.94, 0.14, TRIM_WHITE, 0.01)
	_wall_box(parent, "WinSill", wall, dir, 0.0, base_y - 0.1, 0.13, 1.42, 0.1, 0.26, accent, 0.03)
	if detail >= 2:
		for side in [-1.0, 1.0]:
			_wall_box(parent, "Shutter", wall, dir, side * 0.84, base_y + 0.02, 0.04, 0.3, 1.1, 0.07, accent, 0.02)
		if base_y < 1.6:
			_wall_box(parent, "FlowerBox", wall, dir, 0.0, base_y - 0.38, 0.2, 1.2, 0.24, 0.3, accent.darkened(0.3), 0.04)
			_wall_box(parent, "FlowerBush", wall, dir, 0.0, base_y - 0.16, 0.2, 1.1, 0.2, 0.26, Color(0.3, 0.66, 0.34), 0.08)
			_wall_box(parent, "Flowers", wall, dir, 0.0, base_y + 0.02, 0.24, 0.95, 0.09, 0.16,
				Color(0.96, 0.45, 0.6) if lit else Color(0.98, 0.8, 0.3), 0.03)


## A wide shopfront pane with a warm interior and little shelf silhouettes.
func _shop_window(parent: Node3D, wall: Vector3, dir: Vector2, width: float, accent: Color) -> void:
	_wall_box(parent, "ShopFrame", wall, dir, 0.0, 0.5, 0.05, width + 0.22, 1.56, 0.1, TRIM_WHITE, 0.04)
	_wall_box(parent, "ShopGlass", wall, dir, 0.0, 0.6, 0.07, width, 1.36, 0.12, Color(1.0, 0.9, 0.66), 0.03, 0.4)
	for frac in [-0.25, 0.25]:
		_wall_box(parent, "ShopMullion", wall, dir, frac * width, 0.6, 0.09, 0.08, 1.36, 0.14, TRIM_WHITE, 0.01)
	_wall_box(parent, "ShopSill", wall, dir, 0.0, 0.38, 0.14, width + 0.34, 0.12, 0.28, accent, 0.03)


## A sloped toy awning with a white valance, centred on the wall point.
func _awning(parent: Node3D, wall: Vector3, dir: Vector2, width: float, color: Color, y: float = 2.52) -> void:
	var slab := _wall_box(parent, "Awning", wall, dir, 0.0, y, 0.55, width, 0.08, 1.15, color, 0.03)
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if dir.y != 0.0:
		slab.rotation.x = dir.y * 0.38
	else:
		slab.rotation.z = -dir.x * 0.38
	_wall_box(parent, "AwningValance", wall, dir, 0.0, y - 0.44, 1.04, width, 0.3, 0.06, TRIM_WHITE, 0.02)


## Door with frame, lit door-window, knob and steps. Formal buildings get pillars and a pediment instead of an awning.
func _door_detail(parent: Node3D, wall: Vector3, dir: Vector2, accent: Color, door_color: Color, formal: bool,
		with_awning: bool = true) -> void:
	_wall_box(parent, "DoorFrame", wall, dir, 0.0, 0.0, 0.06, 1.94, 2.62, 0.12, TRIM_WHITE, 0.04)
	_wall_box(parent, "Door", wall, dir, 0.0, 0.0, 0.1, 1.5, 2.34, 0.16, door_color, 0.04)
	_wall_box(parent, "DoorGlass", wall, dir, 0.0, 1.42, 0.14, 0.72, 0.68, 0.1, WIN_LIT, 0.03, 0.55)
	_wall_box(parent, "DoorKnob", wall, dir, 0.55, 1.02, 0.2, 0.13, 0.13, 0.1, Color(0.98, 0.82, 0.3), 0.04, 0.3)
	_wall_box(parent, "Step", wall, dir, 0.0, 0.07, 0.52, 2.05, 0.09, 0.85, Color(0.86, 0.84, 0.8), 0.02)
	if formal:
		for side in [-1.0, 1.0]:
			_wall_box(parent, "Pillar", wall, dir, side * 1.38, 0.0, 0.38, 0.34, 2.9, 0.34, TRIM_WHITE, 0.05)
			_wall_box(parent, "PillarCap", wall, dir, side * 1.38, 2.9, 0.38, 0.48, 0.18, 0.48, accent, 0.03)
		_wall_box(parent, "Pediment", wall, dir, 0.0, 3.08, 0.42, 3.5, 0.28, 0.95, accent, 0.05)
	elif with_awning:
		_awning(parent, wall, dir, 2.6, accent)


## A planter with a round bush and a strip of flowers. No collider: it sits against a wall or on the curb edge.
func _planter(parent: Node3D, pos: Vector3, _accent: Color, variant: int, wide: float = 0.95) -> void:
	var pot := PlaceholderFactory.box(parent, "Planter", Vector3(wide, 0.42, 0.6), pos, Color(0.78, 0.45, 0.32), 0.05)
	pot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bush := PlaceholderFactory.box(parent, "PlanterBush", Vector3(wide - 0.08, 0.48, 0.52),
		pos + Vector3(0, 0.36, 0), Color(0.28, 0.64, 0.32) if variant % 2 == 0 else Color(0.36, 0.72, 0.36), 0.2)
	bush.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var blooms := PlaceholderFactory.box(parent, "PlanterFlowers", Vector3(wide - 0.3, 0.12, 0.34),
		pos + Vector3(0, 0.78, 0), [Color(0.96, 0.45, 0.6), Color(0.98, 0.8, 0.3), Color(0.95, 0.5, 0.35)][variant % 3], 0.05)
	blooms.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## True when p is inside a building or a filler lot (so a wall face looking at p is hidden).
func _point_in_solid(p: Vector2, for_facade: bool = false) -> bool:
	for id in BUILDINGS:
		if (BUILDINGS[id]["rect"] as Rect2).has_point(p):
			return true
	for lot: Rect2 in FILLER_LOTS:
		if for_facade and minf(lot.size.x, lot.size.y) < 3.5:
			continue # too thin to hold a filler block: the wall facing it is really exposed
		if lot.has_point(p):
			return true
	return false
func _build_ground() -> void:
	var ground := Node3D.new()
	ground.name = "Ground"
	add_child(ground)
	_box(ground, "Grass", Vector3(SIZE.x + 6, 0.3, SIZE.y + 6), Vector3(SIZE.x * 0.5, -0.3, SIZE.y * 0.5), Color(0.46, 0.74, 0.34), 0.05)
	var sidewalk := Color(0.6, 0.58, 0.55)
	var asphalt := Color(0.3, 0.3, 0.35)
	var roads := road_rects()
	# sidewalks first, then the vertical asphalt, then the horizontal asphalt on top so the crossings are clean
	for road in roads:
		var c := road.get_center()
		if road.size.x > road.size.y:
			_box(ground, "Sidewalk", Vector3(road.size.x, 0.06, road.size.y + SIDEWALK * 2.0), Vector3(c.x, 0.0, c.y), sidewalk, 0.02)
		else:
			_box(ground, "Sidewalk", Vector3(road.size.x + SIDEWALK * 2.0, 0.06, road.size.y), Vector3(c.x, 0.0, c.y), sidewalk, 0.02)
	for road in roads:
		if road.size.x < road.size.y:
			_box(ground, "AsphaltV", Vector3(road.size.x, 0.08, road.size.y), Vector3(road.get_center().x, 0.0, road.get_center().y), asphalt, 0.02)
	for road in roads:
		if road.size.x > road.size.y:
			_box(ground, "AsphaltH", Vector3(road.size.x, 0.09, road.size.y), Vector3(road.get_center().x, 0.0, road.get_center().y), asphalt, 0.02)
	# lane markings (not across the crossings)
	for hz: float in ROADS_H:
		var x := 1.0
		while x < SIZE.x:
			if not _on_v_road(x, 1.0):
				_box(ground, "Lane", Vector3(2.0, 0.1, 0.18), Vector3(x, 0.0, hz), Color(0.95, 0.82, 0.3), 0.01)
			x += 4.0
	for vx: float in ROADS_V:
		var z := 1.0
		while z < SIZE.y:
			if not _on_h_road(z, 1.0):
				_box(ground, "Lane", Vector3(0.18, 0.1, 2.0), Vector3(vx, 0.0, z), Color(0.95, 0.82, 0.3), 0.01)
			z += 4.0
	# white edge lines along both kerbs, broken at the crossings
	var edge := Color(0.92, 0.92, 0.88)
	for hz: float in ROADS_H:
		var bounds := [0.0]
		for vx: float in ROADS_V:
			bounds.append(vx - ROAD_WIDTH * 0.5 - 0.4)
			bounds.append(vx + ROAD_WIDTH * 0.5 + 0.4)
		bounds.append(SIZE.x)
		for i in range(0, bounds.size() - 1, 2):
			var seg_len: float = bounds[i + 1] - bounds[i]
			if seg_len < 2.0:
				continue
			for side in [-1.0, 1.0]:
				_box(ground, "EdgeLine", Vector3(seg_len, 0.105, 0.14),
					Vector3((bounds[i] + bounds[i + 1]) * 0.5, 0.0, hz + side * 2.72), edge, 0.01)
	for vx: float in ROADS_V:
		var bounds := [0.0]
		for hz: float in ROADS_H:
			bounds.append(hz - ROAD_WIDTH * 0.5 - 0.4)
			bounds.append(hz + ROAD_WIDTH * 0.5 + 0.4)
		bounds.append(SIZE.y)
		for i in range(0, bounds.size() - 1, 2):
			var seg_len: float = bounds[i + 1] - bounds[i]
			if seg_len < 2.0:
				continue
			for side in [-1.0, 1.0]:
				_box(ground, "EdgeLine", Vector3(0.14, 0.1, seg_len),
					Vector3(vx + side * 2.72, 0.0, (bounds[i] + bounds[i + 1]) * 0.5), edge, 0.01)
	# zebra crossings on all four arms of every intersection
	for vx: float in ROADS_V:
		for hz: float in ROADS_H:
			for arm_x in [vx - 5.0, vx + 5.0]:
				if arm_x < 2.0 or arm_x > SIZE.x - 2.0:
					continue
				for i in 3:
					_box(ground, "Crosswalk", Vector3(0.52, 0.115, 5.0),
						Vector3(arm_x - 0.85 + i * 0.85, 0.0, hz), edge, 0.01)
			for arm_z in [hz - 5.0, hz + 5.0]:
				if arm_z < 2.0 or arm_z > SIZE.y - 2.0:
					continue
				for i in 3:
					_box(ground, "Crosswalk", Vector3(5.0, 0.11, 0.52),
						Vector3(vx, 0.0, arm_z - 0.85 + i * 0.85), edge, 0.01)

	# Sidewalk paving seams, manholes and asphalt patches: the ground stops looking
	# like one flat slab. All decoration, culled past 90 m like the facade dressing.
	var seam := Color(0.48, 0.46, 0.44)
	for hz: float in ROADS_H:
		for side in [-1.0, 1.0]:
			var sx := 2.0
			while sx < SIZE.x:
				if not _on_v_road(sx, 2.0):
					var s1 := _box(ground, "Seam", Vector3(0.09, 0.075, SIDEWALK - 0.4),
						Vector3(sx, 0.0, hz + side * (ROAD_WIDTH * 0.5 + SIDEWALK * 0.5)), seam, 0.01)
					(s1 as MeshInstance3D).visibility_range_end = 90.0
					(s1 as MeshInstance3D).visibility_range_end_margin = 8.0
				sx += 4.0
	for vx: float in ROADS_V:
		for side in [-1.0, 1.0]:
			var sz := 2.0
			while sz < SIZE.y:
				if not _on_h_road(sz, 2.0):
					var s2 := _box(ground, "Seam", Vector3(SIDEWALK - 0.4, 0.075, 0.09),
						Vector3(vx + side * (ROAD_WIDTH * 0.5 + SIDEWALK * 0.5), 0.0, sz), seam, 0.01)
					(s2 as MeshInstance3D).visibility_range_end = 90.0
					(s2 as MeshInstance3D).visibility_range_end_margin = 8.0
				sz += 4.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 26:
		var on_h := i % 2 == 0
		var px := rng.randf_range(4.0, SIZE.x - 4.0)
		var pz: float = ROADS_H[rng.randi_range(0, ROADS_H.size() - 1)] + rng.randf_range(-1.8, 1.8)
		if not on_h:
			px = ROADS_V[rng.randi_range(0, ROADS_V.size() - 1)] + rng.randf_range(-1.8, 1.8)
			pz = rng.randf_range(4.0, SIZE.y - 4.0)
		var patch := _box(ground, "Patch", Vector3(rng.randf_range(1.4, 2.6), 0.095, rng.randf_range(1.0, 1.8)),
			Vector3(px, 0.0, pz), Color(0.26, 0.26, 0.3), 0.02)
		(patch as MeshInstance3D).visibility_range_end = 90.0
		(patch as MeshInstance3D).visibility_range_end_margin = 8.0
	for i in 18:
		var mx := rng.randf_range(4.0, SIZE.x - 4.0)
		var mz: float = ROADS_H[rng.randi_range(0, ROADS_H.size() - 1)] + rng.randf_range(-2.0, 2.0)
		var hole := MeshInstance3D.new()
		hole.name = "Manhole"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.42
		cyl.bottom_radius = 0.42
		cyl.height = 0.11
		hole.mesh = cyl
		hole.material_override = PlaceholderFactory.mat(Color(0.2, 0.2, 0.23))
		hole.position = Vector3(mx, 0.055, mz)
		hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hole.visibility_range_end = 90.0
		hole.visibility_range_end_margin = 8.0
		ground.add_child(hole)
	# Two-tone grass patches so the green is not one flat colour either.
	for i in 40:
		var gx := rng.randf_range(2.0, SIZE.x - 2.0)
		var gz := rng.randf_range(2.0, SIZE.y - 2.0)
		if _on_h_road(gz, 5.5) or _on_v_road(gx, 5.5) or _point_in_solid(Vector2(gx, gz)):
			continue
		var gp := _box(ground, "GrassPatch", Vector3(rng.randf_range(2.5, 5.0), 0.04, rng.randf_range(2.0, 4.0)),
			Vector3(gx, 0.0, gz), Color(0.4, 0.68, 0.3) if i % 2 == 0 else Color(0.52, 0.78, 0.38), 0.02)
		(gp as MeshInstance3D).visibility_range_end = 90.0
		(gp as MeshInstance3D).visibility_range_end_margin = 8.0


## Rectangles you cannot walk through or see through: the buildings and the filler lots.
func _solid_rects() -> Array[Rect2]:
	if _solid.is_empty():
		for id in BUILDINGS:
			_solid.append(BUILDINGS[id]["rect"])
		for lot: Rect2 in FILLER_LOTS:
			_solid.append(lot)
	return _solid


## True when there is no building between a and b (for the police to see you).
func line_clear(a: Vector3, b: Vector3) -> bool:
	var rects := _solid_rects()
	var d := Vector2(b.x - a.x, b.z - a.z)
	var steps := int(d.length() / 0.8)
	for i in range(1, steps):
		var p := Vector2(a.x, a.z) + d * (float(i) / float(steps))
		for r in rects:
			if r.has_point(p):
				return false
	return true


## True when a walker with this radius cannot stand at p (a building, or the edge of the map).
func blocked_for_foot(p: Vector2, radius: float) -> bool:
	if p.x < radius or p.y < radius or p.x > SIZE.x - radius or p.y > SIZE.y - radius:
		return true
	for r in _solid_rects():
		if r.grow(radius).has_point(p):
			return true
	return false


## A free place on a street where chasers (police cars, goons on foot) can appear: at least `min_d` m from `from` (so they
## come out of sight) and, if there is such a place, at most `max_d` m (so they arrive soon). Cars are tested against the real
## colliders (a random filler building can overlap the end of a street), people against the solid rectangles.
func pick_spawn_spot(from: Vector3, min_d: float, max_d: float, for_car: bool) -> Vector3:
	var near: Array[Vector3] = []
	var far: Array[Vector3] = []
	for p in _street_points():
		var d := Vector2(p.x - from.x, p.z - from.z).length()
		if d < min_d or not _spawn_free(p, for_car):
			continue
		if d <= max_d:
			near.append(p)
		else:
			far.append(p)
	if not near.is_empty():
		return near.pick_random()
	if not far.is_empty():
		far.sort_custom(func(a: Vector3, b: Vector3) -> bool: return Vector2(a.x - from.x, a.z - from.z).length() < Vector2(b.x - from.x, b.z - from.z).length())
		return far[0]
	return Vector3(2.0, 0.0, float(ROADS_H[0]))


func _street_points() -> Array[Vector3]:
	if _street_pts.is_empty():
		for hz: float in ROADS_H:
			for x in range(4, int(SIZE.x) - 3, 6):
				_street_pts.append(Vector3(float(x), 0.0, hz))
		for vx: float in ROADS_V:
			for z in range(5, int(SIZE.y) - 4, 6):
				_street_pts.append(Vector3(vx, 0.0, float(z)))
	return _street_pts


func _spawn_free(p: Vector3, for_car: bool) -> bool:
	if not for_car:
		return not blocked_for_foot(Vector2(p.x, p.z), 0.6)
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.2, 1.4, 3.2)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, p + Vector3(0.0, 0.9, 0.0))
	query.collision_mask = 2 # the world (buildings, props)
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _on_v_road(x: float, margin: float) -> bool:
	for vx: float in ROADS_V:
		if absf(x - vx) < ROAD_WIDTH * 0.5 + margin:
			return true
	return false


func _on_h_road(z: float, margin: float) -> bool:
	for hz: float in ROADS_H:
		if absf(z - hz) < ROAD_WIDTH * 0.5 + margin:
			return true
	return false


func _build_building(id: StringName) -> void:
	var b: Dictionary = BUILDINGS[id]
	var rect: Rect2 = b["rect"]
	var h: float = b["height"]
	var accent: Color = b["roof"]
	var wall_color: Color = b["color"]
	var variant := absi(String(id).hash())
	var is_shop := id in SHOP_IDS
	var is_formal := id in FORMAL_IDS
	var is_house := String(b["title"]) == "HOUSE" or String(id).begins_with("villa")
	var root := Node3D.new()
	root.name = String(id)
	add_child(root)
	var c := rect.get_center()
	var lm := _add_landmark_model(root, id, rect, float(b["face"]))
	var landmark := not lm.is_empty()
	var display_h: float = lm.get("height", h)
	# plinth at the foot (sized to the model footprint for landmarks, not the whole lot),
	# walls, white cornice under the roof, layered roof slab
	var plinth_size := Vector3(rect.size.x + 0.26, 0.55, rect.size.y + 0.26)
	var plinth_pos := Vector3(c.x, 0.0, c.y)
	if landmark:
		var lm_size: Vector3 = lm["size"]
		plinth_size = Vector3(lm_size.x + 0.3, 0.55, lm_size.z + 0.3)
		plinth_pos = lm["center"]
	var plinth := PlaceholderFactory.box(root, "Plinth", plinth_size, plinth_pos, wall_color.darkened(0.3), 0.04)
	plinth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var walls := _box(root, "Walls", Vector3(rect.size.x, h, rect.size.y), Vector3(c.x, 0.0, c.y), wall_color, 0.08, true)
	if landmark:
		(walls.get_node("Mesh") as MeshInstance3D).visible = false # collider stays, Meshy shell shows
	if not landmark:
		var cornice := PlaceholderFactory.box(root, "Cornice", Vector3(rect.size.x + 0.36, 0.3, rect.size.y + 0.36),
			Vector3(c.x, h - 0.32, c.y), TRIM_WHITE, 0.05)
		cornice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_box(root, "Roof", Vector3(rect.size.x + 0.5, 0.4, rect.size.y + 0.5), Vector3(c.x, h, c.y), accent, 0.1)
		if is_house:
			# Pitched prism roof over the slab so houses read as houses from the street.
			var prism := MeshInstance3D.new()
			prism.name = "PitchedRoof"
			var pm := PrismMesh.new()
			pm.size = Vector3(rect.size.x + 0.7, 1.35, rect.size.y + 0.7)
			pm.left_to_right = 0.5
			prism.mesh = pm
			prism.material_override = PlaceholderFactory.mat(accent)
			prism.position = Vector3(c.x, h + 0.4 + 0.675, c.y)
			prism.rotation.y = PI * 0.5
			root.add_child(prism)
			var ridge := PlaceholderFactory.box(root, "Ridge", Vector3(rect.size.x + 0.8, 0.16, 0.3),
				Vector3(c.x, h + 1.72, c.y), accent.darkened(0.25), 0.05)
			ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			_roof_prop(root, rect, h + 0.4, float(b["face"]), variant, is_house)
		# Floor band between storeys and corner pilasters: breaks up the flat box walls.
		if h > 4.4:
			var band := PlaceholderFactory.box(root, "FloorBand", Vector3(rect.size.x + 0.18, 0.22, rect.size.y + 0.18),
				Vector3(c.x, 2.62, c.y), wall_color.darkened(0.18), 0.03)
			band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for corner_x in [rect.position.x + 0.18, rect.end.x - 0.18]:
			var pil := PlaceholderFactory.box(root, "Pilaster", Vector3(0.36, h - 0.3, 0.36),
				Vector3(corner_x, 0.0, rect.end.y - 0.18 if float(b["face"]) > 0.0 else rect.position.y + 0.18),
				wall_color.lightened(0.12), 0.04)
			pil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# door, step and windows on the street side
	var face := float(b["face"])
	var wall_z: float = rect.end.y if face > 0.0 else rect.position.y
	var dx: float = b["door_x"]
	var dir := Vector2(0.0, face)
	var door_wall := Vector3(dx, 0.0, wall_z)
	var door_color := Color(0.45, 0.28, 0.18) if is_house else accent.darkened(0.3)
	if not landmark:
		_door_detail(root, door_wall, dir, accent, door_color, is_formal, not (is_shop and rect.size.x >= 7.5))
	elif id == &"car_dealer":
		# The model's own door is on its side face; draw the entrance on the glass front, on the mat.
		_door_detail(root, Vector3(dx, 0.0, wall_z + face * float(lm["front_out"])), dir, accent,
			Color(0.25, 0.45, 0.65), false, false)
	_box(root, "Mat", Vector3(2.2, 0.08, 0.9), Vector3(dx, 0.0, wall_z + face * 1.55), Color(0.85, 0.35, 0.3), 0.02)
	# a roll-up door for the garages and the fire station, on whichever side of the entrance has room
	var rollup_x := -999.0
	if id in GARAGE_IDS and not landmark:
		rollup_x = rect.position.x + 2.3 if dx - rect.position.x > rect.end.x - dx else rect.end.x - 2.3
		if absf(rollup_x - dx) > 2.6:
			var panel_color := Color(0.85, 0.25, 0.22) if id == &"fire_station" else Color(0.62, 0.66, 0.72)
			_wall_box(root, "RollupFrame", Vector3(rollup_x, 0.0, wall_z), dir, 0.0, 0.0, 0.05, 3.3, 2.6, 0.1, TRIM_WHITE, 0.04)
			_wall_box(root, "Rollup", Vector3(rollup_x, 0.0, wall_z), dir, 0.0, 0.05, 0.08, 3.0, 2.4, 0.12, panel_color, 0.03)
			for i in 3:
				_wall_box(root, "RollupSlat", Vector3(rollup_x, 0.0, wall_z), dir, 0.0, 0.62 + i * 0.58, 0.12,
					3.0, 0.09, 0.08, panel_color.darkened(0.3), 0.01)
		else:
			rollup_x = -999.0
	var rows: Array[float] = [1.25]
	if h > 4.4:
		rows.append(3.05)
	if h > 6.1:
		rows.append(4.85)
	var detail := 2 if is_house else 1
	# ground floor: wide warm shopfronts for shops, framed windows for the rest
	var shopfront := false
	if is_shop and rect.size.x >= 7.5 and not landmark:
		for side in [-1.0, 1.0]:
			var room: float = (dx - rect.position.x) if side < 0.0 else (rect.end.x - dx)
			if room > 3.4:
				var panel_w := minf(2.9, room - 1.9)
				var panel_x: float = dx + side * (1.25 + panel_w * 0.5)
				_shop_window(root, Vector3(panel_x, 0.0, wall_z), dir, panel_w, accent)
				shopfront = true
		if shopfront:
			_awning(root, Vector3(c.x, 0.0, wall_z), dir, rect.size.x - 0.9, accent, 2.62)
	var step := 2.7 if rect.size.x <= 11.0 else 3.2
	for row_i in (0 if landmark else rows.size()):
		if row_i == 0 and shopfront:
			continue
		var wx := rect.position.x + 1.4
		var col_i := 0
		while wx < rect.end.x - 1.0:
			var blocked := absf(wx - dx) <= 1.7 or (row_i == 0 and absf(wx - rollup_x) <= 2.0)
			if not blocked:
				var lit := (variant + col_i * 3 + row_i * 5) % 4 == 0
				_facade_window(root, Vector3(wx, 0.0, wall_z), dir, rows[row_i], accent, lit, detail)
			wx += step
			col_i += 1
	# windows on the side walls too, where the side is not hidden against a neighbour
	for side in ([] if landmark else [-1.0, 1.0]):
		var wall_x: float = rect.position.x if side < 0.0 else rect.end.x
		var probe: Vector2 = Vector2(wall_x + side * 1.9, c.y)
		if probe.x < 0.6 or probe.x > SIZE.x - 0.6 or _point_in_solid(probe, true):
			continue
		var side_dir := Vector2(side, 0.0)
		for row_i in rows.size():
			var wz := rect.position.y + 1.7
			var col_i := 0
			while wz < rect.end.y - 1.05:
				if absf(wz - wall_z) > 1.35:
					var lit := (variant + col_i * 7 + row_i * 3 + (1 if side > 0.0 else 0)) % 4 == 1
					_facade_window(root, Vector3(wall_x, 0.0, wz), side_dir, rows[row_i], accent, lit, 0)
				wz += 3.4
				col_i += 1
	# identity touches that read from down the street (the sign post stays untouched and readable)
	if id == &"hospital" and not landmark:
		_wall_box(root, "CrossV", door_wall, dir, 0.0, 3.62, 0.1, 0.36, 1.05, 0.12, Color(0.9, 0.22, 0.25), 0.03, 0.5)
		_wall_box(root, "CrossH", door_wall, dir, 0.0, 3.97, 0.1, 1.05, 0.36, 0.12, Color(0.9, 0.22, 0.25), 0.03, 0.5)
	elif id == &"police" and not landmark:
		_wall_box(root, "PoliceBand", Vector3(c.x, 0.0, wall_z), dir, 0.0, h - 0.85, 0.08,
			rect.size.x - 0.5, 0.42, 0.1, Color(0.18, 0.32, 0.85), 0.02, 0.35)
	elif (id == &"casino" and not landmark) or id == &"club_neon" or id == &"club_jazz":
		var neon := Color(0.98, 0.35, 0.75) if id != &"club_jazz" else Color(0.35, 0.75, 0.98)
		_wall_box(root, "NeonBand", Vector3(c.x, 0.0, wall_z), dir, 0.0, h - 0.82, 0.1,
			rect.size.x - 0.5, 0.2, 0.12, neon, 0.03, 1.6)
	# Big landmark letters high on the facade, readable from down the street.
	const BIG_SIGNS := {&"city_bank": "BANK", &"downtown_bank": "BANK", &"mall": "MALL",
		&"casino": "CASINO", &"police": "POLICE", &"hospital": "HOSPITAL", &"hotel": "HOTEL",
		&"car_dealer": "CARS", &"gun_shop": "GUNS", &"garage": "GARAGE"}
	if BIG_SIGNS.has(id):
		# Warm cream/gold letters matching the UI, rendered at double resolution (font 256 at half
		# pixel size = same world size, no pixelation), emboldened, clean dark outline plus a soft
		# drop-shadow copy behind. Centred on the building (model centre for landmarks), sitting
		# just above the roofline so the letters never cover the roof; code buildings keep them
		# high on the facade.
		var sign_font := FontVariation.new()
		sign_font.base_font = ThemeDB.fallback_font
		sign_font.variation_embolden = 0.55
		var sign_x: float = (lm["center"] as Vector3).x if landmark else c.x
		var sign_pos := Vector3(sign_x, display_h + 0.42, wall_z + face * (float(lm.get("front_out", 0.0)) + 0.3)) \
			if landmark else Vector3(c.x, h - 0.95, wall_z + face * 0.32)
		for layer in 2:
			var big := Label3D.new()
			big.name = "BigSign" if layer == 1 else "BigSignShadow"
			big.text = BIG_SIGNS[id]
			big.font = sign_font
			big.font_size = 256
			big.pixel_size = 0.0055
			big.outline_size = 26 if layer == 1 else 30
			big.outline_modulate = Color(0.23, 0.13, 0.06) if layer == 1 else Color(0.1, 0.06, 0.04, 0.55)
			big.modulate = (Color(1.0, 0.93, 0.72) if id != &"police" else Color(0.82, 0.9, 1.0)) \
				if layer == 1 else Color(0.1, 0.06, 0.04, 0.55)
			big.double_sided = false
			big.position = sign_pos if layer == 1 else sign_pos + Vector3(face * 0.07, -0.07, -face * 0.03)
			if face < 0.0:
				big.rotation.y = PI
			big.visibility_range_end = 130.0
			big.visibility_range_end_margin = 10.0
			root.add_child(big)
	# planters at the front corners, clear of the door and the sign post
	var post_x := dx + 2.6 if dx + 2.6 < rect.end.x - 0.4 else dx - 2.6
	for planter_x in [rect.position.x + 0.9, rect.end.x - 0.9]:
		if absf(planter_x - dx) > 2.1 and absf(planter_x - post_x) > 1.5 and absf(planter_x - rollup_x) > 2.1:
			_planter(root, Vector3(planter_x, 0.0, wall_z + face * 0.78), accent, variant + int(planter_x))
	# sign above the door, readable from the street, and an icon bubble that bobs
	# The name is on a sign planted in the ground on a post in front of the property, beside the door.
	var post_z := wall_z + face * 1.9
	var post := Node3D.new()
	post.name = "SignPost"
	post.position = Vector3(post_x, 0.0, post_z)
	if face < 0.0:
		post.rotation.y = PI
	root.add_child(post)
	PlaceholderFactory.box(post, "Post", Vector3(0.16, 1.1, 0.16), Vector3.ZERO, Color(0.35, 0.24, 0.16), 0.03)
	PlaceholderFactory.box(post, "Board", Vector3(3.4, 1.5, 0.12), Vector3(0.0, 1.0, 0.0), Color(0.2, 0.14, 0.1), 0.05)
	var sign_label := Label3D.new()
	sign_label.text = b["title"]
	sign_label.font_size = 44
	sign_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sign_label.width = 3.2 / 0.01
	sign_label.pixel_size = 0.01
	sign_label.outline_size = 10
	sign_label.outline_modulate = Color(0.1, 0.07, 0.05)
	sign_label.modulate = Color(1.0, 0.95, 0.75)
	sign_label.double_sided = false
	sign_label.position = Vector3(0.0, 1.75, 0.08)
	post.add_child(sign_label)
	var post_body := StaticBody3D.new()
	post_body.collision_layer = Station3D.LAYER_WORLD
	post_body.collision_mask = 0
	var post_shape := CollisionShape3D.new()
	var post_box := BoxShape3D.new()
	post_box.size = Vector3(0.3, 1.0, 0.3)
	post_shape.shape = post_box
	post_shape.position = Vector3(0.0, 0.5, 0.0)
	post_body.add_child(post_shape)
	post.add_child(post_body)
	_signs[id] = sign_label
	var icon := Sprite3D.new()
	icon.texture = Item3D.ICONS.get(b["icon"])
	icon.pixel_size = 0.012
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.shaded = false
	icon.no_depth_test = true
	icon.render_priority = 3
	icon.position = Vector3(dx, display_h + 1.8, wall_z + face * 0.5)
	root.add_child(icon)
	var tw := icon.create_tween().set_loops()
	tw.tween_property(icon, "position:y", display_h + 2.1, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(icon, "position:y", display_h + 1.8, 0.8).set_trans(Tween.TRANS_SINE)
	if Campaign.DESTINATIONS.has(id) and Campaign.DESTINATIONS[id].has("difficulty"):
		var level := Difficulty.get_level(Campaign.DESTINATIONS[id]["difficulty"])
		sign_label.text = "%s\n(%s)" % [b["title"], level["name"]]
		sign_label.modulate = level["color"].lightened(0.5)
	var locked := Campaign.door_locked_reason(id)
	if locked != "":
		sign_label.text = "%s\n(%s)" % [b["title"], locked]
		sign_label.modulate = Color(1.0, 0.6, 0.55)
	_doors[id] = Vector3(dx, 0.0, wall_z + face * 0.8)
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.name != "Walls" and mi.name != "Roof" and mi.name != "Mesh":
			mi.visibility_range_end = 90.0
			mi.visibility_range_end_margin = 8.0
	sign_label.visibility_range_end = 90.0
	sign_label.visibility_range_end_margin = 8.0


## One small rooftop extra so the roofs are not bare slabs: AC unit, chimney, water tank, vent or skylight.
## Sits at the back of the roof (away from the street face) and stays low.
func _roof_prop(parent: Node3D, rect: Rect2, roof_y: float, face: float, variant: int, is_house: bool) -> void:
	var back_z: float = rect.position.y + 1.25 if face > 0.0 else rect.end.y - 1.25
	var px := rect.position.x + rect.size.x * (0.24 if variant % 2 == 0 else 0.76)
	var kind := variant % 5
	if is_house:
		kind = 1 # houses get a chimney
	match kind:
		0: # AC unit with a dark fan on top
			_box(parent, "RoofAC", Vector3(1.15, 0.62, 0.95), Vector3(px, roof_y, back_z), Color(0.72, 0.75, 0.8), 0.05)
			var fan := PlaceholderFactory.box(parent, "RoofACFan", Vector3(0.85, 0.08, 0.65),
				Vector3(px, roof_y + 0.62, back_z), Color(0.35, 0.38, 0.44), 0.02)
			fan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		1: # chimney
			_box(parent, "Chimney", Vector3(0.52, 0.95, 0.52), Vector3(px, roof_y, back_z), Color(0.72, 0.38, 0.3), 0.04)
			var cap := PlaceholderFactory.box(parent, "ChimneyCap", Vector3(0.66, 0.14, 0.66),
				Vector3(px, roof_y + 0.95, back_z), Color(0.5, 0.28, 0.22), 0.03)
			cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		2: # water tank on little legs, only where the roof is big enough
			if rect.size.x > 5.0 and rect.size.y > 5.0:
				for leg_x in [-0.38, 0.38]:
					_box(parent, "TankLeg", Vector3(0.12, 0.55, 0.12), Vector3(px + leg_x, roof_y, back_z), Color(0.45, 0.34, 0.24), 0.02)
				var tank := MeshInstance3D.new()
				tank.name = "WaterTank"
				var cyl := CylinderMesh.new()
				cyl.top_radius = 0.58
				cyl.bottom_radius = 0.58
				cyl.height = 0.95
				cyl.radial_segments = 12
				tank.mesh = cyl
				tank.material_override = PlaceholderFactory.mat(Color(0.62, 0.46, 0.32))
				tank.position = Vector3(px, roof_y + 0.55 + 0.475, back_z)
				parent.add_child(tank)
				var lid := MeshInstance3D.new()
				lid.name = "WaterTankLid"
				var cone := CylinderMesh.new()
				cone.top_radius = 0.06
				cone.bottom_radius = 0.68
				cone.height = 0.42
				cone.radial_segments = 12
				lid.mesh = cone
				lid.material_override = PlaceholderFactory.mat(Color(0.5, 0.3, 0.24))
				lid.position = Vector3(px, roof_y + 1.5 + 0.21, back_z)
				parent.add_child(lid)
			else:
				_box(parent, "RoofAC", Vector3(1.0, 0.55, 0.85), Vector3(px, roof_y, back_z), Color(0.72, 0.75, 0.8), 0.05)
		3: # vent pipe
			var vent := MeshInstance3D.new()
			vent.name = "RoofVent"
			var pipe := CylinderMesh.new()
			pipe.top_radius = 0.16
			pipe.bottom_radius = 0.19
			pipe.height = 0.8
			pipe.radial_segments = 10
			vent.mesh = pipe
			vent.material_override = PlaceholderFactory.mat(Color(0.66, 0.69, 0.74))
			vent.position = Vector3(px, roof_y + 0.4, back_z)
			parent.add_child(vent)
			var vent_cap := PlaceholderFactory.box(parent, "RoofVentCap", Vector3(0.46, 0.1, 0.46),
				Vector3(px, roof_y + 0.8, back_z), Color(0.45, 0.48, 0.54), 0.03)
			vent_cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_: # skylight
			var sky := PlaceholderFactory.box(parent, "Skylight", Vector3(1.3, 0.3, 1.0),
				Vector3(px, roof_y, back_z), WIN_GLASS, 0.06, 0.25)
			sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_filler() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261204
	var decor := RandomNumberGenerator.new() # separate, so decorating never reshuffles the block layout
	decor.seed = 987654
	var palette := [Color(0.82, 0.74, 0.7), Color(0.7, 0.78, 0.84), Color(0.88, 0.82, 0.62), Color(0.75, 0.82, 0.72), Color(0.84, 0.7, 0.76)]
	var awning_colors := [Color(0.88, 0.35, 0.32), Color(0.25, 0.65, 0.68), Color(0.95, 0.6, 0.25), Color(0.55, 0.45, 0.85)]
	var filler := Node3D.new()
	filler.name = "Filler"
	add_child(filler)
	for lot: Rect2 in FILLER_LOTS:
		var x := lot.position.x
		while x < lot.end.x - 3.0:
			var w := minf(rng.randf_range(4.0, 8.0), lot.end.x - x - 0.5)
			var z := lot.position.y
			while z < lot.end.y - 3.0:
				var d := minf(rng.randf_range(4.0, 8.0), lot.end.y - z - 0.5)
				var h := rng.randf_range(2.6, 5.2) # low enough that the car is rarely hidden behind them
				var color: Color = palette[rng.randi() % palette.size()]
				var rect := Rect2(x + 0.2, z + 0.2, w - 0.4, d - 0.4)
				var c := rect.get_center()
				var accent := color.darkened(0.38)
				var plinth := PlaceholderFactory.box(filler, "Plinth", Vector3(w - 0.14, 0.5, d - 0.14),
					Vector3(c.x, 0.0, c.y), color.darkened(0.3), 0.04)
				plinth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_box(filler, "Block", Vector3(w - 0.4, h, d - 0.4), Vector3(c.x, 0.0, c.y), color, 0.08, true)
				var trim := PlaceholderFactory.box(filler, "Cornice", Vector3(w + 0.06, 0.24, d + 0.06),
					Vector3(c.x, h - 0.26, c.y), color.lightened(0.14), 0.04)
				trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_box(filler, "Roof", Vector3(w, 0.3, d), Vector3(c.x, h, c.y), color.darkened(0.25), 0.06)
				var variant := decor.randi()
				if decor.randf() < 0.8:
					_roof_prop(filler, rect, h + 0.3, 1.0 if decor.randf() < 0.5 else -1.0, variant, false)
				# windows (and one door) on every face that is not hidden against a neighbour or the map edge
				var faces: Array = []
				for dir in [Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0)]:
					var face_centre: Vector2 = c + dir * (Vector2(rect.size.x, rect.size.y) * 0.5)
					var probe: Vector2 = face_centre + dir * 1.9
					if probe.x < 0.6 or probe.y < 0.6 or probe.x > SIZE.x - 0.6 or probe.y > SIZE.y - 0.6:
						continue
					if _point_in_solid(probe, true):
						continue
					faces.append(dir)
				if not faces.is_empty():
					# dress only the two faces closest to a road; the door goes on the closest one
					var scored: Array = []
					for dir in faces:
						var probe: Vector2 = c + dir * (Vector2(rect.size.x, rect.size.y) * 0.5 + Vector2(1.9, 1.9))
						var nearest := 1.0e9
						for road in road_rects():
							var clamped := Vector2(clampf(probe.x, road.position.x, road.end.x),
								clampf(probe.y, road.position.y, road.end.y))
							nearest = minf(nearest, probe.distance_to(clamped))
						scored.append([nearest, dir])
					scored.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
					faces = []
					for entry in scored.slice(0, 2):
						faces.append(entry[1])
					var door_dir: Vector2 = faces[0]
					var door_face_len: float = rect.size.x if door_dir.y != 0.0 else rect.size.y
					var door_along := clampf(decor.randf_range(-1.1, 1.1), -door_face_len * 0.5 + 1.3, door_face_len * 0.5 - 1.3)
					var rows: Array[float] = [minf(1.25, h - 1.55)]
					if h > 4.7:
						rows.append(3.0)
					for dir in faces:
						var face_len: float = rect.size.x if dir.y != 0.0 else rect.size.y
						var wall_centre: Vector2 = c + dir * (Vector2(rect.size.x, rect.size.y) * 0.5)
						var tangent := Vector2(-dir.y, dir.x)
						for row_i in rows.size():
							var along := -face_len * 0.5 + 1.35
							while along <= face_len * 0.5 - 1.05:
								var is_door_spot: bool = dir == door_dir and row_i == 0 and absf(along - door_along) < 1.55
								if not is_door_spot:
									var p: Vector2 = wall_centre + tangent * along
									var lit := decor.randf() < 0.28
									_facade_window(filler, Vector3(p.x, 0.0, p.y), dir, rows[row_i], accent, lit, 0)
									if dir == door_dir and row_i == 0 and decor.randf() < 0.22:
										_awning(filler, Vector3(p.x, 0.0, p.y), dir, 1.7,
											awning_colors[decor.randi() % awning_colors.size()], 2.58)
								along += 3.1
					var door_p: Vector2 = c + door_dir * (Vector2(rect.size.x, rect.size.y) * 0.5) \
						+ Vector2(-door_dir.y, door_dir.x) * door_along
					_door_detail(filler, Vector3(door_p.x, 0.0, door_p.y), door_dir,
						awning_colors[decor.randi() % awning_colors.size()], accent.darkened(0.15), false)
				z += d + 0.8
			x += w + 0.8
	for node in filler.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.name != "Block" and mi.name != "Roof" and mi.name != "Mesh":
			mi.visibility_range_end = 90.0
			mi.visibility_range_end_margin = 8.0


func _build_trees() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var trees := Node3D.new()
	trees.name = "Trees"
	add_child(trees)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.12
	trunk.bottom_radius = 0.17
	trunk.height = 1.3
	trunk.radial_segments = 7
	var crown := SphereMesh.new()
	crown.radius = 0.82
	crown.height = 1.5
	crown.radial_segments = 12
	crown.rings = 6
	var trunk_mat := PlaceholderFactory.mat(Color(0.5, 0.35, 0.22))
	var crown_mats := [PlaceholderFactory.mat(Color(0.3, 0.7, 0.35)), PlaceholderFactory.mat(Color(0.38, 0.78, 0.38)),
		PlaceholderFactory.mat(Color(0.24, 0.62, 0.34)), PlaceholderFactory.mat(Color(0.45, 0.8, 0.4))]
	# along the sidewalks of both main streets, in front of the buildings but clear of doors, signs and crossings
	var x := 3.0
	while x < SIZE.x:
		for hz: float in ROADS_H:
			for z in [hz - 5.8, hz + 5.8]:
				if not _point_in_solid(Vector2(x, z), true) and rng.randf() < 0.42:
					var s := rng.randf_range(0.8, 1.15)
					if not _near_doorway(x, z) and not _on_crosswalk(x, z):
						_tree(trees, trunk, crown, trunk_mat, crown_mats, Vector3(x, 0.0, z), s, true)
		x += 6.5
	# a park strip along the south edge
	x = 2.0
	while x < SIZE.x:
		_tree(trees, trunk, crown, trunk_mat, crown_mats, Vector3(x, 0.0, rng.randf_range(79.0, 83.0)),
			rng.randf_range(1.0, 1.5), false)
		x += rng.randf_range(4.0, 6.5)


	for node in trees.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		mi.visibility_range_end = 90.0
		mi.visibility_range_end_margin = 8.0


## True when a tree or prop at (x, z) would stand in a doorway or in front of a sign post.
func _near_doorway(x: float, z: float) -> bool:
	for id in BUILDINGS:
		var b: Dictionary = BUILDINGS[id]
		var rect: Rect2 = b["rect"]
		var face := float(b["face"])
		var wall_z: float = rect.end.y if face > 0.0 else rect.position.y
		var front_z := wall_z + face * 1.2
		if absf(z - front_z) < 1.6 and absf(x - float(b["door_x"])) < 2.0:
			return true
		var dx := float(b["door_x"])
		var post_x := dx + 2.6 if dx + 2.6 < rect.end.x - 0.4 else dx - 2.6
		if absf(z - front_z) < 1.8 and absf(x - post_x) < 1.7:
			return true
	return false


## True when (x, z) sits on a zebra crossing arm.
func _on_crosswalk(x: float, z: float) -> bool:
	for vx: float in ROADS_V:
		for hz: float in ROADS_H:
			if absf(x - vx) < 3.4 and (absf(z - (hz - 5.0)) < 1.7 or absf(z - (hz + 5.0)) < 1.7):
				return true
	return false


func _in_building(p: Vector2) -> bool:
	for id in BUILDINGS:
		if (BUILDINGS[id]["rect"] as Rect2).grow(1.5).has_point(p):
			return true
	for road in road_rects():
		if road.grow(1.0).has_point(p):
			return true
	return false


## A fuller toy tree: three overlapping crowns in varied greens on a tapered trunk.
func _tree(parent: Node3D, trunk: CylinderMesh, crown: SphereMesh, trunk_mat: Material, crown_mats: Array,
		pos: Vector3, s: float, mulch: bool) -> void:
	var variant := absi(int(pos.x * 7.0 + pos.z * 13.0))
	if mulch:
		var disc := MeshInstance3D.new()
		disc.name = "Mulch"
		disc.mesh = trunk
		disc.material_override = PlaceholderFactory.mat(Color(0.42, 0.3, 0.2))
		disc.position = pos + Vector3(0.0, 0.04, 0.0)
		disc.scale = Vector3(2.6 * s, 0.07, 2.6 * s)
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(disc)
	var t := MeshInstance3D.new()
	t.name = "Trunk"
	t.mesh = trunk
	t.material_override = trunk_mat
	t.position = pos + Vector3(0.0, 0.65 * s, 0.0)
	t.scale = Vector3.ONE * s
	parent.add_child(t)
	var crowns := [[Vector3(0.0, 2.05, 0.0), 1.08], [Vector3(-0.58, 1.68, 0.16), 0.74], [Vector3(0.58, 1.8, -0.12), 0.8]]
	for i in crowns.size():
		var c := MeshInstance3D.new()
		c.name = "Crown"
		c.mesh = crown
		c.material_override = crown_mats[(variant + i) % crown_mats.size()]
		c.position = pos + crowns[i][0] * s
		c.scale = Vector3.ONE * s * float(crowns[i][1])
		parent.add_child(c)


# --- street life: lamps, benches, hydrants, planters (all decorative, no colliders) ---

func _lamp(parent: Node3D, pos: Vector3, toward_road: float) -> void:
	var base := PlaceholderFactory.box(parent, "LampBase", Vector3(0.36, 0.5, 0.36), pos, LAMP_TEAL, 0.06)
	base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	PlaceholderFactory.box(parent, "LampPole", Vector3(0.14, 3.4, 0.14), pos + Vector3(0, 0.3, 0), LAMP_TEAL, 0.03)
	var arm := PlaceholderFactory.box(parent, "LampArm", Vector3(0.12, 0.12, 1.35),
		pos + Vector3(0, 3.62, toward_road * 0.6), LAMP_TEAL, 0.03)
	arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var head := PlaceholderFactory.box(parent, "LampHead", Vector3(0.36, 0.18, 0.66),
		pos + Vector3(0, 3.56, toward_road * 1.28), LAMP_TEAL.darkened(0.25), 0.05)
	head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow := PlaceholderFactory.box(parent, "LampGlow", Vector3(0.27, 0.09, 0.52),
		pos + Vector3(0, 3.5, toward_road * 1.28), Color(1.0, 0.85, 0.5), 0.03, 1.7)
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _bench(parent: Node3D, pos: Vector3, facing: float) -> void:
	var wood := Color(0.62, 0.42, 0.26)
	var seat := PlaceholderFactory.box(parent, "BenchSeat", Vector3(1.9, 0.12, 0.56), pos + Vector3(0, 0.44, 0), wood, 0.03)
	seat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var back := PlaceholderFactory.box(parent, "BenchBack", Vector3(1.9, 0.55, 0.1),
		pos + Vector3(0, 0.6, -facing * 0.27), wood.darkened(0.12), 0.03)
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for leg_x in [-0.78, 0.78]:
		var leg := PlaceholderFactory.box(parent, "BenchLeg", Vector3(0.12, 0.44, 0.5),
			pos + Vector3(leg_x, 0.0, 0), Color(0.3, 0.32, 0.36), 0.02)
		leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _hydrant(parent: Node3D, pos: Vector3) -> void:
	var red := Color(0.88, 0.25, 0.22)
	var body := PlaceholderFactory.box(parent, "Hydrant", Vector3(0.36, 0.58, 0.36), pos + Vector3(0, 0.1, 0), red, 0.12)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var top := PlaceholderFactory.box(parent, "HydrantTop", Vector3(0.27, 0.24, 0.27), pos + Vector3(0, 0.66, 0), red.lightened(0.12), 0.1)
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side in [-1.0, 1.0]:
		var cap := PlaceholderFactory.box(parent, "HydrantCap", Vector3(0.14, 0.16, 0.16),
			pos + Vector3(side * 0.24, 0.42, 0), Color(0.98, 0.82, 0.3), 0.04)
		cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var foot := PlaceholderFactory.box(parent, "HydrantBase", Vector3(0.48, 0.12, 0.48), pos, red.darkened(0.25), 0.03)
	foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _trash_can(parent: Node3D, pos: Vector3) -> void:
	var body := PlaceholderFactory.box(parent, "TrashCan", Vector3(0.46, 0.72, 0.46), pos, Color(0.25, 0.55, 0.5), 0.09)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lid := PlaceholderFactory.box(parent, "TrashLid", Vector3(0.54, 0.12, 0.54), pos + Vector3(0, 0.72, 0),
		Color(0.18, 0.4, 0.38), 0.04)
	lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_street_life() -> void:
	var life := Node3D.new()
	life.name = "StreetLife"
	add_child(life)
	# lamps along both main streets, staggered, arms over the road; glowing heads, no real lights
	for hz: float in ROADS_H:
		for side in [-1.0, 1.0]:
			var x := 6.0 + (9.5 if side > 0.0 else 0.0) + (6.0 if hz > 30.0 else 0.0)
			while x < SIZE.x - 4.0:
				if not _on_v_road(x, 2.4):
					_lamp(life, Vector3(x, 0.0, hz + side * 3.7), -side)
				x += 19.0
	# benches, planters, hydrants and bins on the kerb edge, alternating sides, clear of doors and crossings
	var kinds := ["bench", "planter", "hydrant", "bench", "trash", "planter"]
	for hz: float in ROADS_H:
		var x := 10.5 + (5.5 if hz > 30.0 else 0.0)
		var i := 0
		while x < SIZE.x - 5.0:
			var side := -1.0 if i % 2 == 0 else 1.0
			var z := hz + side * 3.9
			if not _on_v_road(x, 3.0) and not _prop_blocks_door(x, hz, side) and not _point_in_solid(Vector2(x, z)):
				var pos := Vector3(x, 0.0, z)
				match kinds[i % kinds.size()]:
					"bench":
						_bench(life, Vector3(x, 0.0, hz + side * 4.1), -side)
					"planter":
						_planter(life, pos, Color(0.85, 0.5, 0.3), i, 1.35)
					"hydrant":
						_hydrant(life, pos)
					_:
						_trash_can(life, pos)
			x += 11.0
			i += 1


	for node in life.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		mi.visibility_range_end = 90.0
		mi.visibility_range_end_margin = 8.0


## True when a kerbside prop at x on this street would sit in the path from the road to a door.
func _prop_blocks_door(x: float, hz: float, side: float) -> bool:
	for id in BUILDINGS:
		var b: Dictionary = BUILDINGS[id]
		var rect: Rect2 = b["rect"]
		var face := float(b["face"])
		var wall_z: float = rect.end.y if face > 0.0 else rect.position.y
		var street_z := wall_z + face * 7.0
		if absf(street_z - hz) < 1.5 and signf(face) == -side and absf(x - float(b["door_x"])) < 1.9:
			return true
	return false

func _build_boundary() -> void:
	var body := StaticBody3D.new()
	body.name = "Boundary"
	body.collision_layer = Station3D.LAYER_WORLD
	add_child(body)
	for rect in [Rect2(-2, -2, SIZE.x + 4, 2), Rect2(-2, SIZE.y, SIZE.x + 4, 2), Rect2(-2, 0, 2, SIZE.y), Rect2(SIZE.x, 0, 2, SIZE.y)]:
		var shape := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(rect.size.x, 3.0, rect.size.y)
		shape.shape = bs
		shape.position = Vector3(rect.get_center().x, 1.5, rect.get_center().y)
		body.add_child(shape)
