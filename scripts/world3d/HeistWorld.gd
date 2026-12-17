class_name HeistWorld
extends Node3D
## The bank job scene: builds the bank, the husband with a gun, the guards, and carries out what the heist rules ask
## (police arrive, loot pop-ups). The rules themselves are in HeistManager.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

var player: Player3D
var manager: HeistManager
var hud: CrimeHUD
var actors: Node3D
var layout: GDScript = BankLayout
var rig: CameraRig


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var house := HouseBuilder.new()
	house.name = "Bank"
	layout = Campaign.layout_for_target()
	house.layout = layout
	add_child(house)
	house.build()

	actors = Node3D.new()
	actors.name = "Actors"
	add_child(actors)

	player = PLAYER_SCENE.instantiate() as Player3D
	player.name = "Player1"
	player.position = Grid.center(layout.get_script_constant_map()["PLAYER_START"])
	add_child(player)
	player.show_health_bar()
	rig = get_node_or_null("CameraRig") as CameraRig
	if rig != null:
		rig.rotatable = true # Q / R or dragging with the right mouse button turn the view (top view)
		rig.chase_distance_foot = 3.8 # the rooms are small and the husband is full size here
		rig.chase_height_foot = 1.75
		rig.chase_fade_walls = true
		rig.chase_wheel_zoom = false # the wheel switches weapons in the heist
		rig.enable_chase() # third person: the mouse aims, the crosshair is in the middle (V = top view)
		var map: Array = layout.get_script_constant_map()["MAP"]
		rig.map_size = Vector2(String(map[0]).length(), map.size())
	if Campaign.has_vest:
		player.max_health += Weapons.VEST_BONUS
		player.health = player.max_health
	var gun := GunController.new()
	gun.name = "Gun"
	player.add_child(gun)

	manager = HeistManager.new()
	manager.name = "HeistManager"
	manager.world = self
	add_child(manager)
	for node in house.find_children("*", "Station3D", true, false):
		var station := node as Station3D
		if station.station_id != &"":
			manager.stations[station.station_id] = station

	hud = CrimeHUD.new()
	hud.name = "CrimeHUD"
	add_child(hud)
	hud.set_heist_mode(true)
	hud.set_health(player.health, player.max_health)
	player.health_changed.connect(hud.set_health)
	player.health_changed.connect(func(_v: float, _m: float) -> void: hud.flash_damage())
	manager.loot_changed.connect(hud.set_loot)
	manager.intel_changed.connect(hud.set_intel)
	hud.set_risk(String(manager.diff["name"]), manager.diff["color"])
	player.died.connect(manager.busted)

	GameManager.decay_per_second = 0.1 # the wife is waiting, but she is patient while you work
	_spawn_guards()
	EventManager.announcement.emit("BANK JOB (%s) - sneak in, loot, get out!" % String(manager.diff["name"]))


func _spawn_guards() -> void:
	var c := layout.get_script_constant_map()
	var guards: Array = c["GUARDS"]
	var count := mini(int(c.get("BASE_GUARDS", 2)) + Campaign.heists_done, guards.size())
	for i in count:
		var def: Dictionary = guards[i]
		var route: Array[Vector3] = []
		for p: Vector2 in def["route"]:
			route.append(Vector3(p.x, 0.0, p.y))
		_add_enemy(Enemy3D.Kind.GUARD, route[0], route, String(c.get("GUARD_MODEL", "")))


func spawn_police(count: int) -> void:
	for i in count:
		var spawn: Vector2 = layout.get_script_constant_map()["POLICE_SPAWNS"].pick_random()
		_add_enemy(Enemy3D.Kind.COP, Vector3(spawn.x, 0.0, spawn.y + randf_range(-0.6, 0.6)), [] as Array[Vector3])


func _add_enemy(kind: Enemy3D.Kind, pos: Vector3, route: Array[Vector3], model: String = "") -> void:
	var enemy := Enemy3D.new()
	enemy.model_override = model
	enemy.setup(kind, route)
	actors.add_child(enemy)
	enemy.global_position = pos
	enemy.knocked_out.connect(_on_enemy_down)


func _on_enemy_down(enemy: Enemy3D) -> void:
	manager.add_cash(enemy.drop_value())
	popup("+$ %d" % enemy.drop_value(), enemy.global_position + Vector3(0, 2.2, 0), Color(1.0, 0.9, 0.4))


## Floating text that rises and fades.
func popup(text: String, pos: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.pixel_size = 0.006
	label.modulate = color
	label.outline_size = 16
	label.outline_modulate = Color(0.15, 0.1, 0.1)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 7
	add_child(label)
	label.global_position = pos
	var tw := label.create_tween().set_parallel(true)
	tw.tween_property(label, "global_position:y", pos.y + 1.0, 1.1)
	tw.tween_property(label, "modulate:a", 0.0, 1.1).set_delay(0.5)
	tw.chain().tween_callback(label.queue_free)


func _process(_delta: float) -> void:
	if rig != null and player != null:
		player.input_yaw = rig.yaw # WASD follow the turned camera
		rig.capture_allowed = not DebugConsole.is_open()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if GameManager.state == GameManager.GameState.PLAYING:
			GameManager.pause_game()
		elif GameManager.state == GameManager.GameState.PAUSED:
			GameManager.resume_game()
	elif (event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)) \
			and (GameManager.state == GameManager.GameState.GAME_OVER or GameManager.state == GameManager.GameState.VICTORY):
		Campaign.restart_run()
	elif event is InputEventMouseButton and event.pressed and GameManager.state == GameManager.GameState.PAUSED and not DebugConsole.is_open():
		GameManager.resume_game()


func _exit_tree() -> void:
	GameManager.decay_per_second = GameManager.base_decay
