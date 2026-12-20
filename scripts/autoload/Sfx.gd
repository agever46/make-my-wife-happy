extends Node
## Sound effects (autoload). Files live in audio/<id>.ogg; a missing file is simply silent.
## It listens to the GameManager / QuestManager signals by itself; the player calls pickup / drop / footstep / set_working.
##   Sfx.play("pickup")

const DIR := "res://audio/"
const WARN_RATIO := 0.25        # below this share of the Wife-O-Meter the warning pulse starts
const WARN_EVERY := 3.0         # seconds between warning pulses
const MAX_VOICES := 12
const MUSIC_DB := -10.0         # the background music sits well under the effects
const LOOP_TTL := 0.2           # a dynamic loop stops this long after the last set_loop() call (so a freed scene never leaves it running)

## Per-file loudness compensation (dB), measured 2026-12-20: the raw files span ~35 dB
## (shot_pistol/alarm/cash_register near-silent, busted/car_escape clipping), so every
## id is pulled toward the same loudness before the call-site volume is added.
const GAIN := {
	"alarm_loop": 17.5,
	"bullet_hit_wall": -5.5,
	"busted": -9.0,
	"buy": 8.0,
	"car_crash_big": 3.0,
	"car_door": -3.0,
	"car_escape_a": -9.0,
	"car_scrape_a": -3.0,
	"car_scrape_b": -3.5,
	"cash_register": 20.0,
	"coin": 3.0,
	"day_win": -7.5,
	"denied": -6.0,
	"dog_bark": -7.0,
	"drop": 3.0,
	"engine_die": -3.5,
	"engine_start": -2.0, # ElevenLabs v3a 2026-12-20, peak -3 dB
	"engine_start_old": -2.0, # ElevenLabs v3b sputtering start, worn cars
	"engine_worn": 7.0,
	"escaped": -7.5,
	"game_over": -6.5,
	"heat_up": 4.5,
	"hit_player": -3.5,
	"loot_pickup": 6.5,
	"meter_warning": -7.0,
	"music_chase": 0.5,
	"music_city": -3.5,
	"music_day": -7.0,
	"music_heist": -6.0,
	"police_arrive": -6.5,
	"police_car_ram": 3.5,
	"quest_failed": -7.0,
	"shot_enemy": 20.0,
	"shot_pistol": 20.0,
	"shot_shotgun": 15.0,
	"shot_smg": -8.5,
	"siren_near": 13.5,
	"step_done": 19.5,
	"step_pavement": 2.0,
	"step_wood": 2.0,
	"ui_click": 9.0,
	"upgrade_bought": 4.0,
	"vault_open_a": -9.0,
	"vault_open_b": -7.0,
	"weapon_switch": 4.5,
	"wife_angry": -5.0,
	"wife_happy": 4.5,
	"work_loop": 6.0,
}
## music_city / music_chase end with 1-2 s of silence; loop before it so there is no gap.
const LOOP_END := {"music_city": 59.0, "music_chase": 57.9}

