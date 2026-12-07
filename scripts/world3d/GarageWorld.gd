class_name GarageWorld
extends Node3D
## The garage scene: upgrade benches with price tags, the repair chest, your car on a lift, the mechanic.
## The rules are in GarageManager.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

var player: Player3D
var manager: GarageManager
var hud: CrimeHUD
var _tags := {}
var _lift: Node3D
var _stats_label: Label3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var house := HouseBuilder.new()
	house.name = "Garage"
	house.layout = GarageLayout
	add_child(house)
	house.build()

	player = PLAYER_SCENE.instantiate() as Player3D
	player.name = "Player1"
	player.position = Grid.center(GarageLayout.PLAYER_START)
	add_child(player)

	manager = GarageManager.new()
	manager.name = "GarageManager"
	manager.world = self
	add_child(manager)
	for node in house.find_children("*", "Station3D", true, false):
		var station := node as Station3D
		if station.station_id != &"":
			manager.stations[station.station_id] = station
			if manager._kind(station.station_id) != &"" or station.station_id in [&"repair", &"camo_spray", &"car_wash"]:
				_add_tag(station)

	_build_lift()
	hud = CrimeHUD.new()
	hud.name = "CrimeHUD"
	add_child(hud)
	Campaign.inventory_changed.connect(_refresh)
	GameManager.money_changed.connect(func(_n: int, _o: int) -> void: _refresh())
	_refresh()
	GameManager.decay_per_second = 0.05

	await get_tree().create_timer(0.8).timeout
	var mechanic := manager.stations.get(&"mechanic") as Station3D
	if mechanic != null:
		SpeechBubble.say(mechanic, "Bring it in! I fix anything... mostly.", Item3D.ICONS.get(&"sports_car"), Color(0.5, 0.55, 0.65), Vector3(0.6, 2.0, 0.0), 1.0)


func _build_lift() -> void:
	_lift = Node3D.new()
	_lift.name = "Lift"
	_lift.position = Vector3(6.5, 0.0, 6.5)
	add_child(_lift)
	PlaceholderFactory.box(_lift, "Platform", Vector3(2.6, 0.22, 3.6), Vector3.ZERO, Color(0.45, 0.48, 0.55), 0.05)
	_stats_label = Label3D.new()
	_stats_label.font_size = 40
	_stats_label.pixel_size = 0.0055
	_stats_label.outline_size = 14
	_stats_label.outline_modulate = Color(0.15, 0.1, 0.1)
	_stats_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_stats_label.no_depth_test = true
	_stats_label.render_priority = 5
	_stats_label.position = Vector3(0.0, 2.1, 0.0)
	_lift.add_child(_stats_label)


func _process(delta: float) -> void:
	if _lift != null and _lift.has_node("Car"):
		_lift.get_node("Car").rotation.y += delta * 0.6


func _add_tag(station: Station3D) -> void:
	var tag := Label3D.new()
	tag.font_size = 34
	tag.pixel_size = 0.0052
	tag.outline_size = 14
	tag.outline_modulate = Color(0.15, 0.1, 0.1)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.render_priority = 5
	tag.position = Vector3(0.0, 1.35, 0.5)
	station.add_child(tag)
	_tags[station.station_id] = tag


func refresh() -> void:
	_refresh()


func _refresh() -> void:
	# the car on the lift
	if _lift.has_node("Car"):
		_lift.get_node("Car").queue_free()
	var car := ModelLoader.spawn("Car_%s" % Campaign.car_model)
	car.name = "Car"
	car.position = Vector3(0.0, 0.22, 0.0)
	_lift.add_child(car)
	Camo.apply(car, Campaign.camo_on)
	var stats := Campaign.car_stats()
	_stats_label.text = "%s\nSPEED %.1f   ACCEL %.1f\nHANDLING %.1f   RELIABILITY %d%%\nCONDITION %d%%" % [
		String(stats["name"]).to_upper(), stats["max_speed"], stats["accel"], stats["turn"], int(stats["reliability"] * 100.0), int(Campaign.car_cond())]
	# the price tags
	for id in _tags:
		var tag: Label3D = _tags[id]
		if id == &"camo_spray":
			tag.text = "CAMO SPRAY\n$ %d   (you have %d)" % [Campaign.CAMO_PRICE, Campaign.camo_cans]
			tag.modulate = Color(1.0, 0.9, 0.5) if GameManager.money >= Campaign.CAMO_PRICE else Color(1.0, 0.6, 0.55)
			continue
		if id == &"car_wash":
			tag.text = "CAR WASH\n$ %d" % Campaign.WASH_PRICE if Campaign.camo_on else "CAR WASH\n(car is clean)"
			tag.modulate = Color(0.6, 0.85, 1.0) if Campaign.camo_on else Color(0.7, 0.7, 0.75)
			continue
		if id == &"repair":
			var cost := Campaign.repair_cost()
			tag.text = "REPAIR\n$ %d" % cost if cost > 0 else "NO REPAIR\nNEEDED"
			tag.modulate = (Color(1.0, 0.9, 0.5) if GameManager.money >= cost else Color(1.0, 0.6, 0.55)) if cost > 0 else Color(0.6, 1.0, 0.7)
			continue
		var kind: StringName = manager._kind(id)
		var level := Campaign.car_level(kind)
		var price := Campaign.upgrade_price(kind)
		var title: String = Cars.UPGRADES[kind]["name"]
		if price < 0:
			tag.text = "%s\nLV %d  MAX" % [title.to_upper(), level]
			tag.modulate = Color(0.6, 1.0, 0.7)
		else:
			tag.text = "%s\nLV %d -> %d   $ %d" % [title.to_upper(), level, level + 1, price]
			tag.modulate = Color(1.0, 0.9, 0.5) if GameManager.money >= price else Color(1.0, 0.6, 0.55)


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
