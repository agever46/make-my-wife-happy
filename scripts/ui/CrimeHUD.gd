class_name CrimeHUD
extends CanvasLayer
## HUD of the crime game. At home: what the wife wants now and how much money you have for it.
## In the heist: health, loot, alarm / police countdown and a crosshair at the mouse.

const CREAM := Color(1.0, 0.96, 0.87)
const ORANGE := Color(1.0, 0.6, 0.18)
const BROWN := Color(0.33, 0.2, 0.14)
const GOOD := Color(0.36, 0.84, 0.4)
const BAD := Color(0.96, 0.32, 0.3)

var _root: Control
# home
var _demand_panel: PanelContainer
var _demand_icon: TextureRect
var _demand_title: Label
var _demand_price: Label
var _demand_bar: ProgressBar
var _demand_hint: Label
var _rank_panel: PanelContainer
var _rank_label: Label
var _rank_bar: ProgressBar
var _heat_label: Label
var _honest_label: Label
var _honest_bar: ProgressBar
# heist
var _heist_box: Control
var _health_bar: ProgressBar
var _health_label: Label
var _health_fill: StyleBoxFlat
var _loot_label: Label
var _intel_label: Label
var _risk_label: Label
var _weapon_icon: TextureRect
var _weapon_name: Label
var _alarm_panel: PanelContainer
var _alarm_label: Label
var _crosshair: Control
var _heist_mode := false
var _flash: ColorRect


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build_demand_panel()
	_build_rank_panel()
	_build_heist_hud()
	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.color = Color(1, 0.1, 0.1, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_flash)
	Campaign.demand_changed.connect(_on_demand_changed)
	GameManager.money_changed.connect(func(_n: int, _o: int) -> void: _refresh_demand())
	_on_demand_changed(Campaign.current())


## Switches between the home panel and the heist HUD.
func set_heist_mode(on: bool) -> void:
	_heist_mode = on
	_demand_panel.visible = not on
	_rank_panel.visible = not on
	_heist_box.visible = on
	_crosshair.visible = on
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if on else Input.MOUSE_MODE_VISIBLE


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	if _heist_mode:
		_update_alarm()
		var playing := GameManager.is_playing() and not get_tree().paused
		var rig := get_tree().get_first_node_in_group("camera_rig") as CameraRig
		if rig != null and rig.chase:
			# chase camera: the crosshair is the middle of the screen, the camera rig captures / frees the mouse
			_crosshair.position = get_viewport().get_visible_rect().size * 0.5
		else:
			_crosshair.position = get_viewport().get_mouse_position()
			# The system cursor comes back when the game is not running (pause, results).
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if playing else Input.MOUSE_MODE_VISIBLE
		_crosshair.visible = playing


# --- home ---------------------------------------------------------------------------

func _style(bg: Color, border: Color, radius: int, border_width: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(10)
	s.shadow_color = Color(0, 0, 0, 0.3)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 4)
	return s


