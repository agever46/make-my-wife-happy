# Crime game (default mode)

The old household game is still there: `mode home` in the debug console (and `mode crime` to come back). The choice is kept in `user://settings.cfg`.

## Story
The wife sits on the couch and wants expensive things, one after another:
diamond ring $2,000, fur coat $3,500, holiday in Paris $5,500, sports car $9,000, mansion $15,000.
To pay for them the husband robs the bank. Pay the wife (hold interact at her) and she is happy again; give her everything and you win.
The Wife-O-Meter still drops slowly (0.28/s at home, 0.1/s during a heist); at 0 she leaves you = game over.

## Gifts: money -> mall -> home
The wife's wishes now go in this order: gold necklace $1,200, diamond ring $2,000, fur coat $3,500, holiday in Paris $5,500, sports car $9,000, mansion $15,000.
Money alone is not enough: **buy the gift at the Shopping Mall** (south of the main street, next to home; walk in, hold E at the display case of the gift she wants now),
then **carry it home and give it to her** (hold E at the couch). The panel at home and the little goal text under the minimap say what to do next.
The mall only lets you buy the gift she wants right now. Gifts are not lost if you go out again.

## At home (hub)
- Same house, same graphics. The panel top right shows what she wants and how much money is missing.
- The **car** in the yard takes you to the street (hold interact ~1 s, or click it): see "Driving in the city".
- A failed heist costs a fine (10% of your money, min $100) and the wife's patience (-12).

## The bank job (`scenes/Heist.tscn`)
- WASD to move, **mouse to aim**, **hold the left mouse button to shoot**, hold E at things to loot them.
- Loot (City Bank): 4 cash registers ($200 each), the vault ($1,000 per money pile, 3 piles) behind the vault door (hold E ~4 s to crack it).
- **Quiet is possible:** guards patrol; if one sees you it shoots. The ALARM goes off when you fire a shot or open the vault.
- After the alarm the **police** arrive in waves from the street (first one after 15 s, then every 17 s, 2-7 officers).
- **Getaway car** on the street (your own car: the one you bought, or the Old Beater at the start; camouflage paint shows): hold E there with loot to get out of the bank **on foot**; your car waits outside where you parked it (run to it, E / Space gets in) and the money is yours once you get away. Guards and cops you knock out drop cash.
- Counters, crates and half walls are **cover**: bullets fly at 0.8 m height.
- Health 100; it slowly recovers after 4 s without being hit. At 0 you are busted: no loot, a fine, back home.
- Each later heist adds one more guard.

## Driving in the city (`scenes/City.tscn`)
- Use the car in the yard at home (hold E / Space): you drive it out onto the street yourself. Nothing is a menu any more: you drive.
- **WASD / arrows** drive (W gas, S brake and reverse, A D steer). **E or SPACE** gets you out of the car (slow down first) or into it (stand within ~3.5 m) - the same key at home, in the city and after a bank. Next to a broken engine E fixes it instead (hold), Space still gets you out. The camera follows and pulls back when you are fast.
- Walk to a door to go in: **Home** (back to the house), **City Bank** and **Downtown Bank** (the heist), **Gun Shop**. Stand at the door for half a second; the Downtown Bank door is locked until you have robbed a bank.
- Leaving a bank puts you back on the street in front of the building **on foot**, with your car waiting outside where you parked it (at the curb if it was not parked). Run to it, E / Space gets in, then drive home and walk in, or go to the next place. Leaving the shop/mall is the same on-foot exit.
- Buildings, roads and doors are built in `CityWorld.gd` from the `BUILDINGS` list; `Car3D.gd` is the car (arcade physics: it slows down when it scrapes a wall).
- **Minimap** (bottom right): roads, buildings, your car and you; the building you should go to next pulses yellow (`Campaign.objective_place()`: rob a bank -> mall -> home).
- **Pedestrians** (`Pedestrian3D.gd`, 25 of them) walk the sidewalks and cross the main street at three crossings. They step aside from a fast car; if it still hits them they tumble (stars, "OOF!") and get up again. Nobody is hurt.
- Not yet: other cars on the road.

