extends Node3D
## Day 1 scene: starts the game and handles pause / restart keys.

var _rig: CameraRig
var _player: Player3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # so Esc can un-pause
	# Third-person camera behind the husband at home too (V = top view):
	# characters read big, walls between camera and husband are cut away.
	_rig = get_node_or_null("CameraRig") as CameraRig
	if _rig != null:
		_rig.chase_distance_foot = 3.6
		_rig.chase_fade_walls = true
		_rig.enable_chase()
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
		if not Campaign.tutorial_seen and Campaign.index == 0 and Campaign.heists_done == 0:
			_show_tutorial()
	else:
		GameManager.start_game()


func _process(_delta: float) -> void:
	if _rig == null:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("players") as Player3D
	if _player != null:
		# Chase view: the mouse looks around, WASD walks. Top view (V): click-to-walk is back,
		# so the mouse is never completely dead at home.
		_player.mouse_control = not _rig.chase
		_player.input_yaw = _rig.yaw
	_rig.capture_allowed = get_node_or_null("HomeMenu") == null and get_node_or_null("Tutorial") == null and not DebugConsole.is_open()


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
	if GameMode.is_crime() and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_H:
		_show_tutorial()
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


## First-run help card at home. Dismissed once, remembered in the save. H brings it back.
func _show_tutorial() -> void:
	if get_node_or_null("Tutorial") != null:
		return
	var layer := CanvasLayer.new()
	layer.name = "Tutorial"
	layer.layer = 8
	add_child(layer)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 0.96, 0.87, 0.97)
	style.corner_radius_top_left = 20
	style.corner_radius_top_right = 20
	style.corner_radius_bottom_left = 20
	style.corner_radius_bottom_right = 20
	style.border_color = Color(0.33, 0.2, 0.14)
	style.border_width_left = 5
	style.border_width_right = 5
	style.border_width_top = 5
	style.border_width_bottom = 5
	style.content_margin_left = 32
	style.content_margin_right = 32
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.position = Vector2(-430, -440)
	panel.size = Vector2(860, 410)
	layer.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var head := Label.new()
	head.text = "YOUR FIRST GIFT"
	head.add_theme_font_size_override("font_size", 36)
	head.add_theme_color_override("font_color", Color(0.98, 0.45, 0.62))
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	var body := Label.new()
	body.text = "She wants a GOLD NECKLACE ($1,200). The Wife-O-Meter (top)\nis her patience - do not let it hit zero!\n\n1. Walk to the car in the yard, hold E or SPACE to get in,\n   E or SPACE gets you out again.\n2. Drive with WASD to the CITY BANK (follow NEXT).\n3. Inside: hold E to loot, mouse + left button to shoot.\n4. Escape, lose the police, buy the necklace at the MALL,\n   bring it home and hold E at the couch."
	body.add_theme_font_size_override("font_size", 24)
	body.add_theme_color_override("font_color", Color(0.33, 0.2, 0.14))
	v.add_child(body)
	var ok := Button.new()
	ok.text = "LET'S GO!"
	ok.custom_minimum_size = Vector2(260, 56)
	ok.add_theme_font_size_override("font_size", 28)
	ok.pressed.connect(func() -> void:
		Campaign.tutorial_seen = true
		Campaign.save_game()
		layer.queue_free())
	v.add_child(ok)
