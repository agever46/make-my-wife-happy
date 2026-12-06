class_name Reputation
extends RefCounted
## The ladder from a nobody to the head of the crime family: 30 ranks. Reputation points come from robberies
## (the harder the place, the more), a little from honest work, and are lost when you are busted.
## The Vermillion family (invented) starts to notice you at rank 8 and fights you harder at 14, 20 and 26 (see Campaign.family_level).

const TITLES := [
	"Small Fry", "Pickpocket", "Street Rat", "Petty Thief", "Shoplifter", "Car Prowler", "Burglar", "Safe Cracker", "Stick-up Kid", "Hustler",
	"Smuggler", "Enforcer", "Wheelman", "Bank Robber", "Heist Planner", "Crew Chief", "Known Face", "Fixer", "Underworld Name", "Made Man",
	"Capo", "Syndicate Partner", "District Boss", "City Power", "Crime Baron", "Shadow Lord", "Under-Don", "Don", "Right Hand of the Boss", "Head of the Family",
]
const RANK_COUNT := 30
## By risk level: reputation per $10 stolen.
const LEVEL_MULT := {&"easy": 1.0, &"medium": 1.4, &"hard": 1.8, &"extreme": 2.5}


## Points needed to reach rank n (1 = start).
static func threshold(n: int) -> int:
	return 0 if n <= 1 else int(40.0 * pow(float(n - 1), 1.6))


static func rank_for(points: int) -> int:
	var r := 1
	while r < RANK_COUNT and points >= threshold(r + 1):
		r += 1
	return r


static func title(rank: int) -> String:
	return TITLES[clampi(rank, 1, RANK_COUNT) - 1]
