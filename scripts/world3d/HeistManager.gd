class_name HeistManager
extends Node
## The rules of the bank job. Logic: loot, alarm, police waves, getting away or being busted.
## Registered as Campaign.heist while the heist scene runs; Player3D reaches it through Campaign.try_work().
##
## Quiet is possible: loot the registers, sneak past the guards. The alarm goes off when you fire a shot or crack the vault;
## then the police come in waves. Make it to your car with the loot to keep it; if you go down you are busted.

signal loot_changed(amount: int)
## Files stolen from servers (count, value at today's prices).
signal intel_changed(count: int, value: int)

const REGISTER_LOOT := 250
const VAULT_LOOT := 1800
const WORK_TIME := {"register": 1.3, "vault_cash": 2.2, "vault_door": 4.0, "server": 3.2, "escape": 0.8}

## Risk level of this bank (see Difficulty.gd).
var diff: Dictionary = Difficulty.get_level(&"medium")
var loot := 0
## Stolen files: intel id -> count (see Campaign.INTEL).
var intel_loot := {}
var alarm := false
var wave := 0
var police_timer := 0.0
var finished := false
var vault_open := false

var world: Node
## station id -> Station3D
var stations := {}

var _taken := {}
var _progress := 0.0
var _last: StringName = &""


func _ready() -> void:
	diff = Campaign.heated_level(Campaign.DESTINATIONS[Campaign.target].get("difficulty", &"medium"))
	Campaign.heist = self


func _exit_tree() -> void:
	if Campaign.heist == self:
		Campaign.heist = null


func _process(delta: float) -> void:
	if not alarm or finished or not GameManager.is_playing():
		return
	Sfx.set_loop("alarm", "alarm_loop", -12.0) # the bank alarm rings until the heist is over
	police_timer -= delta
	if police_timer <= 0.0:
		police_timer = diff["wave_interval"]
		wave += 1
		var alive := get_tree().get_nodes_in_group("enemies").filter(func(e): return e.kind == Enemy3D.Kind.COP).size()
		var count := mini(int(diff["wave_base"]) + wave + Campaign.heists_done / 2, int(diff["wave_cap"])) - alive
		if count > 0 and world != null:
			world.spawn_police(count)
		EventManager.announcement.emit("POLICE! Wave %d" % wave)


# --- what the player can do (see Campaign.try_work) ---------------------------------------

func try_work(station_id: StringName, delta: float) -> Dictionary:
	if not can_work(station_id):
		_progress = 0.0
		return {}
	if station_id != _last:
		_progress = 0.0
	_last = station_id
	var need := _work_time(station_id)
	_progress += delta
	if _progress >= need:
		_progress = 0.0
		_complete(station_id)
		return {"progress": 1.0, "done": true, "consume": false, "give": &"", "quest_uid": 0}
	return {"progress": _progress / need, "done": false, "consume": false, "give": &"", "quest_uid": 0}


func can_work(station_id: StringName) -> bool:
	if finished or not stations.has(station_id):
		return false
	var player := get_tree().get_first_node_in_group("players") as Player3D
	if player != null and player.dead:
		return false
	match _kind(station_id):
		"vault_door": return not _taken.has(station_id)
		"register", "vault_cash", "server": return not _taken.has(station_id)
		"escape": return true
	return false


func is_needed(station_id: StringName) -> bool:
	if not can_work(station_id):
		return false
	return _kind(station_id) != "escape" or loot > 0 or not intel_loot.is_empty()


func icon_for(_station_id: StringName) -> StringName:
	return &"money_bag"


func status_text() -> String:
	if finished:
		return ""
	if not alarm:
		return ""
	if wave == 0:
		return "ALARM!  Police in %d" % ceili(maxf(police_timer, 0.0))
	return "POLICE!  Get to your car!"


# --- events --------------------------------------------------------------------------------

func on_shot() -> void:
	trigger_alarm()


func trigger_alarm() -> void:
	if alarm or finished:
		return
	alarm = true
	police_timer = diff["police_delay"]
	EventManager.announcement.emit("ALARM! Police are coming!")


func add_cash(amount: int) -> void:
	loot += amount
	loot_changed.emit(loot)


func busted() -> void:
	if finished:
		return
	finished = true
	Sfx.play("busted", -2.0)
	EventManager.announcement.emit("BUSTED!")
	await get_tree().create_timer(1.8).timeout
	Campaign.finish_heist(false, 0)


func _complete(station_id: StringName) -> void:
	var station: Station3D = stations[station_id]
	match _kind(station_id):
		"vault_door":
			_taken[station_id] = true
			vault_open = true
			station.set_solid(false)
			# the door slides into the wall: it shrinks along the opening towards its far edge (the door is 3 m long, along z)
			var tw := station.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_parallel(true)
			tw.tween_property(station.visual_root, "scale", Vector3(1.0, 1.0, 0.05), 0.6)
			tw.tween_property(station.visual_root, "position:z", 1.5 * 0.95, 0.6)
			tw.chain().tween_callback(func() -> void: station.visual_root.visible = false)
			Sfx.play_random(["vault_open_a", "vault_open_b"], -2.0)
			EventManager.announcement.emit("The vault is OPEN!")
			trigger_alarm()
		"register", "vault_cash":
			var amount: int = station.def.get("loot", REGISTER_LOOT if _kind(station_id) == "register" else VAULT_LOOT)
			_taken[station_id] = true
			Sfx.play("loot_pickup", -3.0, 0.05)
			add_cash(amount)
			if world != null:
				world.popup("+$ %d" % amount, station.global_position + Vector3(0, 1.6, 0), Color(0.4, 1.0, 0.5))
			if _kind(station_id) == "vault_cash":
				station.visual_root.visible = false
		"server":
			var id: StringName = station.def["intel"]
			_taken[station_id] = true
			Sfx.play("loot_pickup", -3.0, 0.05)
			intel_loot[id] = int(intel_loot.get(id, 0)) + 1
			var count := 0
			var value := 0
			for k in intel_loot:
				count += int(intel_loot[k])
				value += int(Campaign.INTEL[k]["price"]) * int(intel_loot[k])
			intel_changed.emit(count, value)
			if world != null:
				world.popup("FILE COPIED: %s" % Campaign.INTEL[id]["name"], station.global_position + Vector3(0, 2.4, 0), Color(0.5, 0.9, 1.0))
		"escape":
			finished = true
			Sfx.play("car_escape_a", -2.0)
			EventManager.announcement.emit("ESCAPED with $ %d%s!" % [loot, (" + files" if not intel_loot.is_empty() else "")])
			await get_tree().create_timer(1.3).timeout
			Campaign.finish_heist(true, loot, intel_loot, alarm)


func _kind(station_id: StringName) -> String:
	var id := String(station_id)
	if id.begins_with("cash_") or id.begins_with("slot_"):
		return "register"
	if id.begins_with("server_"):
		return "server"
	if id.begins_with("vault_cash"):
		return "vault_cash"
	if id.begins_with("vault_door"):
		return "vault_door"
	if id == "getaway_car":
		return "escape"
	return ""


func _work_time(station_id: StringName) -> float:
	return WORK_TIME[_kind(station_id)]