var _cache := {}
var _voices: Array[AudioStreamPlayer] = []
var _loop: AudioStreamPlayer
var _music: AudioStreamPlayer
var _music_tween: Tween
var _workers := {}              # player instance id -> true while that player works at a station
var _warn_clock := 0.0
var _loops := {}                # dynamic loops: channel -> {"player": AudioStreamPlayer, "id": String, "ttl": float}
var _loop_cache := {}           # id -> a looping copy of the stream
var _last_variant := {}         # first id of a variant group -> the variant played last (see play_random)
var _music_id := ""             # which music loop is playing now (music_day / music_city / music_heist / music_chase)
var _chase_music := false       # Pursuit turns this on while a chase is active
var _music_clock := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in MAX_VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_voices.append(p)
	_loop = AudioStreamPlayer.new()
	_loop.volume_db = -8.0
	add_child(_loop)
	_music = AudioStreamPlayer.new()
	_music.volume_db = MUSIC_DB
	add_child(_music)
	GameManager.game_started.connect(start_music)
	GameManager.happiness_changed.connect(_on_happiness_changed)
	GameManager.day_won.connect(func(_stars: int, _score: int): _stop_work(); stop_music(); play("day_win"))
	GameManager.game_over.connect(func(_score: int): _stop_work(); stop_music(); play("game_over"))
	GameManager.game_paused.connect(func(): play("ui_click"))
	GameManager.game_resumed.connect(func(): play("ui_click"))
	GameManager.money_changed.connect(func(new_value: int, old_value: int):
		if new_value > old_value:
			get_tree().create_timer(0.3).timeout.connect(func(): play("coin")))
	GameManager.tick.connect(_on_tick)
	QuestManager.quest_added.connect(func(_q): play("quest_new"))
	QuestManager.quest_step_changed.connect(func(_q): play("step_done"))
	QuestManager.quest_completed.connect(func(_q): play("quest_complete", -2.0); play("wife_happy", -4.0))
	QuestManager.quest_failed.connect(func(_q): play("quest_failed"))
	QuestManager.world_reset.connect(_stop_work)


## A one-shot. `pitch_jitter` varies the pitch a little so repeats (footsteps) do not sound mechanical.
func play(id: String, volume_db: float = 0.0, pitch_jitter: float = 0.0) -> void:
	var stream := _stream(id)
	if stream == null:
		return
	var voice: AudioStreamPlayer = null
	for p in _voices:
		if not p.playing:
			voice = p
			break
	if voice == null:
		voice = _voices[0]
	voice.stream = stream
	voice.volume_db = volume_db + float(GAIN.get(id, 0.0))
	voice.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	voice.play()


## One of several variants at random, never the same one twice in a row (car_scrape_a / b, vault_open_a / b, enemy_hurt_1..4).
func play_random(ids: Array, volume_db: float = 0.0, pitch_jitter: float = 0.0) -> void:
	if ids.is_empty():
		return
	var key := String(ids[0]) # the group is told apart by its first id
	var pool := ids.duplicate()
	if pool.size() > 1 and _last_variant.has(key):
		pool.erase(_last_variant[key])
	var pick: Variant = pool.pick_random()
	_last_variant[key] = pick
	play(String(pick), volume_db, pitch_jitter)


