extends Node3D
## Day 1 scene: starts the game and handles pause / restart keys.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # so Esc can un-pause
	if GameMode.is_crime():
		Campaign.begin_if_needed() # coming home from the bank keeps the story going
		Campaign.destinations_requested.connect(_start_home_drive)
		var tip := Label.new()
		tip.text = "U  upgrade our home"
		tip.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		tip.position = Vector2(20, -44)
		tip.add_theme_font_size_override("font_size", 20)
		tip.add_theme_color_override("font_color", Color.WHITE)
		tip.add_theme_constant_override("outline_size", 8)
		tip.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.05))
		var tip_layer := CanvasLayer.new()
		tip_layer.add_child(tip)
		add_child(tip_layer)
		var crime_hud := CrimeHUD.new()
		crime_hud.name = "CrimeHUD"
		add_child(crime_hud)
	else:
		GameManager.start_game()


func _open_home_menu() -> void:
	if get_node_or_null("HomeMenu") != null:
		return
	var menu := HomeMenu.new()
	menu.name = "HomeMenu"
	add_child(menu)
	var before := Campaign.home_upgrades.size()
	menu.closed.connect(func() -> void:
		if Campaign.home_upgrades.size() != before:
			get_tree().reload_current_scene()) # the new props appear


func _unhandled_input(event: InputEvent) -> void:
	if GameMode.is_crime() and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_U \
			and GameManager.state == GameManager.GameState.PLAYING:
		_open_home_menu()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		if GameManager.state == GameManager.GameState.PLAYING:
			GameManager.pause_game()
		elif GameManager.state == GameManager.GameState.PAUSED:
			GameManager.resume_game()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and (GameManager.state == GameManager.GameState.GAME_OVER or GameManager.state == GameManager.GameState.VICTORY):
		_restart() # click anywhere on the result screen
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and GameManager.state == GameManager.GameState.PAUSED and not DebugConsole.is_open():
		GameManager.resume_game()
	elif event.is_action_pressed("ui_accept") and (GameManager.state == GameManager.GameState.GAME_OVER or GameManager.state == GameManager.GameState.VICTORY):
		_restart()


func _restart() -> void:
	if GameMode.is_crime():
		Campaign.restart_run()
	else:
		GameManager.start_game()


func _start_home_drive() -> void:
	if get_node_or_null("HomeDrive") != null or Campaign.home_driving:
		return
	var drive := HomeDrive.new()
	drive.name = "HomeDrive"
	add_child(drive)
	drive.setup($World)


func _open_car_menu() -> void:
	if get_node_or_null("CarMenu") != null:
		return
	var menu := CarMenu.new()
	menu.name = "CarMenu"
	add_child(menu)
