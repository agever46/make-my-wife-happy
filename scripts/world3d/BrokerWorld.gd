class_name BrokerWorld
extends Node3D
## Mr. Whisper's Info Shop: a price board, the broker behind his desk, the car that takes you back. The rules are in BrokerManager.

const PLAYER_SCENE := preload("res://scenes/Player3D.tscn")

var player: Player3D
var manager: BrokerManager
var hud: CrimeHUD
var _board: Label3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var house := HouseBuilder.new()
	house.name = "Broker"
	house.layout = BrokerLayout
	add_child(house)
	house.build()

	player = PLAYER_SCENE.instantiate() as Player3D
	player.name = "Player1"
	player.position = Grid.center(BrokerLayout.PLAYER_START)
	add_child(player)

	manager = BrokerManager.new()
	manager.name = "BrokerManager"
	manager.world = self
	add_child(manager)
	for node in house.find_children("*", "Station3D", true, false):
		var station := node as Station3D
		if station.station_id != &"":
			manager.stations[station.station_id] = station

	_board = Label3D.new()
	_board.font_size = 44
	_board.pixel_size = 0.0055
	_board.outline_size = 14
	_board.outline_modulate = Color(0.12, 0.08, 0.15)
	_board.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_board.no_depth_test = true
	_board.render_priority = 5
	_board.position = Vector3(6.5, 2.7, 2.6)
	add_child(_board)

	hud = CrimeHUD.new()
	hud.name = "CrimeHUD"
	add_child(hud)
	Campaign.inventory_changed.connect(_refresh)
	_refresh()
	GameManager.decay_per_second = 0.05

	await get_tree().create_timer(0.8).timeout
	var broker := manager.stations.get(&"broker_npc") as Station3D
	if broker != null:
		var mood := "HIGH demand today!" if Campaign.market > 1.12 else ("Slow day... low prices." if Campaign.market < 0.95 else "Fair prices today.")
		SpeechBubble.say(broker, "Psst... got any files? %s" % mood, Item3D.ICONS.get(&"broker"), Color(0.6, 0.45, 0.7), Vector3(0.6, 2.1, 0.0), 1.0)


func _refresh() -> void:
	var lines := PackedStringArray(["TODAY'S PRICES  (x%.2f)" % Campaign.market])
	for id in Campaign.INTEL:
		lines.append("%s   $ %d" % [String(Campaign.INTEL[id]["name"]).to_upper(), int(int(Campaign.INTEL[id]["price"]) * Campaign.market)])
	lines.append("")
	lines.append("YOU CARRY: %d files = $ %d" % [Campaign.intel_count(), Campaign.intel_value()])
	_board.text = "\n".join(lines)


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
