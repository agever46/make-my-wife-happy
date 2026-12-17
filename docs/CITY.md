# The city

`CityWorld.gd` builds the whole city from data: 140 x 84 m, two streets along x (z = 21 the main street, z = 61 the south street) and four along z (x = 15, 49, 85, 115), all 6 m wide (`ROADS_H`, `ROADS_V`).
Everything (roads, the police chase, pedestrians, trees, the minimap) is derived from those two lists, so a new street is one number.

## Places
- **Working places** (hand-made, in `BASE_BUILDINGS`): home, city bank, downtown bank, mall, casino, agency, info broker, garage, car dealer, gun shop, costume shop.
- **Fashion House** (`clothes`) is a working shop (menu, see CRIME.md). The other places below are scenery.
- **Rest of the city** (`EXTRA_BUILDINGS`: id, sign, icon, rect, door x, face, height, colour, door message): hospital, police station, two pubs, a hotel, restaurants, a pizzeria, a diner, a coffee house, two supermarkets and a corner store, two clubs, two extra garages, a pharmacy, a fire station and ten ordinary houses.
  Their doors are **closed** for now (the door shows why), except that most can be **bought** (see PROGRESSION.md: properties) and restaurants offer delivery jobs. Adding a function to one later = a manager like the shop managers, or a small menu like the clothes shop.
- Behind the buildings there are dumpsters and (see CRIME.md) places to hide.

## Pedestrians
About 30 walkers on the sidewalks and crossings, generated from the street lists.

## Not yet
- Opening hours (clubs "open at night"), more than one heist target per type.

## Traffic
About 18 ordinary cars drive on the streets (2026-12-17): see `docs/TRAFFIC.md`.

## Signs, people, HUD (2026-12-06)
- Building names are on **signs planted on a post in front of the property**, beside the door (FOR SALE / YOURS / difficulty / locked text is on the same sign).
- People on the street (walkers, police on foot, the patrol thief, you) are scaled to 0.68 so they are not bigger than the toy-sized cars. Walkers no longer use paths that cross buildings.
- The HUD panels are smaller; messages ("ENGINE DIED") appear below them; the wanted panel is at the top centre.
