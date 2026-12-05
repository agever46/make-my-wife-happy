class_name HomeMenu
extends CanvasLayer
## Upgrades for the family home (press U at home). Click a row or press 1-3. ESC / U closes.

signal closed

var _rows := {}
var _msg: Label


func _ready() -> void:
	layer = 12
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.99, 0.95, 0.88)
	style.border_color = Color(0.9, 0.6, 0.3)
	style.set_border_width_all(6)
	style.set_corner_radius_all(24)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(620, 0)
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	var title := Label.new()
	title.text = "OUR HOME  -  upgrades stay with the family, whatever happens"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.7, 0.4, 0.15))
	col.add_child(title)
	for id in HomeUpgrades.ORDER:
		var row := Button.new()
		row.focus_mode = Control.FOCUS_NONE
		row.custom_minimum_size = Vector2(0, 64)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var uid: StringName = id
		row.pressed.connect(func() -> void: _buy(uid))
		col.add_child(row)
		_rows[id] = row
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
	var i := 1
	for id in HomeUpgrades.ORDER:
		var u := HomeUpgrades.get_upgrade(id)
		var owned: bool = id in Campaign.home_upgrades
		_rows[id].text = "%d   %s   %s\n      %s" % [i, String(u["name"]), "(bought)" if owned else "$%d" % int(u["price"]), String(u["effect"])]
		(_rows[id] as Button).disabled = owned
		i += 1


func _buy(id: StringName) -> void:
	var result := Campaign.buy_home_upgrade(id)
	_msg.text = result
	_refresh()


func _close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.physical_keycode
		if k == KEY_ESCAPE or k == KEY_U:
			_close()
		elif k >= KEY_1 and k < KEY_1 + HomeUpgrades.ORDER.size():
			_buy(HomeUpgrades.ORDER[k - KEY_1])
		get_viewport().set_input_as_handled()
