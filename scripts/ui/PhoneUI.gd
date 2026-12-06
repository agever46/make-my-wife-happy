class_name PhoneUI
extends CanvasLayer
## The phone (press P). Two apps:
##  TAXI    - call a cab to where you stand (or hide). In 6 s it is there; if the police are close it drives off again.
##            It takes you home: during a chase that ends the chase and the loot is yours. $150.
##  SCANNER - listens to the police radio ($300, one time): a radar of every police unit around you, which ones are
##            coming your way, and the radio chatter. A warning shows up in the chase panel as well.

const TAXI_PRICE := 150
const SCANNER_PRICE := 300
const TAXI_ETA := 6.0
const RADAR_RANGE := 70.0
const TAXI_SEES_POLICE := 12.0 # the driver will not stop with police this close

signal taxi_arrived

var city: CityWorld
var _panel: PanelContainer
var _taxi_btn: Button
var _scan_btn: Button
var _tribute_btn: Button
var _status: Label
var _radar: Control
var _chatter: Label
var _taxi_timer := -1.0
var _heli_btn: Button
var _heli_timer := -1.0
const HELI_ETA := 4.0
const HELI_SEES_POLICE := 6.0 # the pilot can land closer than a taxi can stop
var _prev_dist := {}
var _approach := {}
var _approach_timer := 0.0
var scanner_units: Array = [] # [{pos, kind, dist, approaching}] for the radar and the HUD


func _ready() -> void:
	layer = 9
	var tag := Button.new()
	tag.text = "PHONE  [P]"
	tag.focus_mode = Control.FOCUS_NONE
	tag.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	tag.position = Vector2(16, -64)
	tag.custom_minimum_size = Vector2(150, 44)
	tag.pressed.connect(toggle)
	add_child(tag)
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.11, 0.16, 0.96)
	style.border_color = Color(0.55, 0.8, 0.95)
	style.set_border_width_all(5)
	style.set_corner_radius_all(26)
	style.set_content_margin_all(14)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_panel.position = Vector2(16, -580)
	_panel.visible = false
	add_child(_panel)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(300, 0)
	col.add_theme_constant_override("separation", 8)
	_panel.add_child(col)
	var title := Label.new()
	title.text = "PHONE"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
	col.add_child(title)
	_taxi_btn = Button.new()
	_taxi_btn.focus_mode = Control.FOCUS_NONE
	_taxi_btn.custom_minimum_size = Vector2(0, 46)
	_taxi_btn.pressed.connect(call_taxi)
	col.add_child(_taxi_btn)
	_scan_btn = Button.new()
	_scan_btn.focus_mode = Control.FOCUS_NONE
	_scan_btn.custom_minimum_size = Vector2(0, 46)
	_scan_btn.pressed.connect(_scanner_pressed)
	col.add_child(_scan_btn)
	_tribute_btn = Button.new()
	_tribute_btn.focus_mode = Control.FOCUS_NONE
	_tribute_btn.custom_minimum_size = Vector2(0, 46)
	_tribute_btn.pressed.connect(_tribute_pressed)
	col.add_child(_tribute_btn)
	_heli_btn = Button.new()
	_heli_btn.focus_mode = Control.FOCUS_NONE
	_heli_btn.custom_minimum_size = Vector2(0, 46)
	_heli_btn.pressed.connect(call_helicopter)
	col.add_child(_heli_btn)
	_radar = Radar.new()
	_radar.phone = self
	_radar.custom_minimum_size = Vector2(240, 240)
	col.add_child(_radar)
	_chatter = Label.new()
	_chatter.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chatter.custom_minimum_size = Vector2(280, 54)
	_chatter.add_theme_font_size_override("font_size", 14)
	_chatter.add_theme_color_override("font_color", Color(0.65, 0.95, 0.7))
	col.add_child(_chatter)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 16)
	_status.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	col.add_child(_status)
	_refresh()


func toggle() -> void:
	_panel.visible = not _panel.visible


func is_open() -> bool:
	return _panel.visible


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_P:
			toggle()
			get_viewport().set_input_as_handled()
		elif _panel.visible and event.physical_keycode == KEY_1:
			call_taxi()
		elif _panel.visible and event.physical_keycode == KEY_2:
			_scanner_pressed()
		elif _panel.visible and event.physical_keycode == KEY_4:
			call_helicopter()
		elif _panel.visible and event.physical_keycode == KEY_3:
			_tribute_pressed()


