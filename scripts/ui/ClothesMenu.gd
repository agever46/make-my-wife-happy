class_name ClothesMenu
extends CanvasLayer
## The Fashion House: buy and wear clothes. Opens when you stand at the shop door.
## Dark clothes make the police see you from less far (Outfits.gd). Click a row, or press 1-5. ESC / SPACE leaves.

signal closed
signal outfit_changed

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
	style.bg_color = Color(0.99, 0.95, 0.9)
	style.border_color = Color(0.45, 0.6, 0.95)
	style.set_border_width_all(6)
	style.set_corner_radius_all(24)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(560, 0)
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	var title := Label.new()
	title.text = "FASHION HOUSE"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.25, 0.35, 0.7))
	col.add_child(title)
	var i := 1
	for id in Outfits.ORDER:
		var row := Button.new()
		row.focus_mode = Control.FOCUS_NONE
		row.custom_minimum_size = Vector2(0, 54)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var oid: StringName = id
		row.pressed.connect(func() -> void: _choose(oid))
		col.add_child(row)
		_rows[id] = row
		i += 1
	_msg = Label.new()
	_msg.add_theme_font_size_override("font_size", 16)
	_msg.add_theme_color_override("font_color", Color(0.7, 0.3, 0.2))
	col.add_child(_msg)
	var close := Button.new()
	close.text = "LEAVE  [ESC]"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close)
	col.add_child(close)
	_refresh()


func _refresh() -> void:
	var i := 1
	for id in Outfits.ORDER:
		var o := Outfits.get_outfit(id)
		var row: Button = _rows[id]
		var state := ""
		if Campaign.outfit == id:
			state = "  (wearing)"
		elif id in Campaign.outfits_owned:
			state = "  (yours: click to wear)"
		else:
			state = "  $%d" % int(o["price"])
		row.text = "%d   %s%s   -   %s" % [i, String(o["name"]), state, String(o["note"])]
		i += 1


func _choose(id: StringName) -> void:
	if Campaign.outfit == id:
		return
	var o := Outfits.get_outfit(id)
	if id not in Campaign.outfits_owned:
		if GameManager.money < int(o["price"]):
			_msg.text = "You cannot afford the %s ($%d)" % [String(o["name"]), int(o["price"])]
			return
		GameManager.add_money(-int(o["price"]))
		Campaign.outfits_owned.append(id)
		if id == &"suit":
			GameManager.add_happiness(10.0)
			EventManager.announcement.emit("She loves the suit!")
	Campaign.outfit = id
	_msg.text = ""
	_refresh()
	outfit_changed.emit()


func _close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.physical_keycode
		if k == KEY_ESCAPE or k == KEY_SPACE:
			_close()
		elif k >= KEY_1 and k <= KEY_5:
			var idx := k - KEY_1
			if idx < Outfits.ORDER.size():
				_choose(Outfits.ORDER[idx])
		get_viewport().set_input_as_handled()