func _label(text: String, size: int, color: Color = BROWN) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _bar(height: float, fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	var fill := _style(fill_color, Color(1, 1, 1, 0.6), int(height / 2), 2)
	fill.set_content_margin_all(0)
	fill.shadow_size = 0
	var bg := _style(Color(0.3, 0.2, 0.18), BROWN, int(height / 2), 2)
	bg.set_content_margin_all(0)
	bg.shadow_size = 0
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func _build_demand_panel() -> void:
	_demand_panel = PanelContainer.new()
	_demand_panel.add_theme_stylebox_override("panel", _style(CREAM, Color(0.78, 0.45, 0.85), 24))
	_demand_panel.scale = Vector2(0.68, 0.68) # small, in the top-right corner
	_root.add_child(_demand_panel)
	_demand_panel.resized.connect(_place_demand_panel)
	_root.resized.connect(_place_demand_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_demand_panel.add_child(row)
	var icon_bg := PanelContainer.new()
	icon_bg.add_theme_stylebox_override("panel", _style(Color(1.0, 0.9, 0.95), Color(0.78, 0.45, 0.85), 18, 3))
	row.add_child(icon_bg)
	_demand_icon = TextureRect.new()
	_demand_icon.custom_minimum_size = Vector2(58, 58)
	_demand_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_demand_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_bg.add_child(_demand_icon)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(220, 0)
	col.add_theme_constant_override("separation", 3)
	row.add_child(col)
	col.add_child(_label("SHE WANTS", 12, Color(0.6, 0.3, 0.7)))
	_demand_title = _label("", 18)
	col.add_child(_demand_title)
	_demand_price = _label("", 15, BROWN.lightened(0.15))
	col.add_child(_demand_price)
	_demand_bar = _bar(14.0, GOOD)
	col.add_child(_demand_bar)
	_demand_hint = _label("", 12, BROWN.lightened(0.25))
	_demand_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_demand_hint.custom_minimum_size = Vector2(220, 0)
	col.add_child(_demand_hint)
	col.add_child(HSeparator.new())
	col.add_child(_label("OR, HONESTLY", 12, Color(0.2, 0.55, 0.3)))
	_honest_label = _label("", 14)
	_honest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_honest_label.custom_minimum_size = Vector2(220, 0)
	col.add_child(_honest_label)
	_honest_bar = _bar(10.0, Color(0.35, 0.75, 0.45))
	col.add_child(_honest_bar)
	Campaign.honest_changed.connect(_refresh_honest)
	_refresh_honest()


## Right edge of the (scaled) demand panel sits 10 px from the right edge of the screen.
func _place_demand_panel() -> void:
	_demand_panel.position = Vector2(_root.size.x - 10.0 - _demand_panel.size.x * _demand_panel.scale.x, 8.0)


func _build_rank_panel() -> void:
	_rank_panel = PanelContainer.new()
	_rank_panel.add_theme_stylebox_override("panel", _style(CREAM, Color(0.85, 0.55, 0.2), 18, 3))
	_rank_panel.position = Vector2(12, 84)
	_rank_panel.scale = Vector2(0.7, 0.7)
	_root.add_child(_rank_panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(318, 0)
	col.add_theme_constant_override("separation", 2)
	_rank_panel.add_child(col)
	_rank_label = _label("", 15)
	col.add_child(_rank_label)
	_rank_bar = _bar(10.0, Color(0.95, 0.65, 0.2))
	_rank_bar.max_value = 1.0
	col.add_child(_rank_bar)
	_cuffs = Cuffs.new()
	col.add_child(_cuffs)
	_heat_label = _label("", 14)
	col.add_child(_heat_label)
	Campaign.standing_changed.connect(_refresh_rank)
	_refresh_rank()


func _refresh_rank() -> void:
	var r := Campaign.rank()
	_rank_label.text = "RANK %d / %d  -  %s" % [r, Reputation.RANK_COUNT, Reputation.title(r)]
	_rank_bar.value = Campaign.rank_progress()
	var stars := Campaign.heat_cuffs()
	_cuffs.count = stars
	_cuffs.queue_redraw()
	_heat_label.text = ""
	_heat_label.add_theme_color_override("font_color", Color(0.3, 0.55, 0.3).lerp(Color(0.85, 0.15, 0.15), float(stars) / 5.0))
	if Campaign.family_level() > 0:
		_heat_label.text += "   FAMILY %s" % ("quiet" if Campaign.tribute_left > 0.0 else "HUNTING YOU" if Campaign.family_level() >= 3 else "watching")


func _refresh_honest() -> void:
	var req := Campaign.honest_request()
	_honest_label.text = "%s: earn $%s legally  (%s / %s)" % [String(req["title"]), _money(int(req["target"])), _money(Campaign.honest_progress), _money(int(req["target"]))]
	_honest_bar.max_value = int(req["target"])
	_honest_bar.value = Campaign.honest_progress


func _on_demand_changed(demand: Dictionary) -> void:
	_demand_icon.texture = Item3D.ICONS.get(demand["icon"])
	_demand_title.text = String(demand["short"])
	_demand_price.text = "$ %s" % _money(int(demand["price"]))
	_refresh_demand()


func _refresh_demand() -> void:
	var price := int(Campaign.current()["price"])
	_demand_bar.max_value = price
	if Campaign.has_current_gift():
		_demand_bar.value = price
		_demand_hint.text = "Bought! Give it to her (hold E at the couch)"
	elif GameManager.money >= price:
		_demand_bar.value = price
		_demand_hint.text = "Enough money! Buy it at the Shopping Mall"
	else:
		_demand_bar.value = mini(GameManager.money, price)
		_demand_hint.text = "Need $ %s more - rob a bank! (the car in the yard)" % _money(price - GameManager.money)


func _money(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out


# --- heist --------------------------------------------------------------------------------

func _build_heist_hud() -> void:
	_heist_box = Control.new()
	_heist_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_heist_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heist_box.visible = false
	_root.add_child(_heist_box)

	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", _style(CREAM, BAD, 22))
	left.position = Vector2(14, 84) # under the wife meter, small: the heist is what you look at
	left.scale = Vector2(0.78, 0.78)
	_heist_box.add_child(left)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(190, 0)
	col.add_theme_constant_override("separation", 2)
	left.add_child(col)
	_risk_label = _label("", 12, BAD.darkened(0.2))
	col.add_child(_risk_label)
	_health_label = _label("HEALTH  100 / 100", 13, BAD.darkened(0.2))
	col.add_child(_health_label)
	_health_bar = _bar(16.0, Color(0.35, 0.8, 0.4))
	_health_bar.max_value = 100.0
	_health_bar.value = 100.0
	_health_fill = _health_bar.get_theme_stylebox("fill") as StyleBoxFlat
	col.add_child(_health_bar)
	_loot_label = _label("LOOT  $ 0", 20)
	col.add_child(_loot_label)
	_intel_label = _label("", 16, Color(0.2, 0.45, 0.65))
	_intel_label.visible = false
	col.add_child(_intel_label)
	var gun_row := HBoxContainer.new()
	gun_row.add_theme_constant_override("separation", 8)
	col.add_child(gun_row)
	_weapon_icon = TextureRect.new()
	_weapon_icon.custom_minimum_size = Vector2(44, 32)
	_weapon_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_weapon_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gun_row.add_child(_weapon_icon)
	var gun_col := VBoxContainer.new()
	gun_row.add_child(gun_col)
	_weapon_name = _label("", 16)
	gun_col.add_child(_weapon_name)
	gun_col.add_child(_label("1-4 / wheel", 10, BROWN.lightened(0.3)))
	Campaign.inventory_changed.connect(_refresh_weapon)
	_refresh_weapon()

	_alarm_panel = PanelContainer.new()
	_alarm_panel.add_theme_stylebox_override("panel", _style(Color(0.98, 0.9, 0.9), BAD, 24, 5))
	_alarm_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_alarm_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_alarm_panel.position = Vector2(0, 100)
	_alarm_panel.visible = false
	_heist_box.add_child(_alarm_panel)
	_alarm_label = _label("", 24, BAD.darkened(0.15))
	_alarm_panel.add_child(_alarm_label)

	_crosshair = Control.new()
	_crosshair.visible = false
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair.z_index = 100
	_crosshair.draw.connect(func() -> void:
		_crosshair.draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 28, Color(1, 1, 1, 0.95), 2.5)
		_crosshair.draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 28, Color(0.1, 0.05, 0.1, 0.5), 1.0)
		for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			_crosshair.draw_line(dir * 7.0, dir * 20.0, Color(1, 1, 1, 0.95), 2.5)
		_crosshair.draw_circle(Vector2.ZERO, 2.0, Color(1.0, 0.3, 0.3)))
	_root.add_child(_crosshair)


func _refresh_weapon() -> void:
	var def := Weapons.get_def(Campaign.equipped)
	_weapon_icon.texture = Item3D.ICONS.get(def["icon"])
	_weapon_name.text = String(def["name"]).to_upper()


func set_health(value: float, max_value: float) -> void:
	_health_bar.max_value = max_value
	_health_bar.value = value
	_health_label.text = "HEALTH  %d / %d" % [ceili(value), int(max_value)]
	var ratio := value / maxf(max_value, 1.0)
	# green when healthy, orange, then red
	_health_fill.bg_color = Color(0.35, 0.8, 0.4) if ratio > 0.6 else (Color(0.95, 0.65, 0.2) if ratio > 0.3 else BAD)


## A red flash at the screen edges when the player is hit.
func flash_damage() -> void:
	_flash.color.a = 0.3
	create_tween().tween_property(_flash, "color:a", 0.0, 0.35)


## The risk level of this place (EASY / MEDIUM / HARD).
func set_risk(text: String, color: Color) -> void:
	_risk_label.text = "RISK: %s" % text
	_risk_label.add_theme_color_override("font_color", color.darkened(0.35))


func set_intel(count: int, value: int) -> void:
	_intel_label.visible = count > 0
	_intel_label.text = "FILES  %d   (about $ %s)" % [count, _money(value)]


func set_loot(amount: int) -> void:
	_loot_label.text = "LOOT  $ %s" % _money(amount)


func _update_alarm() -> void:
	var heist := Campaign.heist
	if heist == null:
		_alarm_panel.visible = false
		return
	var text: String = heist.status_text()
	_alarm_panel.visible = text != ""
	_alarm_label.text = text
	_alarm_panel.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() / 130.0)


var _cuffs: Cuffs


## The heat meter: five pairs of handcuffs, filled in as the police get angrier (0..5).
class Cuffs extends Control:
	var count := 0

	func _init() -> void:
		custom_minimum_size = Vector2(190, 30)

	func _draw() -> void:
		for i in 5:
			var on := i < count
			var c := Color(1.0, 0.35, 0.3) if on else Color(0.55, 0.55, 0.6, 0.55)
			var o := Vector2(18.0 + i * 36.0, 15.0)
			draw_arc(o + Vector2(-8.0, 0.0), 7.0, 0.0, TAU, 16, c, 3.0)
			draw_arc(o + Vector2(8.0, 0.0), 7.0, 0.0, TAU, 16, c, 3.0)
			draw_line(o + Vector2(-1.0, 0.0), o + Vector2(1.0, 0.0), c, 3.0)
