class_name HomeDrive
extends Node
## At home: you get into the car in the yard and DRIVE it out of the parking spot onto the road. When the car reaches
## the road at the east edge, the city (the map of the world's roads) opens. E or SPACE gets you out again
## (the same car key as everywhere else; getting in at home is hold E / SPACE at the car station).

const ROAD_X := 19.6 # the road starts here (see HouseLayout.MAP)
const START := Vector3(15.0, 0.0, 9.9)
const YARD_TOP_SPEED := 7.0

var car: Car3D
var _player: Player3D
var _station: Station3D
var _done := false
var _label: Label


func setup(world_root: Node3D) -> void:
	for s in get_tree().get_nodes_in_group("stations"):
		if (s as Station3D).station_id == &"car":
			_station = s
	_player = get_tree().get_first_node_in_group("players") as Player3D
	if _station == null or _player == null:
		queue_free()
		return
	_station.model.visible = false
	if _station.body != null:
		_station.body.collision_layer = 0 # the parked car drives away: its box is not in the way any more
	car = Car3D.new()
	car.name = "HomeCar"
	world_root.add_child(car)
	car.position = START
	car.rotation.y = PI * 0.5 # nose to the east, towards the road
	car.driven = true
	car.max_speed = minf(car.max_speed, YARD_TOP_SPEED)
	_player.visible = false
	_player.process_mode = Node.PROCESS_MODE_DISABLED
	_player.collision_layer = 0
	Campaign.home_driving = true
	var layer := CanvasLayer.new()
	add_child(layer)
	_label = Label.new()
	_label.text = "Drive out to the road  (WASD)      E / SPACE: get out"
	_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_label.position = Vector2(-220, -70)
	_label.add_theme_font_size_override("font_size", 22)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_constant_override("outline_size", 8)
	_label.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.05))
	layer.add_child(_label)


func _physics_process(_delta: float) -> void:
	if _done or car == null:
		return
	_player.global_position = car.global_position # the camera follows the player
	if car.global_position.x >= ROAD_X:
		_done = true
		Campaign.home_driving = false
		Campaign.to_city(&"home", true)


func _unhandled_input(event: InputEvent) -> void:
	if _done or car == null:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_E, KEY_SPACE]:
		_get_out()
		get_viewport().set_input_as_handled()


func _get_out() -> void:
	_done = true
	Campaign.home_driving = false
	_player.global_position = car.global_position + Vector3(0.0, 0.0, -1.6)
	_player.visible = true
	_player.process_mode = Node.PROCESS_MODE_INHERIT
	_player.collision_layer = 1
	_station.model.visible = true
	if _station.body != null:
		_station.body.collision_layer = Station3D.LAYER_WORLD
	_station.global_position = car.global_position # the car stays where you left it
	car.queue_free()
	queue_free()
