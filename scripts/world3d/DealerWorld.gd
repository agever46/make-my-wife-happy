class_name DealerWorld
extends Node3D
## The car dealer scene: four cars on podiums, a salesman, the car that takes you back.
## No text hangs over/under the cars (it hid them): name, price and speed show at the bottom of the screen
## while you stand at a podium.
## The rules are in DealerManager.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

var player: Player3D
var manager: DealerManager
var hud: CrimeHUD
var _hint: Label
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
	_build_hint()
	GameManager.decay_per_second = 0.05

	await get_tree().create_timer(0.8).timeout
	var salesman := manager.stations.get(&"salesman") as Station3D
	if salesman != null:
		SpeechBubble.say(salesman, "Looking for something faster?", Item3D.ICONS.get(&"sports_car"), Color(0.35, 0.55, 0.85), Vector3(0.6, 2.0, 0.0), 1.0)


func _process(delta: float) -> void:
	for car in _cars:
		car.rotation.y += delta * 0.5
	_update_hint()


## Bottom-of-screen info for the podium you stand at (instead of text over the car).
func _build_hint() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hint = Label.new()
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.position = Vector2(-320, -64)
	_hint.size = Vector2(640, 40)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 24)
	_hint.add_theme_color_override("font_color", Color.WHITE)
	_hint.add_theme_constant_override("outline_size", 8)
	_hint.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.05))
	layer.add_child(_hint)


func _update_hint() -> void:
	var best: Station3D = null
	var best_d := 3.0
	for id in manager.stations:
		var station: Station3D = manager.stations[id]
		if not station.def.has("car"):
			continue
		var d := Vector2(player.global_position.x - station.global_position.x,
			player.global_position.z - station.global_position.z).length()
		if d < best_d:
			best_d = d
			best = station
	if best == null:
		_hint.text = ""
		return
	var model: StringName = best.def["car"]
	var info: Dictionary = Cars.MODELS[model]
	var state := "YOUR CAR" if model == Campaign.car_model else ("OWNED - hold E to take it" if Campaign.cars_owned.has(model) else "$ %d - hold E to buy" % int(info["price"]))
	_hint.text = "%s   SPEED %d   RELIABILITY %d%%   %s" % [String(info["name"]).to_upper(), int(info["max_speed"]), int(float(info["reliability"]) * 100.0), state]


func _add_car(station: Station3D) -> void:
	var car := ModelLoader.spawn("Car_%s" % station.def["car"])
	car.position = Vector3(0.0, 0.25, 0.0)
	station.add_child(car)
	_cars.append(car)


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
