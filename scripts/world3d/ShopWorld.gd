class_name ShopWorld
extends Node3D
## The gun shop scene: weapons on the wall with price tags, a vest, the shopkeeper, and the car that takes you home.
## The rules are in ShopManager.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

var player: Player3D
var manager: ShopManager
var hud: CrimeHUD
var _tags := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var house := HouseBuilder.new()
	house.name = "Shop"
	house.layout = ShopLayout
	add_child(house)
	house.build()

	player = PLAYER_SCENE.instantiate() as Player3D
	player.name = "Player1"
	player.position = Grid.center(ShopLayout.PLAYER_START)
	add_child(player)

	manager = ShopManager.new()
	manager.name = "ShopManager"
	manager.world = self
	add_child(manager)
	for node in house.find_children("*", "Station3D", true, false):
		var station := node as Station3D
		if station.station_id != &"":
			manager.stations[station.station_id] = station
			if station.def.has("weapon") or station.station_id == &"vest_stand":
				_add_tag(station)
			if station.def.has("weapon"):
				_show_weapon_on_rack(station, station.def["weapon"])

	hud = CrimeHUD.new()
	hud.name = "CrimeHUD"
	add_child(hud)
	Campaign.inventory_changed.connect(_refresh_tags)
	GameManager.money_changed.connect(func(_n: int, _o: int) -> void: _refresh_tags())
	_refresh_tags()
	GameManager.decay_per_second = 0.05 # shopping is relaxing

	await get_tree().create_timer(0.8).timeout
	var keeper := manager.stations.get(&"shopkeeper") as Station3D
	if keeper != null:
		SpeechBubble.say(keeper, "Welcome! Guns, vests and fair prices!", Item3D.ICONS.get(&"gun_shop"), Color(0.9, 0.6, 0.25), Vector3(0.6, 2.0, 0.0), 1.0)


## Lays the real weapon model on the rack's shelf instead of the placeholder box gun.
func _show_weapon_on_rack(station: Station3D, weapon: StringName) -> void:
	var model := PlaceholderFactory.weapon_model(weapon)
	if model == null:
		return
	for part_name in ["Gun", "Grip"]:
		var box := station.find_child(part_name, true, false) as Node3D
		if box != null:
			box.visible = false
	var mesh := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var aabb := mesh.get_aabb()
	var c := aabb.get_center()
	const SHELF_TOP := 0.48
	const DISPLAY_SCALE := 1.4
	model.scale = Vector3.ONE * DISPLAY_SCALE
	model.rotation.y = deg_to_rad(90.0) # the barrel points along the rack (+X); local (x,y,z) -> (z,y,-x)
	model.position = Vector3(-c.z, SHELF_TOP - aabb.position.y, c.x) * DISPLAY_SCALE
	station.add_child(model)


# --- price tags -----------------------------------------------------------------------------

func _add_tag(station: Station3D) -> void:
	var tag := Label3D.new()
	tag.font_size = 44
	tag.pixel_size = 0.0055
	tag.outline_size = 14
	tag.outline_modulate = Color(0.15, 0.1, 0.1)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.render_priority = 5
	tag.position = Vector3(0.0, 1.6, 0.5)
	station.add_child(tag)
	_tags[station.station_id] = tag


func _refresh_tags() -> void:
	for id in _tags:
		var tag: Label3D = _tags[id]
		if id == &"vest_stand":
			tag.text = "VEST  WORN" if Campaign.has_vest else "VEST  $ %d" % Weapons.VEST_PRICE
			tag.modulate = Color(0.6, 1.0, 0.7) if Campaign.has_vest else Color(1.0, 0.9, 0.5)
			continue
		var weapon: StringName = manager.stations[id].def["weapon"]
		var def := Weapons.get_def(weapon)
		if Campaign.equipped == weapon:
			tag.text = "%s  EQUIPPED" % String(def["name"]).to_upper()
			tag.modulate = Color(0.6, 1.0, 0.7)
		elif Campaign.owns(weapon):
			tag.text = "%s  OWNED" % String(def["name"]).to_upper()
			tag.modulate = Color(0.85, 0.9, 1.0)
		else:
			tag.text = "%s  $ %d" % [String(def["name"]).to_upper(), int(def["price"])]
			tag.modulate = Color(1.0, 0.9, 0.5) if GameManager.money >= int(def["price"]) else Color(1.0, 0.6, 0.55)


## Floating text that rises and fades.
func popup(text: String, pos: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 56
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
	tw.tween_property(label, "global_position:y", pos.y + 0.9, 1.2)
	tw.tween_property(label, "modulate:a", 0.0, 1.0).set_delay(0.5)
	tw.chain().tween_callback(label.queue_free)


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