## Police chase (`Pursuit.gd`)
- If you escape from a heist **after the alarm went off** (and carried loot or files), the loot is *hot*: you start the chase **on foot** in front of the bank and must run to your waiting car (E / Space gets in) while the police close in. Medium/hard/extreme places send 1/2/3 police cars; easy ones none.
- Police cars (`Car_police`, flashing lights) appear on a FREE street 45-95 m from you, out of sight (`CityWorld.pick_spawn_spot`: tested against the real colliders; the old "far end of a street" spawn could be inside a filler building, so the car never moved and the chase silently ended), and follow the road grid towards you. A car that cannot move for 5 s appears again on a free street. Their top speed comes from the risk level (`Difficulty.gd`: 11 / 15 / 19.5 m/s) - the Old Beater (12) can outrun only the easy ones, so harder places need a better car. One more car joins about every 18 s.
- **Busted:** a police car within 4 m while you are slow (or on foot) fills the red bar (3 s). Full = the loot is lost, you pay a fine, she is upset, you wake up at home. Police rams also damage your car.
- **Lose them:** stay more than 40 m from every police car for 5 s (after the first 10 s), or walk into **home** while they are 15 m or more away. Then the loot is yours. Other doors are locked during the chase.
- The minimap shows police as flashing red/blue dots; a WANTED panel shows the nearest car and the caught bar.

## Where to go (City Bank, Downtown Bank, Gun Shop)
(The `CarMenu` "where to?" screen still exists in the code, but the car no longer opens it; the console commands `heist` and `shop` still jump straight there.)
- **City Bank:** the first job (see above).
- **Downtown Bank:** unlocked after one successful heist. Two vault doors in a row (outer vault $2,200 piles, inner vault $3,600 piles), 5 registers, 3 guards to start, about $16,700 of loot. Layout: `DowntownLayout.gd`.
- **Gun Shop** (`Shop.tscn`): hold E at a rack to buy a weapon (it is equipped at once) or to equip one you own; hold E at the vest stand to buy the vest; hold E at the car on the street to go home. The shopkeeper greets you; price tags hang over the racks.

| Weapon | Price | Damage | Rate | Notes |
|---|---|---|---|---|
| Pistol | free | 15 | fast-ish | accurate |
| Shotgun | $1,500 | 5 pellets x 9 | slow | wide spray, strong up close |
| SMG | $2,500 | 7 | very fast | wild spread |
| Rifle | $4,000 | 36 | medium | very accurate, fast bullets |
| Bulletproof vest | $800 | +50 max health | | |

In a heist switch weapons with **1-4** or the **mouse wheel**. All numbers: `scripts/Weapons.gd`. Money spent in the shop is money not spent on the wife, so there is a choice.

## Your car, the garage and the car dealer
- You start with the **Old Beater**: slow (12 m/s), weak acceleration, and its engine **dies now and then** (about once every 1-3 minutes, more when it is worn out; smoke comes out). Hold **E** next to the car (or sitting in it) for 3.5 s to restart it. The car also wears out as you drive and when you crash; a car with low condition breaks down more.
- **Auto Garage** (city, south side): hold E at a bench to buy the next level (3 levels each) of **Engine** (speed + acceleration), **Tires & Brakes** (handling), **Reliability** (fewer breakdowns); hold E at the red chest to **repair** (restores the condition to 100%, $4 per missing percent). The car on the lift shows its stats.
- **Car Dealer** (city, south-west): buy **Family Sedan** ($3,500), **Sports Coupe** ($9,000), **Getaway Supercar** ($22,000); you can switch between cars you own (each keeps its own upgrades and condition). All numbers: `scripts/Cars.gd`.

## Risk levels (`scripts/Difficulty.gd`)
Each place has a risk level, shown on its sign in the city and in the heist HUD.
- **EASY (City Bank):** police arrive after 24 s, one at a time (up to 4), they are slow (2.5 m/s), hit for 3, fire every 1.9 s, 30 health; guards are softer too. The bank holds little money (about $3,800). **The Old Beater is enough.**
- **MEDIUM (Downtown Bank):** the previous numbers (police after 15 s, 3.6 m/s, 5 damage, up to 7 officers). Loot about $16,700.
- **HARD:** defined (fast, deadly police, first wave after 10 s) but no place uses it yet. Places for it - more dangerous and sensitive ones - come later and are meant to need a better getaway car; the street chase after the heist (see Police chase) makes the car's speed matter.

