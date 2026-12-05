class_name Difficulty
extends RefCounted
## Risk levels of the places you can rob. The police are slower and weaker in an easy place (which also pays less);
## harder places need a better getaway car. chase_* = the police cars that chase you through the city after an alarm heist:
## how many, their top speed (m/s; compare with Cars.gd: the Old Beater does 12) and acceleration.

const LEVELS := {
	&"easy": {"name": "EASY", "color": Color(0.45, 0.85, 0.5),
		"cop_speed": 2.5, "cop_damage": 3.0, "cop_fire": 1.9, "cop_health": 30.0, "cop_sight": 11.0,
		"guard_damage": 4.0, "guard_fire": 1.8, "guard_health": 24.0,
		"police_delay": 24.0, "wave_interval": 24.0, "wave_base": 1, "wave_cap": 4,
		"chase_cars": 0, "chase_speed": 0.0, "chase_accel": 0.0},
	&"medium": {"name": "MEDIUM", "color": Color(1.0, 0.8, 0.3),
		"cop_speed": 3.6, "cop_damage": 5.0, "cop_fire": 1.15, "cop_health": 40.0, "cop_sight": 15.0,
		"guard_damage": 6.0, "guard_fire": 1.4, "guard_health": 30.0,
		"police_delay": 15.0, "wave_interval": 17.0, "wave_base": 2, "wave_cap": 7,
		"chase_cars": 1, "chase_speed": 11.0, "chase_accel": 8.0},
	&"hard": {"name": "HARD", "color": Color(1.0, 0.45, 0.4),
		"cop_speed": 4.4, "cop_damage": 7.0, "cop_fire": 0.8, "cop_health": 55.0, "cop_sight": 18.0,
		"guard_damage": 8.0, "guard_fire": 1.0, "guard_health": 40.0,
		"police_delay": 10.0, "wave_interval": 13.0, "wave_base": 3, "wave_cap": 9,
		"chase_cars": 2, "chase_speed": 15.0, "chase_accel": 11.0},
	&"extreme": {"name": "EXTREME", "color": Color(0.95, 0.4, 0.85),
		"cop_speed": 5.0, "cop_damage": 8.0, "cop_fire": 0.7, "cop_health": 65.0, "cop_sight": 20.0,
		"guard_damage": 9.0, "guard_fire": 0.9, "guard_health": 45.0,
		"police_delay": 8.0, "wave_interval": 11.0, "wave_base": 4, "wave_cap": 10,
		"chase_cars": 3, "chase_speed": 19.5, "chase_accel": 15.0},
}


static func get_level(id: StringName) -> Dictionary:
	return LEVELS.get(id, LEVELS[&"medium"])
