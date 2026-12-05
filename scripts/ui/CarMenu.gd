class_name CarMenu
extends CanvasLayer
## "Where to?" menu that opens when you use the car at home: City Bank, Downtown Bank, Gun Shop.
## Click a card or press 1 / 2 / 3. Esc or "Stay home" closes it. The game is paused while it is open.

const CREAM := Color(1.0, 0.96, 0.87)
const ORANGE := Color(1.0, 0.6, 0.18)
const BROWN := Color(0.33, 0.2, 0.14)

var _ids: Array[StringName] = []
var _was_paused := false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_was_paused = get_tree().paused
	get_tree().paused = true
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.03, 0.1, 0.65)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(CREAM, ORANGE, 40, 8))
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	var title := Label.new()
	title.text = "WHERE TO?"
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", BROWN)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	var index := 1
	for id in Campaign.DESTINATIONS:
		_ids.append(id)
		row.add_child(_card(id, index))
		index += 1

	var stay := Button.new()
	stay.text = "Stay home  (Esc)"
	stay.add_theme_font_size_override("font_size", 18)
	stay.add_theme_stylebox_override("normal", _style(Color(0.9, 0.85, 0.78), BROWN, 18, 3))
	stay.add_theme_stylebox_override("hover", _style(Color(1.0, 0.93, 0.8), ORANGE, 18, 3))
	stay.add_theme_stylebox_override("pressed", _style(Color(0.85, 0.8, 0.72), BROWN, 18, 3))
	stay.add_theme_color_override("font_color", BROWN)
	stay.pressed.connect(close)
	col.add_child(stay)


func _card(id: StringName, number: int) -> Button:
	var info: Dictionary = Campaign.DESTINATIONS[id]
	var unlocked := Campaign.destination_unlocked(id)
	var button := Button.new()
	button.custom_minimum_size = Vector2(250, 270)
	button.disabled = not unlocked
	button.add_theme_stylebox_override("normal", _style(Color(1.0, 0.98, 0.93), ORANGE, 28, 4))
	button.add_theme_stylebox_override("hover", _style(Color(1.0, 0.9, 0.7), Color(1.0, 0.45, 0.1), 28, 6))
	button.add_theme_stylebox_override("pressed", _style(Color(1.0, 0.85, 0.6), Color(1.0, 0.45, 0.1), 28, 6))
	button.add_theme_stylebox_override("disabled", _style(Color(0.85, 0.83, 0.8), Color(0.55, 0.5, 0.5), 28, 4))
	button.pressed.connect(_choose.bind(id))

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	button.add_child(col)
	var key := _label("[ %d ]" % number, 16, BROWN.lightened(0.3))
	col.add_child(key)
	var icon := TextureRect.new()
	icon.texture = Item3D.ICONS.get(info["icon"])
	icon.custom_minimum_size = Vector2(96, 96)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.modulate = Color.WHITE if unlocked else Color(0.5, 0.5, 0.5)
	col.add_child(icon)
	col.add_child(_label(String(info["title"]).to_upper(), 24, BROWN))
	var desc := _label(String(info["desc"]) if unlocked else "LOCKED: rob the City Bank first.", 14, BROWN.lightened(0.2))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(210, 0)
	col.add_child(desc)
	return button


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _style(bg: Color, border: Color, radius: int, border_width: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(14)
	s.shadow_color = Color(0, 0, 0, 0.3)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 4)
	return s


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < _ids.size():
			_choose(_ids[index])
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()


func _choose(id: StringName) -> void:
	if not Campaign.destination_unlocked(id):
		return
	get_tree().paused = _was_paused
	Campaign.go_to(id)
	queue_free()


func close() -> void:
	get_tree().paused = _was_paused
	queue_free()