## Dangerous places: Casino and the Bureau (and the broker)
Doors in the city stay shut until you have robbed enough banks AND own a good enough getaway car (the sign over the door says what is missing).
| Place | Needs | Risk | What you get |
|---|---|---|---|
| **Lucky Palace Casino** | 2 successful heists, Family Sedan or better | HARD | 5 slot machines ($400), 2 cash cages ($900), high-roller vault behind a heavy door with 4 chip piles ($3,500): about $17,800 |
| **Bureau of Nosy Affairs** (a made-up secret agency, not a real one) | 3 successful heists, Sports Coupe or better | EXTREME | no cash: **9 servers with files** (hold E ~3 s to copy one): classified memos ($700), spy photos ($1,800), BLACK FILES ($4,000); two security doors; agents in dark suits |
| **Mr. Whisper's Info Shop** (the broker) | open from the start | - | hold E at his desk to **sell all the files you carry**; the price is multiplied by the day's market mood (x0.8 - x1.35, he tells you) |
The files are carried out of the Bureau in the getaway car like money (and are lost if you get busted). Then drive to the broker: the minimap points there (`NEXT: MR. WHISPER'S...`).
Risk levels are in `Difficulty.gd` (EXTREME = police after 8 s, 5 m/s, 8 damage, up to 10 officers). There is no street chase yet; the car requirement is a door lock for now.

## Cartoon style
Nobody is hurt in a gory way: fighters are **knocked out** (they fall over and stars circle their heads), bullets are chunky toy-like. Same graphics as before.

## Code map
- `GameMode` (autoload): crime / home switch. `Campaign` (autoload): the wife's wishes, paying, starting and finishing a heist, scene switches.
- `HeistManager`: loot, alarm, police waves (pure rules). `HeistWorld`: builds the bank, spawns guards and police.
- `BankLayout` (map as data, built by `HouseBuilder` with `layout = BankLayout`), `Enemy3D` (guards / cops), `Bullet3D`, `GunController` (aim and shoot), `CrimeHUD` (wish panel, health, loot, alarm, crosshair).
- Player3D got `take_damage`, regeneration and `look_override` (aiming); the household quests and the bus event are switched off in crime mode (`QuestManager.enabled`, `EventManager.enabled`).

## Not done yet
No gun / siren sounds (the audio set has none), no second player in the heist, no ammo (guns never run dry). Bank icons and money art are placeholders.

## Slipping away from the police
- **Costume shop** (`COSTUMES`, between home and the mall; open during a chase): stay at the door and pay $250. You walk out in a pink dress, blond wig and sunglasses (`Char_Disguise`). **On foot and more than 12 m from every police car, they cannot see you**: they drive to where they last saw you and look around. Out of sight for 6 s in a row = they give up and the loot is yours. In the car you are still recognised, so leave the car first. The disguise ends with the chase.
- **Dumpsters** (8, behind the buildings, marked HIDE): on foot, hold E next to one to climb in (only if no police car is within 14 m: "They can see you!"). Hidden for 6 s = they give up. A police car within 7 m of your dumpster for 2.5 s searches it: you are pulled out and the caught bar jumps to 60%. Press E / SPACE to come out yourself.
- **Behind the buildings:** cars cannot follow you on foot between the buildings; this is just the normal chase rule (40 m away for 5 s).
- **Bushes** in the narrow gaps between buildings (8) and more dumpsters (15 hiding places in all): cars cannot get in there, only officers on foot.
- Not yet: hiding inside buildings, a trash-can hide in the street.