func _refresh() -> void:
	_taxi_btn.text = "1  CALL A TAXI  ($%d)" % TAXI_PRICE if _taxi_timer < 0.0 else "Taxi on its way..."
	_scan_btn.text = "2  POLICE SCANNER" if Campaign.scanner_installed else "2  INSTALL POLICE SCANNER  ($%d)" % SCANNER_PRICE
	_heli_btn.visible = HomeUpgrades.has_ride()
	_heli_btn.text = "4  CALL THE HELICOPTER  ($%d)" % HomeUpgrades.RIDE_PRICE if _heli_timer < 0.0 else "Helicopter on its way..."
	_tribute_btn.visible = Campaign.family_level() > 0
	if Campaign.tribute_left > 0.0:
		_tribute_btn.text = "3  The family is quiet (%d s)" % int(Campaign.tribute_left)
	else:
		_tribute_btn.text = "3  PAY THE VERMILLION FAMILY  ($%d)" % Campaign.tribute_price()
	_radar.visible = Campaign.scanner_installed
	_chatter.visible = Campaign.scanner_installed


func _tribute_pressed() -> void:
	_status.text = Campaign.pay_tribute()
	_refresh()


func _scanner_pressed() -> void:
	if Campaign.scanner_installed:
		return
	if GameManager.money < SCANNER_PRICE:
		_status.text = "You need $%d for the scanner app" % SCANNER_PRICE
		return
	GameManager.add_money(-SCANNER_PRICE)
	Campaign.scanner_installed = true
	_status.text = "Scanner installed. You hear the police radio now"
	_refresh()


func call_taxi() -> void:
	if _taxi_timer >= 0.0:
		return
	if city.driving:
		_status.text = "Get out of the car first (the taxi comes to you)"
		return
	if GameManager.money < TAXI_PRICE:
		_status.text = "You need $%d for the taxi" % TAXI_PRICE
		return
	GameManager.add_money(-TAXI_PRICE)
	_taxi_timer = TAXI_ETA
	_status.text = "Taxi is coming. Stay out of sight!"
	_refresh()


func call_helicopter() -> void:
	if _heli_timer >= 0.0 or not HomeUpgrades.has_ride():
		return
	if city.driving:
		_status.text = "Get out of the car first (the helicopter lands next to you)"
		return
	if GameManager.money < HomeUpgrades.RIDE_PRICE:
		_status.text = "You need $%d for the helicopter" % HomeUpgrades.RIDE_PRICE
		return
	GameManager.add_money(-HomeUpgrades.RIDE_PRICE)
	_heli_timer = HELI_ETA
	_status.text = "Helicopter is coming..."
	_refresh()


