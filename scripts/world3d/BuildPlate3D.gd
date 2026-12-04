class_name BuildPlate3D
extends Station3D
## The kids' build table: a small table with a studded base plate. While a brick-build quest is running it shows
## the target as see-through "ghost" bricks; every brick the husband snaps on turns its ghost into a real brick
## (with a pop). A finished build stays on the table; a failed one is knocked over.

const TABLE_TOP := 0.78

var _quest_uid := 0
var _blueprint: Array = []
var _ghosts: Array[Node3D] = []
var _built: Array[Node3D] = []
var _t := 0.0


func setup(def: Dictionary) -> void:
	super.setup(def)
	QuestManager.quest_added.connect(_on_quest_added)
	QuestManager.quest_step_done.connect(_on_step_done)
	QuestManager.quest_failed.connect(_on_quest_failed)
	QuestManager.world_reset.connect(_clear_all)
	EventManager.event_reset.connect(_clear_all)


func _process(delta: float) -> void:
	super._process(delta)
	_t += delta
	# The next brick to place breathes, so it is clear where it goes.
	var next := _built.size()
	for i in _ghosts.size():
		var ghost := _ghosts[i]
		if ghost == null or not is_instance_valid(ghost):
			continue
		var s := 1.0 + (sin(_t * 5.0) * 0.04 if i == next else 0.0)
		ghost.scale = Vector3(s, 1.0, s)


# --- reacting to the quest -----------------------------------------------------

func _on_quest_added(quest: ActiveQuest) -> void:
	if quest.data.blueprint == &"":
		return
	_clear_all()
	_quest_uid = quest.uid
	_blueprint = BrickBlueprints.BLUEPRINTS[quest.data.blueprint]["bricks"]
	for brick in _blueprint:
		var ghost := _make_brick(brick, true)
		add_child(ghost)
		_ghosts.append(ghost)


func _on_step_done(quest: ActiveQuest, step_index: int) -> void:
	if quest.uid != _quest_uid:
		return
	if quest.data.steps[step_index]["station"] != &"build_plate":
		return
	var index := _built.size()
	if index >= _blueprint.size():
		return
	if is_instance_valid(_ghosts[index]):
		_ghosts[index].queue_free()
	var brick := _make_brick(_blueprint[index], false)
	add_child(brick)
	_built.append(brick)
	# Pop: squash and spring into place.
	brick.scale = Vector3(1.0, 0.1, 1.0)
	var tw := brick.create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(brick, "scale", Vector3.ONE, 0.5)


func _on_quest_failed(quest: ActiveQuest) -> void:
	if quest.uid != _quest_uid:
		return
	_quest_uid = 0
	for ghost in _ghosts:
		if is_instance_valid(ghost):
			ghost.queue_free()
	_ghosts.clear()
	# The unfinished build falls apart.
	for brick in _built:
		if not is_instance_valid(brick):
			continue
		var tw := brick.create_tween().set_parallel(true)
		tw.tween_property(brick, "position", brick.position + Vector3(randf_range(-0.5, 0.5), -0.2, randf_range(-0.5, 0.5)), 0.5)
		tw.tween_property(brick, "rotation", Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)), 0.5)
		tw.chain().tween_callback(brick.queue_free)
	_built.clear()


func _clear_all() -> void:
	_quest_uid = 0
	for node in _ghosts + _built:
		if is_instance_valid(node):
			node.queue_free()
	_ghosts.clear()
	_built.clear()


# --- bricks ---------------------------------------------------------------------

func _make_brick(data: Dictionary, ghost: bool) -> Node3D:
	var size: Vector2i = data["size"]
	var pos: Vector3i = data["pos"]
	var color: Color = BrickBlueprints.COLORS[data["color"]]["color"]
	var brick := Brick3D.make(size.x, size.y, color, ghost)
	var half := BrickBlueprints.PLATE_STUDS * 0.5
	brick.position = Vector3(
		(pos.x + size.x * 0.5 - half) * BrickBlueprints.STUD,
		TABLE_TOP + pos.y * BrickBlueprints.LAYER,
		(pos.z + size.y * 0.5 - half) * BrickBlueprints.STUD)
	return brick