## A dynamic loop (engine, siren, helicopter, alarm). The owner calls this EVERY frame while the sound should be heard, with the
## volume and pitch it wants right now; when the calls stop (the car is left, the scene is freed) the loop stops by itself.
func set_loop(channel: String, id: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var entry: Dictionary = _loops.get(channel, {})
	if entry.is_empty():
		var player := AudioStreamPlayer.new()
		add_child(player)
		entry = {"player": player, "id": "", "ttl": 0.0}
		_loops[channel] = entry
	var player: AudioStreamPlayer = entry["player"]
	entry["ttl"] = LOOP_TTL
	if entry["id"] != id or not player.playing:
		var stream := _loop_stream(id)
		if stream == null:
			return
		entry["id"] = id
		player.stream = stream
		player.play()
	player.volume_db = volume_db + float(GAIN.get(id, 0.0))
	player.pitch_scale = maxf(pitch, 0.05)


func stop_loop(channel: String) -> void:
	if _loops.has(channel):
		(_loops[channel]["player"] as AudioStreamPlayer).stop()
		_loops[channel]["ttl"] = 0.0


func _process(delta: float) -> void:
	_music_clock -= delta
	if _music_clock <= 0.0:
		_music_clock = 0.5
		_update_music_state()
	for channel in _loops:
		var entry: Dictionary = _loops[channel]
		if entry["ttl"] > 0.0:
			entry["ttl"] -= delta
			if entry["ttl"] <= 0.0:
				(entry["player"] as AudioStreamPlayer).stop()


func _loop_stream(id: String) -> AudioStream:
	if not _loop_cache.has(id):
		var stream := _stream(id)
		if stream != null and "loop" in stream:
			stream = stream.duplicate()
			stream.loop = true
			if LOOP_END.has(id) and "loop_end" in stream:
				stream.loop_end = float(LOOP_END[id])
		_loop_cache[id] = stream
	return _loop_cache[id]


## Background music, looped and crossfaded by place: home/shops = music_day, city = music_city,
## heist = music_heist, active police chase = music_chase. Starts with the day, fades out when it ends.
func start_music() -> void:
	_play_music(_desired_music(), true)


func set_chase_music(active: bool) -> void:
	_chase_music = active
	_update_music_state()


func _desired_music() -> String:
	var scene := get_tree().current_scene
	var path := scene.scene_file_path if scene != null else ""
	if path.ends_with("Heist.tscn"):
		return "music_heist"
	if path.ends_with("City.tscn"):
		return "music_chase" if _chase_music else "music_city"
	return "music_day"


func _update_music_state() -> void:
	if _music_id == "" or not GameManager.is_playing():
		return
	var want := _desired_music()
	if want != _music_id:
		_play_music(want)


func _play_music(id: String, immediate := false) -> void:
	if id == _music_id and _music.playing:
		return
	var stream := _loop_stream(id)
	if stream == null:
		stream = _loop_stream("music_day")
		id = "music_day"
	if stream == null:
		return
	_music_id = id
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	if immediate or not _music.playing:
		_music.stream = stream
		_music.volume_db = MUSIC_DB + float(GAIN.get(id, 0.0))
		_music.play()
		return
	_music_tween = create_tween()
	_music_tween.tween_property(_music, "volume_db", -40.0, 0.5)
	_music_tween.tween_callback(func() -> void:
		_music.stream = stream
		_music.play())
	_music_tween.tween_property(_music, "volume_db", MUSIC_DB + float(GAIN.get(id, 0.0)), 0.8)


func stop_music(fade := 1.5) -> void:
	_music_id = ""
	_chase_music = false
	if not _music.playing:
		return
	_music_tween = create_tween()
	_music_tween.tween_property(_music, "volume_db", -60.0, fade)
	_music_tween.tween_callback(_music.stop)


func pickup() -> void:
	play("pickup", -2.0, 0.05)


func drop() -> void:
	play("drop", -2.0, 0.05)


func footstep() -> void:
	var scene := get_tree().current_scene
	var outdoor := scene != null and scene.scene_file_path.ends_with("City.tscn")
	play("step_pavement" if outdoor else "step_wood", -12.0, 0.12)


## Called by a player every frame it works (or stops working) at a station; the loop plays while anyone works.
func set_working(player: Object, working: bool) -> void:
	var key := player.get_instance_id()
	if working:
		_workers[key] = true
	else:
		_workers.erase(key)
	if _workers.is_empty():
		_loop.stop()
	elif not _loop.playing:
		var stream := _stream("work_loop")
		if stream != null:
			_loop.stream = stream
			_loop.play()


func _stop_work() -> void:
	_workers.clear()
	_loop.stop()


func _on_happiness_changed(new_value: float, old_value: float) -> void:
	if new_value < old_value - 5.0:
		play("wife_angry", -2.0)
	var warn := GameManager.MAX_HAPPINESS * WARN_RATIO
	if new_value < warn and old_value >= warn:
		play("meter_warning", -6.0)
		_warn_clock = 0.0


func _on_tick(delta: float) -> void:
	if GameManager.happiness_ratio() < WARN_RATIO:
		_warn_clock += delta
		if _warn_clock >= WARN_EVERY:
			_warn_clock = 0.0
			play("meter_warning", -8.0)


func _stream(id: String) -> AudioStream:
	if not _cache.has(id):
		var path := DIR + id + ".ogg"
		var stream: AudioStream = load(path) if ResourceLoader.exists(path) else null
		if stream != null and id == "work_loop" and "loop" in stream:
			stream = stream.duplicate()
			stream.loop = true
		_cache[id] = stream
	return _cache[id]
