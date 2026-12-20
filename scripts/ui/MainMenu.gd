extends Control
## Main menu: Continue / New Game / How to Play / Quit.
## Built in code like the rest of the UI. English only, per project rules.

const CREAM := Color(1.0, 0.96, 0.87)
const ORANGE := Color(1.0, 0.6, 0.18)
const PINK := Color(0.98, 0.45, 0.62)
const BROWN := Color(0.33, 0.2, 0.14)
const SKY := Color(0.45, 0.78, 0.95)
const SKY_LOW := Color(0.98, 0.85, 0.62)

var _how_panel: PanelContainer
var _confirm_panel: PanelContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_background()
	_build_title()
	_build_buttons()
	_build_how_panel()
	_build_confirm_panel()


func _build_background() -> void:
	var sky := ColorRect.new()
	sky.color = SKY
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sky)
	var glow := ColorRect.new()
	glow.color = SKY_LOW
	glow.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	glow.offset_top = -300
	add_child(glow)
	var ground := ColorRect.new()
	ground.color = Color(0.42, 0.72, 0.38)
	ground.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ground.offset_top = -110
	add_child(ground)
	# Simple skyline silhouettes.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var x := -20.0
	while x < 1320.0:
		var w := rng.randf_range(70.0, 130.0)
		var h := rng.randf_range(120.0, 300.0)
		var b := ColorRect.new()
		b.color = Color(0.55, 0.62, 0.78, 0.85)
		b.position = Vector2(x, 720.0 - 110.0 - h)
		b.size = Vector2(w, h)
		add_child(b)
		x += w + rng.randf_range(6.0, 26.0)


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.06, 0.9))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Centre a control on its anchor point using offsets directly.
## (Setting .position/.size here is wrong: position is absolute, so a
## centre-anchored panel ended up cut off in the top-left corner.)
func _place_centred(c: Control, width: float, top: float, height: float) -> void:
	c.grow_horizontal = Control.GROW_DIRECTION_BOTH
	c.grow_vertical = Control.GROW_DIRECTION_BOTH
	c.offset_left = -width * 0.5
	c.offset_right = width * 0.5
	c.offset_top = top
	c.offset_bottom = top + height


func _build_title() -> void:
	var title := _label("MAKE MY WIFE HAPPY", 84, CREAM)
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_place_centred(title, 1280, 70, 110)
	add_child(title)
	var sub := _label("She wants gifts. You need money. The bank has money.", 30, Color.WHITE)
	sub.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_place_centred(sub, 1280, 185, 44)
	add_child(sub)


func _button(text: String, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(380, 68)
	b.add_theme_font_size_override("font_size", 34)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = color
	normal.corner_radius_top_left = 18
	normal.corner_radius_top_right = 18
	normal.corner_radius_bottom_left = 18
	normal.corner_radius_bottom_right = 18
	normal.border_color = BROWN
	normal.border_width_left = 4
	normal.border_width_right = 4
	normal.border_width_top = 4
	normal.border_width_bottom = 4
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.18)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = color.darkened(0.15)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b


func _build_buttons() -> void:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	_place_centred(box, 380, -40, 320)
	box.add_theme_constant_override("separation", 18)
	add_child(box)
	if Campaign.has_save():
		var cont := _button("CONTINUE", Color(0.36, 0.72, 0.4))
		cont.pressed.connect(_on_continue)
		box.add_child(cont)
		cont.grab_focus()
	var new_game := _button("NEW GAME", ORANGE)
	new_game.pressed.connect(_on_new_game)
	box.add_child(new_game)
	if not Campaign.has_save():
		new_game.grab_focus()
	var how := _button("HOW TO PLAY", Color(0.35, 0.55, 0.85))
	how.pressed.connect(func() -> void: _how_panel.visible = true)
	box.add_child(how)
	var quit := _button("QUIT", Color(0.75, 0.4, 0.42))
	quit.pressed.connect(func() -> void: get_tree().quit())
	box.add_child(quit)


func _panel() -> PanelContainer:
	var p := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(CREAM, 0.98)
	style.corner_radius_top_left = 22
	style.corner_radius_top_right = 22
	style.corner_radius_bottom_left = 22
	style.corner_radius_bottom_right = 22
	style.border_color = BROWN
	style.border_width_left = 5
	style.border_width_right = 5
	style.border_width_top = 5
	style.border_width_bottom = 5
	style.content_margin_left = 36
	style.content_margin_right = 36
	style.content_margin_top = 28
	style.content_margin_bottom = 28
	p.add_theme_stylebox_override("panel", style)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.visible = false
	add_child(p)
	return p


func _build_how_panel() -> void:
	_how_panel = _panel()
	_place_centred(_how_panel, 880, -320, 640)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_how_panel.add_child(v)
	var head := _label("HOW TO PLAY", 44, PINK)
	head.add_theme_constant_override("outline_size", 0)
	v.add_child(head)
	var body := Label.new()
	body.text = "Your wife wants expensive gifts. Keep the Wife-O-Meter\nabove zero, or she leaves!\n\n1. See what she wants (top of the screen at home).\n2. Take the car in the yard and drive to the bank.\n3. Rob it, escape the police, hide until the heat cools.\n4. Buy the gift at the Shopping Mall and bring it home.\n\nMove / drive:  WASD or arrows\nGet in / out of the car:  E or SPACE (everywhere)\nInteract, loot, give gift:  hold E or SPACE\nShoot:  mouse aim + hold left button\nPause:  ESC"
	body.add_theme_font_size_override("font_size", 23)
	body.add_theme_color_override("font_color", BROWN)
	v.add_child(body)
	var close := _button("GOT IT!", ORANGE)
	close.pressed.connect(func() -> void: _how_panel.visible = false)
	v.add_child(close)


func _build_confirm_panel() -> void:
	_confirm_panel = _panel()
	_place_centred(_confirm_panel, 760, -170, 340)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	_confirm_panel.add_child(v)
	var head := _label("START OVER?", 44, PINK)
	head.add_theme_constant_override("outline_size", 0)
	v.add_child(head)
	var body := Label.new()
	body.text = "A saved family already exists.\nNew Game deletes it: gifts, cars, money, everything."
	body.add_theme_font_size_override("font_size", 27)
	body.add_theme_color_override("font_color", BROWN)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	v.add_child(row)
	var yes := _button("YES, START OVER", Color(0.85, 0.35, 0.35))
	yes.custom_minimum_size = Vector2(320, 64)
	yes.pressed.connect(_start_new_game)
	row.add_child(yes)
	var no := _button("KEEP MY FAMILY", Color(0.36, 0.72, 0.4))
	no.custom_minimum_size = Vector2(320, 64)
	no.pressed.connect(func() -> void: _confirm_panel.visible = false)
	row.add_child(no)


func _on_continue() -> void:
	get_tree().change_scene_to_file(Campaign.HOME_SCENE)


func _on_new_game() -> void:
	if Campaign.has_save():
		_confirm_panel.visible = true
	else:
		_start_new_game()


func _start_new_game() -> void:
	Campaign.new_game()
