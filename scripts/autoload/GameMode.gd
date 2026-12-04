extends Node
## Which game is played (Autoload: GameMode): "crime" (the wife wants expensive things, you rob banks) or
## "home" (the original household chores). Remembered in user://settings.cfg. Switch with the console: `mode home`.

const SETTINGS_PATH := "user://settings.cfg"

var mode: StringName = &"crime"


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		mode = StringName(cfg.get_value("game", "mode", "crime"))
	apply()


func is_crime() -> bool:
	return mode == &"crime"


func set_mode(new_mode: StringName) -> void:
	mode = new_mode
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("game", "mode", String(mode))
	cfg.save(SETTINGS_PATH)
	apply()


## Switches the systems that only belong to one of the two games.
func apply() -> void:
	QuestManager.enabled = not is_crime()
	EventManager.enabled = not is_crime()
	GameManager.configure_for_crime(is_crime())
