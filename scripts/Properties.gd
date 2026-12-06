class_name Properties
extends RefCounted
## Places in the city you can BUY. They earn money for you while you play (safe, legal, slow): the till fills up and you
## collect it by standing at the door. The till holds CAP_MINUTES of income, so visit now and then.
## Income counts as honest money for the wife's honest requests (Campaign.HONEST).

const CAP_MINUTES := 12.0

const KINDS := {
	&"house": {"name": "house to rent out", "price": 1800, "rate": 0.03},
	&"restaurant": {"name": "restaurant", "price": 2500, "rate": 0.04},
	&"garage": {"name": "garage", "price": 3000, "rate": 0.04},
	&"shop": {"name": "shop", "price": 3500, "rate": 0.04},
	&"pub": {"name": "pub", "price": 5000, "rate": 0.045},
	&"club": {"name": "night club", "price": 8000, "rate": 0.05},
	&"hotel": {"name": "hotel", "price": 12000, "rate": 0.05},
	&"villa": {"name": "luxury villa", "price": 30000, "rate": 0.02},
}

## building id -> kind. Buildings that are not here cannot be bought (hospital, police, fire station, the working places).
const BUILDING_KIND := {
	&"pizza": &"restaurant", &"sushi": &"restaurant", &"burger": &"restaurant", &"diner": &"restaurant",
	&"restaurant_main": &"restaurant", &"coffee_house": &"restaurant",
	&"quick_lube": &"garage", &"speedy_garage": &"garage",
	&"corner_store": &"shop", &"supermarket": &"shop", &"market_south": &"shop", &"pharmacy": &"shop",
	&"pub_duck": &"pub", &"pub_anchor": &"pub", &"club_neon": &"club", &"club_jazz": &"club", &"hotel": &"hotel",
	&"house_a": &"house", &"house_b": &"house", &"house_c": &"house", &"house_d": &"house", &"house_e1": &"house",
	&"villa_1": &"villa", &"villa_2": &"villa", &"villa_3": &"villa", &"villa_4": &"villa",
	&"house_f": &"house", &"house_g": &"house", &"house_h": &"house", &"house_i": &"house",
}

## Restaurants give delivery jobs (see DeliveryJob).
const JOB_GIVERS: Array[StringName] = [&"pizza", &"sushi", &"burger", &"diner", &"restaurant_main", &"coffee_house"]


## Luxury villas: the price, and the rank at which they sell to you ("only respectable people").
const VILLAS := {
	&"villa_1": {"price": 30000, "rank": 10},
	&"villa_2": {"price": 60000, "rank": 14},
	&"villa_3": {"price": 100000, "rank": 18},
	&"villa_4": {"price": 200000, "rank": 22},
}


static func required_rank(id: StringName) -> int:
	return int(VILLAS[id]["rank"]) if VILLAS.has(id) else 1


static func is_for_sale(id: StringName) -> bool:
	return BUILDING_KIND.has(id)


static func price(id: StringName) -> int:
	if VILLAS.has(id):
		return int(VILLAS[id]["price"])
	return int(KINDS[BUILDING_KIND[id]]["price"])


## Dollars per minute.
static func per_minute(id: StringName) -> float:
	var k: Dictionary = KINDS[BUILDING_KIND[id]]
	return float(k["price"]) * float(k["rate"])


static func kind_name(id: StringName) -> String:
	return String(KINDS[BUILDING_KIND[id]]["name"])


static func houses() -> Array[StringName]:
	var out: Array[StringName] = []
	for id in BUILDING_KIND:
		if BUILDING_KIND[id] == &"house":
			out.append(id)
	return out