func _heli_here() -> void:
	var p := city.player.global_position
	if city.pursuit != null and city.pursuit.is_active() and city.pursuit.nearest_distance() < HELI_SEES_POLICE:
		_status.text = "The pilot saw the police and flew off. No refund"
		EventManager.announcement.emit("The helicopter left: police too close")
		return
	taxi_arrived.emit()
	var heli := ModelLoader.spawn("Car_heli")
	city.add_child(heli)
	heli.position = p + Vector3(0.0, 30.0, 0.0)
	var tw := heli.create_tween()
	tw.tween_property(heli, "position", p + Vector3(2.5, 0.0, 0.0), 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	EventManager.announcement.emit("HELICOPTER!  Climbing aboard...")
	await get_tree().create_timer(1.8).timeout
	city.take_taxi_home()


func _process(delta: float) -> void:
	if city == null or city.player == null:
		return
	_update_scanner(delta)
	if _panel.visible:
		_refresh()
	if _taxi_timer >= 0.0:
		_taxi_timer -= delta
		_status.text = "Taxi arrives in %d s..." % int(ceilf(maxf(_taxi_timer, 0.0)))
		if _taxi_timer < 0.0:
			_taxi_timer = -1.0
			_taxi_here()
			_refresh()
	if _heli_timer >= 0.0:
		_heli_timer -= delta
		_status.text = "Helicopter arrives in %d s..." % int(ceilf(maxf(_heli_timer, 0.0)))
		if _heli_timer < 0.0:
			_heli_timer = -1.0
			_heli_here()
			_refresh()
	if _panel.visible and Campaign.scanner_installed:
		_radar.queue_redraw()


## Called when the cab pulls up.
func _taxi_here() -> void:
	var p := city.player.global_position
	var danger := 999.0
	if city.pursuit != null and city.pursuit.is_active():
		danger = city.pursuit.nearest_distance()
		if city._hiding:
			danger = minf(danger, city.pursuit.nearest_distance() * 1.0)
	if danger < TAXI_SEES_POLICE:
		_status.text = "The driver saw the police and drove off. No refund"
		EventManager.announcement.emit("The taxi drove off: police too close")
		return
	taxi_arrived.emit()
	var taxi := ModelLoader.spawn("Car_taxi")
	city.add_child(taxi)
	taxi.position = p + Vector3(14.0, 0.0, 0.0)
	taxi.rotation.y = -PI * 0.5
	var tw := taxi.create_tween()
	tw.tween_property(taxi, "position", p + Vector3(2.2, 0.0, 0.0), 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	EventManager.announcement.emit("TAXI!  Jumping in...")
	await get_tree().create_timer(1.6).timeout
	city.take_taxi_home()


# --- the scanner ---------------------------------------------------------------------------------

func _update_scanner(delta: float) -> void:
	scanner_units.clear()
	if city.pursuit == null or not city.pursuit.is_active():
		_chatter.text = "Radio: quiet."
		return
	var me := city.player.global_position
	_approach_timer += delta
	var sample := _approach_timer > 1.0
	if sample:
		_approach_timer = 0.0
	var items: Array = []
	for c in city.pursuit.cars:
		if is_instance_valid(c):
			items.append([c, "car"])
	for u in city.pursuit.foot:
		if is_instance_valid(u):
			items.append([u, "dog" if u.has_dog else "foot"])
	for it in items:
		var node: Node3D = it[0]
		var dist := Vector2(node.global_position.x - me.x, node.global_position.z - me.z).length()
		if sample:
			var prev: float = _prev_dist.get(node, dist)
			_approach[node] = dist < prev - 1.5
			_prev_dist[node] = dist
		scanner_units.append({"pos": node.global_position, "kind": it[1], "dist": dist, "approaching": _approach.get(node, false)})
	if Campaign.scanner_installed:
		_chatter.text = _radio_line()


func approaching_count() -> int:
	var n := 0
	for u in scanner_units:
		if u["approaching"] and u["dist"] < 60.0:
			n += 1
	return n


func compass(from: Vector3, to: Vector3) -> String:
	var a := atan2(to.x - from.x, -(to.z - from.z)) # 0 = north (-z), clockwise
	var names := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	return names[int(roundf(a / (PI / 4.0))) % 8 if a >= 0.0 else (int(roundf(a / (PI / 4.0))) + 8) % 8]


func _radio_line() -> String:
	if scanner_units.is_empty():
		return "Radio: quiet."
	var best: Dictionary = scanner_units[0]
	for u in scanner_units:
		if u["dist"] < best["dist"]:
			best = u
	var dir := compass(city.player.global_position, best["pos"])
	var what: String = {"car": "Car", "foot": "Officer on foot", "dog": "DOG UNIT"}[best["kind"]]
	var verb := "closing in" if best["approaching"] else "searching"
	return "Radio: \"%s %s, %d m %s of the suspect.\"  (%d coming your way)" % [what, verb, int(best["dist"]), dir, approaching_count()]


## One line for the chase panel (empty without the scanner).
func hud_line() -> String:
	if not Campaign.scanner_installed or scanner_units.is_empty():
		return ""
	var n := approaching_count()
	if n == 0:
		return "Scanner: nobody is coming your way"
	var best: Dictionary = {}
	for u in scanner_units:
		if u["approaching"] and (best.is_empty() or u["dist"] < best["dist"]):
			best = u
	return "Scanner: %d coming, from the %s (%d m)" % [n, compass(city.player.global_position, best["pos"]), int(best["dist"])]


class Radar extends Control:
	var phone: PhoneUI

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5 - 4.0
		draw_circle(c, r, Color(0.05, 0.16, 0.1))
		for k in [0.33, 0.66, 1.0]:
			draw_arc(c, r * k, 0.0, TAU, 40, Color(0.2, 0.6, 0.35), 1.5)
		draw_line(c - Vector2(r, 0), c + Vector2(r, 0), Color(0.2, 0.5, 0.3), 1.0)
		draw_line(c - Vector2(0, r), c + Vector2(0, r), Color(0.2, 0.5, 0.3), 1.0)
		draw_circle(c, 4.0, Color.WHITE)
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 150.0)
		for u in phone.scanner_units:
			var d: Vector2 = Vector2(u["pos"].x - phone.city.player.global_position.x, u["pos"].z - phone.city.player.global_position.z)
			var shown := d * (r / RADAR_RANGE)
			if shown.length() > r:
				shown = shown.normalized() * r # off the radar: stuck on the edge
			var col := Color(1.0, 0.3, 0.3) if u["approaching"] else Color(0.4, 0.6, 1.0)
			var rad := 5.0 if u["kind"] == "car" else 3.5
			draw_circle(c + shown, rad, col)
			if u["kind"] == "dog":
				draw_arc(c + shown, rad + 3.0, 0.0, TAU, 16, Color(1.0, 0.85, 0.3), 2.0)
			if u["approaching"]:
				draw_arc(c + shown, rad + 4.0 + pulse * 3.0, 0.0, TAU, 16, Color(1.0, 0.3, 0.3, 0.6), 1.5)