## Police on foot (`FootCop3D.gd`)
- When you are out of the car and a police car is within 45 m, officers get out (the first at once, then one every 9 s; as many as the level has cars). Medium: 1 officer. Hard: an officer and an officer **with a dog**. Extreme: two dog units and an officer.
- They see you inside a range and only with a clear line (buildings block the view): plain officer = half the level's `cop_sight` (7.5 / 9 / 10 m), **dog unit = 2.2x that (16-22 m)** and 1.25x faster than the level's officer speed (a dog unit is faster than you on hard/extreme).
- Disguise: a plain officer only recognises you from 40% of that range; a dog follows your smell (80%).
- A dog finds you in a hiding place from 8 m away (sniffing: the search timer runs twice as fast); a plain officer has to stand within 3 m.
- An officer touching you fills the caught bar in about 1 s.

## The phone (`PhoneUI.gd`, press P or click PHONE bottom-left)
- **Taxi** ($150): call it from anywhere you stand or hide. It arrives in 6 s. If a police unit is within 12 m it drives off again (no refund). Otherwise you jump in, it takes you home, and during a chase that is an escape: the loot is yours. Your car stays where you parked it.
- **Police scanner** ($300, once): a radar of every police unit within 70 m (red = coming your way, blue = not, yellow ring = dog unit), a radio line ("DOG UNIT closing in, 40 m SE...") and a line in the WANTED panel ("Scanner: 2 coming, from the NE (34 m)").
- Hotkeys while the phone is open: 1 = taxi, 2 = scanner.

## Clothes (`FASHION HOUSE`, main street east, `Outfits.gd`)
- Stay at the door and a menu opens (click a row or press 1-5, ESC leaves). Outfits: old blue shirt (free), tourist shirt $80 (stealth 1.4: police see you from further), red tracksuit $200 (0.9), **black hoodie $350 (0.65)**, grey suit $600 (1.0, +10 happiness once: she loves it).
- "Stealth" multiplies the sight range of officers on foot (dogs too). The costume-shop disguise replaces the outfit while it lasts.

## Heat = handcuffs, and the police escalate
The heat meter is five pairs of handcuffs (top-left panel). In a chase the number of cuffs decides who comes:
- 3 cuffs: a **police helicopter** (after 10 s). It flies over everything; within 24 m it spots you even in a disguise or not hiding. It leaves after 60 s if it loses you.
- 4 cuffs: a **riot water truck** (after 18 s). Slow (9.5 m/s); within 13 m its water cannon slows your car.
- 5 cuffs: an **army tank** (after 28 s). Slow (7.5 m/s) but it rams like a truck.
All are cartoon placeholders (`Car_police_heli`, `Car_riot`, `Car_tank`). Not tested: balance, whether a tank is too easy to outrun.

## Police career (first piece): patrol call
Stand at the Police Station door and press E (not with 2+ handcuffs of heat). A thief runs out of a house and flees on foot (4.6 m/s, you walk 5.4). Stay within 1.6 m for 0.7 s to arrest him within 80 s: +$300 honest money, +30 reputation (`PatrolCall.gd`). Not built yet: defending houses before a robbery, bank robbers, police weapons/cars, minimap marker for the thief, a real "job" with ranks.

## Camouflage paint (escape trick)
- Garage: **Camo spray** rack ($400 a can, carry max 3) and **Car wash** ($50). The wash gives the car its own colours back.
- City: stand next to your car with a can, police at least 25 m away, **hold C for 3 s**: the whole car gets a speckled asphalt look (`Camo.gd`).
- While painted and you sit in the car: police do NOT see you if you stand still or creep (under 2.5 m/s) and no police car is closer than 8 m and no officer on foot sees you. After 6 s unseen they give up (like the disguise).
- Limits: a police helicopter within 24 m still sees you (3+ handcuffs); a hard hit cracks the paint ("The paint cracked!"); the paint stays until washed, and is saved.
- The car at the exit of every place (home yard, garage...) is now the car you own (and painted if it is).

## Heist HUD (health)
- The husband has his own health bar above his head (wide, orange to green) and the top-left panel shows `HEALTH 76 / 100` with a bar that goes green > orange > red. The panel is small (scale 0.78, under the wife meter) so it does not hide the bank.
- Measured on 2026-12-07 (headless, standing still, 2 cops + 2 guards shooting): about 30 of 100 health lost in 20 s with the 4 s regeneration running. Balance is a guess until the owner plays: if it still feels like god mode, raise `damage` in `Enemy3D.KIND_STATS`.

