# Traffic

`scripts/world3d/Traffic.gd` (child node of `CityWorld`, added after the pedestrians). About 18 ordinary cars drive round the streets so the roads are not empty.

## How it works
- **Streets:** the same two lists as everything else (`CityWorld.ROADS_H`, `ROADS_V`). On the first physics frame `_probe_roads()` measures the free stretch of every street against the world colliders (a filler building sits on the north end of the streets at x = 49 and 115, so those streets are shorter).
- **Lanes:** right-hand traffic, lane centre 1.5 m from the street centre. A car is not a physics body: it moves by hand (like the police cars in `Pursuit._ram`).
- **Route:** at every crossing a car goes straight on (60 %), right (20 %) or left (20 %), never into a street that ends within 25 m. It follows way points (entry and exit of the next crossing) with a simple steering controller; slow in bends (3.2 m/s), cruise speed 6 to 9 m/s per car.
- **Crossings:** one car at a time. The first car of a queue that is within 11 m of a crossing claims it; the others brake to stop at a line 4.6 m from the middle (they start 16 m before). The claim is given back when the car is 4.2 m clear of the middle.
- **Stopping for things:** cars in front (same lane), your car, the police cars, you on foot and the pedestrians (they cross at the crossings). Gap-based braking.
- **A car standing in the lane** (your parked car, a car that died): after 1.6 s waiting, the traffic car drives round it in the other lane until it is passed. Queues at a crossing do not trigger that, only a real `Car3D`.
- **Bumping:** a traffic car and your car (or a police car) push each other apart; your car loses 7 % speed per physics step while touching and some condition once per 0.7 s (0.5 + 0.25 x speed difference, max 3), with the ram sound. Police cars do not lose anything.
- **Spawning:** anywhere on a street, at least 45 m from you (22 m for the cars that are there when the city loads), 8 m from other cars, never in a crossing. Cars that reach the end of a street disappear; a car that stands still for 12 s disappears too (and two cars that block each other inside a crossing: the one without the claim). New cars come every 0.5 s while there are fewer than 18.
- **Look:** `PlaceholderFactory.traffic_car(kind, colour)`: hatchback, sedan, van, 10 body colours (no blue-and-white, that is the police). A file `assets/models/Car_traffic_<0|1|2>.glb` would replace that shape (colour then comes from the model).

## Verified (headless, xvfb)
- 4000 physics steps (about 67 s) of the city with 14 to 19 cars: no car off the roads, no two cars closer than 1.8 m in the last run, no script errors.
- Earlier runs found and fixed: cars overlapping in crossings (the claim was given back too early, and braking started too late), two cars deadlocking in a queue.
- A traffic car in front of your car: you push it, speed and condition drop (the first run lost 50 % condition in 70 m of ploughing through traffic: the wear per hit was cut afterwards, the new value is a guess).
- A screenshot from the chase camera shows the cars in their lanes.

## Not done / guesses
- No traffic lights, no horns (`car_horn` is still a missing sound), no engine sounds, no police interest in crashes, no damage or wreck on the traffic cars, they never park, no cars on the heist or house maps.
- The 18 cars, the speeds, the 25 m rule and the wear are first guesses: not played, not balanced.
- Traffic cars do not avoid each other perfectly: a car that is rammed into the crossing by you can still overlap another one for a moment.
- The minimap does not show traffic.
