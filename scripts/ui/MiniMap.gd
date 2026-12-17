class_name MiniMap
extends Control
## A small map of the city in the corner: roads, buildings, you and your car. The next place to go to pulses.

const SCALE := 1.35

var world: CityWorld


func _init() -> void:
	custom_minimum_size = CityWorld.SIZE * SCALE
	size = CityWorld.SIZE * SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _p(v: Vector2) -> Vector2:
	return v * SCALE


func _draw() -> void:
	if world == null or world.car == null:
		return
	var full := Rect2(Vector2.ZERO, size)
	draw_rect(full, Color(0.4, 0.68, 0.34))
	for road in CityWorld.road_rects():
		draw_rect(Rect2(_p(road.position), _p(road.size)), Color(0.32, 0.32, 0.38))
	var objective: StringName = Campaign.objective_place()
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 220.0)
	for id in CityWorld.BUILDINGS:
		var b: Dictionary = CityWorld.BUILDINGS[id]
		var rect: Rect2 = b["rect"]
		var r := Rect2(_p(rect.position), _p(rect.size))
		var locked: bool = Campaign.door_locked_reason(id) != ""
		draw_rect(r, (b["color"] as Color).darkened(0.35) if locked else (b["color"] as Color).darkened(0.1))
		draw_rect(r, Color(0.2, 0.15, 0.15), false, 1.5)
		var tex: Texture2D = Item3D.ICONS.get(b["icon"])
		if tex != null:
			draw_texture_rect(tex, Rect2(r.get_center() - Vector2(7, 7), Vector2(14, 14)), false, Color(0.6, 0.6, 0.6) if locked else Color.WHITE)
		if Campaign.owns_property(id):
			draw_rect(r, Color(0.35, 0.9, 0.45), false, 2.5)
		if world.job_target == id:
			draw_rect(r.grow(2.0 + pulse * 3.0), Color(0.4, 1.0, 0.5, 0.5 + 0.5 * pulse), false, 3.0)
		if id == objective:
			draw_rect(r.grow(2.0 + pulse * 3.0), Color(1.0, 0.85, 0.2, 0.5 + 0.5 * pulse), false, 3.0)
	if world.ambush != null and world.ambush.is_active():
		for g in world.ambush.goons:
			if is_instance_valid(g):
				draw_circle(_p(Vector2(g.global_position.x, g.global_position.z)), 5.0, Color.WHITE)
				draw_circle(_p(Vector2(g.global_position.x, g.global_position.z)), 3.5, Color(0.1, 0.1, 0.12))
				draw_arc(_p(Vector2(g.global_position.x, g.global_position.z)), 5.0, 0.0, TAU, 12, Color(0.8, 0.2, 0.9), 1.5)
	# police cars: flashing red / blue dots
	if world.pursuit != null:
		var blink := int(Time.get_ticks_msec() / 150.0) % 2 == 0
		for pc in world.pursuit.cars:
			if is_instance_valid(pc):
				draw_circle(_p(Vector2(pc.global_position.x, pc.global_position.z)), 5.0, Color(1.0, 0.2, 0.2) if blink else Color(0.25, 0.45, 1.0))
		for fc in world.pursuit.foot:
			if is_instance_valid(fc):
				draw_circle(_p(Vector2(fc.global_position.x, fc.global_position.z)), 3.0, Color(0.3, 0.5, 1.0))
				if fc.has_dog:
					draw_circle(_p(Vector2(fc.global_position.x, fc.global_position.z)), 5.0, Color(1.0, 0.8, 0.3), false, 1.5)
	# the car: a red box that points where it drives
	var car_p := _p(Vector2(world.car.global_position.x, world.car.global_position.z))
	var fwd := Vector2(sin(world.car.rotation.y), cos(world.car.rotation.y))
	var side := Vector2(-fwd.y, fwd.x)
	draw_colored_polygon(PackedVector2Array([car_p + fwd * 7.0, car_p - fwd * 5.0 + side * 4.0, car_p - fwd * 5.0 - side * 4.0]), Color(0.95, 0.35, 0.3))
	# the husband on foot: a white dot with a dark ring
	if not world.driving:
		var pp := _p(Vector2(world.player.global_position.x, world.player.global_position.z))
		draw_circle(pp, 5.0, Color(0.15, 0.1, 0.1))
		draw_circle(pp, 3.5, Color.WHITE)
		if world.rig.chase:
			# where the chase camera looks (the view turns with the mouse, the map stays north-up)
			var look := Vector2(-sin(world.rig.yaw), -cos(world.rig.yaw))
			var across := Vector2(-look.y, look.x)
			draw_colored_polygon(PackedVector2Array([pp + look * 13.0, pp + look * 6.0 + across * 4.0, pp + look * 6.0 - across * 4.0]), Color(1.0, 0.85, 0.2))
