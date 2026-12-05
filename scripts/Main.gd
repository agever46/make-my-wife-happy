extends Node3D
## Day 1 scene: starts the game and handles pause / restart keys.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # so Esc can un-pause
	if GameMode.is_crime():
		Campaign.begin_if_needed() # coming home from the bank keeps the story going
		Campaign.destinations_requested.connect(_open_car_menu)
		var crime_hud := CrimeHUD.new()
		crime_hud.name = "CrimeHUD"
		add_child(crime_hud)
	else:
		GameManager.start_game()


func _unhandled_input(event: InputEvent) -> void:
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


func _open_car_menu() -> void:
	if get_node_or_null("CarMenu") != null:
		return
	var menu := CarMenu.new()
	menu.name = "CarMenu"
	add_child(menu)
