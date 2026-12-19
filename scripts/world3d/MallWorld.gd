class_name MallWorld
extends Node3D
## The shopping mall scene: one display case per gift with a price tag, a cashier and the car that takes you back to the street.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

var player: Player3D
var manager: MallManager
var hud: CrimeHUD
var _tags := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var house := HouseBuilder.new()
	house.name = "Mall"
	house.layout = MallLayout
	add_child(house)
	house.build()

	player = PLAYER_SCENE.instantiate() as Player3D
	player.name = "Player1"
	player.position = Grid.center(MallLayout.PLAYER_START)
	add_child(player)

	manager = MallManager.new()
	manager.name = "MallManager"
	manager.world = self
	add_child(manager)
	for node in house.find_children("*", "Station3D", true, false):
		var station := node as Station3D
		if station.station_id != &"":
			manager.stations[station.station_id] = station
			if station.def.has("gift"):
				_add_gift(station)

	_dress_mall()
	hud = CrimeHUD.new()
	hud.name = "CrimeHUD"
	add_child(hud)
	Campaign.inventory_changed.connect(_refresh_tags)
	Campaign.demand_changed.connect(func(_d: Dictionary) -> void: _refresh_tags())
	GameManager.money_changed.connect(func(_n: int, _o: int) -> void: _refresh_tags())
	_refresh_tags()
	GameManager.decay_per_second = 0.05

	await get_tree().create_timer(0.8).timeout
	var cashier := manager.stations.get(&"cashier") as Station3D
	if cashier != null:
		SpeechBubble.say(cashier, "Welcome! Gifts for every mood!", Item3D.ICONS.get(&"mall"), Color(0.9, 0.45, 0.6), Vector3(0.6, 2.0, 0.0), 1.0)


# --- gifts and price tags ---------------------------------------------------------------------

func _add_gift(station: Station3D) -> void:
	# The gift floats above its case, and a tag hangs in front.
	var icon := Sprite3D.new()
	icon.texture = Item3D.ICONS.get(manager._icon_of(station.def["gift"]))
	icon.pixel_size = 0.0075
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.shaded = false
	icon.position = Vector3(0.0, 1.5, 0.0)
	station.add_child(icon)
	var tw := icon.create_tween().set_loops()
	tw.tween_property(icon, "position:y", 1.62, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(icon, "position:y", 1.5, 0.9).set_trans(Tween.TRANS_SINE)
	var tag := Label3D.new()
	tag.font_size = 58
	tag.pixel_size = 0.0062
	tag.outline_size = 18
	tag.outline_modulate = Color(0.15, 0.1, 0.1)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.render_priority = 5
	tag.position = Vector3(0.0, 0.42, 1.05)
	station.add_child(tag)
	_tags[station.station_id] = tag


func _refresh_tags() -> void:
	for id in _tags:
		var tag: Label3D = _tags[id]
		var gift: StringName = manager.stations[id].def["gift"]
		var demand: Dictionary = {}
		for d in Campaign.DEMANDS:
			if d["id"] == gift:
				demand = d
		var name_text := String(demand["short"]).to_upper()
		if Campaign.gifts.has(gift):
			tag.text = "%s\nBOUGHT" % name_text
			tag.modulate = Color(0.6, 1.0, 0.7)
		elif gift == Campaign.current()["id"]:
			tag.text = "%s\n$ %d  SHE WANTS THIS" % [name_text, int(demand["price"])]
			tag.modulate = Color(1.0, 0.95, 0.5) if GameManager.money >= int(demand["price"]) else Color(1.0, 0.6, 0.55)
		else:
			tag.text = "%s\n$ %d" % [name_text, int(demand["price"])]
			tag.modulate = Color(0.85, 0.85, 0.9)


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


## Carpet runner, planters, posters and hanging lamps so the mall reads as a mall, not a tiled box.
func _dress_mall() -> void:
	var decor := Node3D.new()
	decor.name = "MallDecor"
	add_child(decor)
	var carpet := Color(0.72, 0.2, 0.38)
	for x in range(2, 14):
		PlaceholderFactory.box(decor, "Carpet", Vector3(1.0, 0.03, 1.7), Vector3(x + 0.5, 0.0, 5.5), carpet if x % 2 == 0 else carpet.darkened(0.12), 0.01)
		PlaceholderFactory.box(decor, "CarpetTrim", Vector3(1.0, 0.035, 0.12), Vector3(x + 0.5, 0.0, 4.72), Color(0.95, 0.8, 0.4), 0.01)
		PlaceholderFactory.box(decor, "CarpetTrim", Vector3(1.0, 0.035, 0.12), Vector3(x + 0.5, 0.0, 6.28), Color(0.95, 0.8, 0.4), 0.01)
	for pos in [Vector3(0.7, 0, 0.7), Vector3(13.3, 0, 0.7), Vector3(0.7, 0, 10.3), Vector3(13.3, 0, 10.3), Vector3(6.0, 0, 3.4), Vector3(10.5, 0, 8.2)]:
		PlaceholderFactory.box(decor, "Planter", Vector3(0.62, 0.42, 0.62), pos, Color(0.6, 0.38, 0.28), 0.05)
		PlaceholderFactory.ball(decor, "Foliage", 0.42, pos + Vector3(0, 0.78, 0), Color(0.3, 0.62, 0.34), Vector3(1, 0.85, 1))
		PlaceholderFactory.ball(decor, "FoliageTop", 0.3, pos + Vector3(0.12, 1.08, 0.08), Color(0.38, 0.72, 0.4), Vector3(1, 0.85, 1))
	var poster_colors := [Color(0.95, 0.45, 0.6), Color(0.35, 0.7, 0.85), Color(0.98, 0.75, 0.3), Color(0.6, 0.5, 0.9)]
	for i in 4:
		var px := 2.7 + i * 3.0
		PlaceholderFactory.box(decor, "PosterFrame", Vector3(1.5, 1.7, 0.08), Vector3(px, 0.55, 0.24), Color(0.98, 0.95, 0.9), 0.02)
		PlaceholderFactory.box(decor, "Poster", Vector3(1.3, 1.5, 0.09), Vector3(px, 0.65, 0.25), poster_colors[i], 0.02)
		PlaceholderFactory.ball(decor, "PosterGift", 0.3, Vector3(px, 1.55, 0.34), Color(1, 1, 1), Vector3(1, 1, 0.35), 0.3)
	for lx in [3.5, 7.0, 10.5]:
		PlaceholderFactory.box(decor, "LampCord", Vector3(0.04, 0.7, 0.04), Vector3(lx, 2.5, 5.5), Color(0.25, 0.22, 0.2), 0.01)
		PlaceholderFactory.ball(decor, "Lamp", 0.24, Vector3(lx, 2.42, 5.5), Color(1.0, 0.88, 0.6), Vector3(1, 0.8, 1), 1.6)
