class_name HomeMenu
extends CanvasLayer
## Upgrades for the family home (press U at home): the house, comfort, safes, security, luxury. Click an item to buy it.
## Also shows the raid log (what thieves tried). ESC / U closes.

signal closed

var _buttons := {}
var _msg: Label
var _header: Label
var _log: Label


func _ready() -> void:
	layer = 12
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.99, 0.95, 0.88)
	style.border_color = Color(0.9, 0.6, 0.3)
	style.set_border_width_all(6)
	style.set_corner_radius_all(24)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(700, 0)
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	_header = Label.new()
	_header.add_theme_font_size_override("font_size", 20)
	_header.add_theme_color_override("font_color", Color(0.7, 0.4, 0.15))
	col.add_child(_header)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	for cat in HomeUpgrades.CATEGORIES:
		var h := Label.new()
		h.text = String(cat["name"])
		h.add_theme_font_size_override("font_size", 14)
		h.add_theme_color_override("font_color", Color(0.55, 0.35, 0.2))
		list.add_child(h)
		for id in cat["items"]:
			var b := Button.new()
			b.focus_mode = Control.FOCUS_NONE
			b.custom_minimum_size = Vector2(0, 52)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var uid: StringName = id
			b.pressed.connect(func() -> void: _buy(uid))
			list.add_child(b)
			_buttons[id] = b
	_log = Label.new()
	_log.add_theme_font_size_override("font_size", 13)
	_log.add_theme_color_override("font_color", Color(0.45, 0.3, 0.25))
	_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_log)
	_msg = Label.new()
	_msg.add_theme_font_size_override("font_size", 16)
	_msg.add_theme_color_override("font_color", Color(0.7, 0.3, 0.2))
	col.add_child(_msg)
	var close := Button.new()
	close.text = "CLOSE  [ESC]"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close)
	col.add_child(close)
	_refresh()


func _refresh() -> void:
	_header.text = "OUR HOME: %s    Defense %d    Safe protects %d%%" % [HomeUpgrades.house_name(), HomeUpgrades.defense_points(), int(HomeUpgrades.keep_factor() * 100.0)]
	for id in _buttons:
		var u := HomeUpgrades.get_upgrade(id)
		var b: Button = _buttons[id]
		var blocked := HomeUpgrades.blocked_by(id)
		var status := "(bought)" if HomeUpgrades.owns(id) else blocked if blocked != "" else "$%d" % int(u["price"])
		b.text = "%s   %s\n      %s" % [String(u["name"]), status, String(u["effect"])]
		b.disabled = HomeUpgrades.owns(id) or blocked != ""
	var lines := Campaign.raid_log.slice(maxi(Campaign.raid_log.size() - 4, 0))
	_log.text = "THIEVES:  " + ("nothing yet" if lines.is_empty() else "  |  ".join(lines))


func _buy(id: StringName) -> void:
	_msg.text = Campaign.buy_home_upgrade(id)
	_refresh()


func _close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.physical_keycode
		if k == KEY_ESCAPE or k == KEY_U:
			_close()
		get_viewport().set_input_as_handled()
