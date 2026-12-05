class_name Cars
extends RefCounted
## The cars of the car dealer and the upgrades of the garage. All the numbers are here.
## max_speed in m/s (the starter car is slow on purpose), reliability 0..1 (1 = never breaks down).

const MODELS := {
	&"starter": {"name": "Old Beater", "price": 0, "max_speed": 12.0, "accel": 7.5, "turn": 1.7, "reliability": 0.5,
		"blurb": "Slow and tired. Breaks down now and then. Good enough for an easy bank."},
	&"sedan": {"name": "Family Sedan", "price": 3500, "max_speed": 16.0, "accel": 10.0, "turn": 1.9, "reliability": 0.72,
		"blurb": "Decent speed, rarely stalls."},
	&"sports": {"name": "Sports Coupe", "price": 9000, "max_speed": 21.0, "accel": 14.0, "turn": 2.1, "reliability": 0.85,
		"blurb": "Fast and sharp. For riskier jobs."},
	&"super": {"name": "Getaway Supercar", "price": 22000, "max_speed": 26.0, "accel": 18.0, "turn": 2.3, "reliability": 0.93,
		"blurb": "The best there is. Outruns anything."},
}
const ORDER: Array[StringName] = [&"starter", &"sedan", &"sports", &"super"]

## kind -> name, price of each level (level 1, 2, 3), what one level adds.
const UPGRADES := {
	&"engine": {"name": "Engine", "prices": [800, 1600, 2800], "speed": 1.6, "accel": 1.3},
	&"tires": {"name": "Tires & Brakes", "prices": [600, 1200, 2200], "turn": 0.12},
	&"reliability": {"name": "Reliability", "prices": [500, 1000, 1800], "reliability": 0.06},
}
const UPGRADE_KINDS: Array[StringName] = [&"engine", &"tires", &"reliability"]

## Garage repair price per 1% of condition (a wreck at 0% costs 100 x this).
const REPAIR_PER_PERCENT := 4
