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
	tag.font_size = 44
	tag.pixel_size = 0.0055
	tag.outline_size = 14
	tag.outline_modulate = Color(0.15, 0.1, 0.1)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.render_priority = 5
	tag.position = Vector3(0.0, 0.5, 0.9)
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
			tag.text = "%s  BOUGHT" % name_text
			tag.modulate = Color(0.6, 1.0, 0.7)
		elif gift == Campaign.current()["id"]:
			tag.text = "%s  $ %d" % [name_text, int(demand["price"])]
			tag.modulate = Color(1.0, 0.95, 0.5) if GameManager.money >= int(demand["price"]) else Color(1.0, 0.6, 0.55)
		else:
			tag.text = "%s  $ %d" % [name_text, int(demand["price"])]
			tag.modulate = Color(0.75, 0.75, 0.8)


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
