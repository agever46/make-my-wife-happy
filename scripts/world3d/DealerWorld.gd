class_name DealerWorld
extends Node3D
## The car dealer scene: four cars on podiums with price tags and their top speed, a salesman, the car that takes you back.
## The rules are in DealerManager.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

var player: Player3D
var manager: DealerManager
var hud: CrimeHUD
var _tags := {}
var _cars: Array[Node3D] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var house := HouseBuilder.new()
	house.name = "Dealer"
	house.layout = DealerLayout
	add_child(house)
	house.build()

	player = PLAYER_SCENE.instantiate() as Player3D
	player.name = "Player1"
	player.position = Grid.center(DealerLayout.PLAYER_START)
	add_child(player)

	manager = DealerManager.new()
	manager.name = "DealerManager"
	manager.world = self
	add_child(manager)
	for node in house.find_children("*", "Station3D", true, false):
		var station := node as Station3D
		if station.station_id != &"":
			manager.stations[station.station_id] = station
			if station.def.has("car"):
				_add_car(station)

	hud = CrimeHUD.new()
	hud.name = "CrimeHUD"
	add_child(hud)
	Campaign.inventory_changed.connect(_refresh_tags)
	GameManager.money_changed.connect(func(_n: int, _o: int) -> void: _refresh_tags())
	_refresh_tags()
	GameManager.decay_per_second = 0.05

	await get_tree().create_timer(0.8).timeout
	var salesman := manager.stations.get(&"salesman") as Station3D
	if salesman != null:
		SpeechBubble.say(salesman, "Looking for something faster?", Item3D.ICONS.get(&"sports_car"), Color(0.35, 0.55, 0.85), Vector3(0.6, 2.0, 0.0), 1.0)


func _process(delta: float) -> void:
	for car in _cars:
		car.rotation.y += delta * 0.5


func _add_car(station: Station3D) -> void:
	var car := ModelLoader.spawn("Car_%s" % station.def["car"])
	car.position = Vector3(0.0, 0.25, 0.0)
	station.add_child(car)
	_cars.append(car)
	var tag := Label3D.new()
	tag.font_size = 32
	tag.pixel_size = 0.0052
	tag.outline_size = 14
	tag.outline_modulate = Color(0.15, 0.1, 0.1)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.render_priority = 5
	tag.position = Vector3(0.0, 1.5, 1.2)
	station.add_child(tag)
	_tags[station.station_id] = tag


func _refresh_tags() -> void:
	for id in _tags:
		var tag: Label3D = _tags[id]
		var model: StringName = manager.stations[id].def["car"]
		var info: Dictionary = Cars.MODELS[model]
		var lines := "%s\nSPEED %d  RELIABILITY %d%%\n" % [String(info["name"]).to_upper(), int(info["max_speed"]), int(float(info["reliability"]) * 100.0)]
		if model == Campaign.car_model:
			tag.text = lines + "YOUR CAR"
			tag.modulate = Color(0.6, 1.0, 0.7)
		elif Campaign.cars_owned.has(model):
			tag.text = lines + "OWNED - take it"
			tag.modulate = Color(0.85, 0.9, 1.0)
		else:
			tag.text = lines + "$ %d" % int(info["price"])
			tag.modulate = Color(1.0, 0.9, 0.5) if GameManager.money >= int(info["price"]) else Color(1.0, 0.6, 0.55)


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
