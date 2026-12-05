class_name Outfits
extends RefCounted
## Clothes you can buy at the Fashion House. A look is permanent (until you change it); "stealth" scales how far the
## police can see you on foot (lower = harder to spot). Models are made in PlaceholderFactory (Char_Husband_<id>).

const ORDER: Array[StringName] = [&"default", &"tourist", &"tracksuit", &"hoodie", &"suit"]

const OUTFITS := {
	&"default": {"name": "Old blue shirt", "price": 0, "stealth": 1.0, "note": "What you wore when you married her",
		"shirt": Color(0.25, 0.5, 0.9), "pants": Color(0.5, 0.5, 0.56)},
	&"tourist": {"name": "Tourist shirt", "price": 80, "stealth": 1.4, "note": "Loud. Everybody looks at you",
		"shirt": Color(0.98, 0.55, 0.2), "pants": Color(0.9, 0.85, 0.6)},
	&"tracksuit": {"name": "Red tracksuit", "price": 200, "stealth": 0.9, "note": "Looks like a jogger",
		"shirt": Color(0.85, 0.2, 0.25), "pants": Color(0.85, 0.2, 0.25)},
	&"hoodie": {"name": "Black hoodie", "price": 350, "stealth": 0.65, "note": "Dark clothes: police see you from much less far",
		"shirt": Color(0.12, 0.12, 0.15), "pants": Color(0.16, 0.16, 0.2)},
	&"suit": {"name": "Grey suit", "price": 600, "stealth": 1.0, "note": "She loves it: +10 happiness when you buy it",
		"shirt": Color(0.55, 0.57, 0.63), "pants": Color(0.4, 0.42, 0.5)},
}


static func get_outfit(id: StringName) -> Dictionary:
	return OUTFITS.get(id, OUTFITS[&"default"])


static func model_name(id: StringName) -> String:
	return "Char_Husband" if id == &"default" else "Char_Husband_%s" % String(id)
