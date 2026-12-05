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
- Loot: 4 cash registers ($250 each), the vault ($1,800 per money pile, 3 piles) behind the vault door (hold E ~4 s to crack it).
- **Quiet is possible:** guards patrol; if one sees you it shoots. The ALARM goes off when you fire a shot or open the vault.
- After the alarm the **police** arrive in waves from the street (first one after 15 s, then every 17 s, 2-7 officers).
- **Getaway van** on the street: hold E there with loot to escape; the money is yours. Guards and cops you knock out drop cash.
- Counters, crates and half walls are **cover**: bullets fly at 0.8 m height.
- Health 100; it slowly recovers after 4 s without being hit. At 0 you are busted: no loot, a fine, back home.
- Each later heist adds one more guard.

## Driving in the city (`scenes/City.tscn`)
- Use the car in the yard at home (hold E): you are on the street, behind the wheel. Nothing is a menu any more: you drive.
- **WASD / arrows** drive (W gas, S brake and reverse, A D steer). **SPACE** gets you out of the car (slow down first) or into it (stand within ~3.5 m). The camera follows and pulls back when you are fast.
- Walk to a door to go in: **Home** (back to the house), **City Bank** and **Downtown Bank** (the heist), **Gun Shop**. Stand at the door for half a second; the Downtown Bank door is locked until you have robbed a bank.
- Leaving a bank (escape in the van) or the shop puts you back on the street in front of the building, with the car at the curb. Then drive home and walk in, or go to the next place.
- Buildings, roads and doors are built in `CityWorld.gd` from the `BUILDINGS` list; `Car3D.gd` is the car (arcade physics: it slows down when it scrapes a wall).
- **Minimap** (bottom right): roads, buildings, your car and you; the building you should go to next pulses yellow (`Campaign.objective_place()`: rob a bank -> mall -> home).
- **Pedestrians** (`Pedestrian3D.gd`, 25 of them) walk the sidewalks and cross the main street at three crossings. They step aside from a fast car; if it still hits them they tumble (stars, "OOF!") and get up again. Nobody is hurt.
- Not yet: other cars on the road, police chasing you on the street, wanted levels.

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

## Cartoon style
Nobody is hurt in a gory way: fighters are **knocked out** (they fall over and stars circle their heads), bullets are chunky toy-like. Same graphics as before.

## Code map
- `GameMode` (autoload): crime / home switch. `Campaign` (autoload): the wife's wishes, paying, starting and finishing a heist, scene switches.
- `HeistManager`: loot, alarm, police waves (pure rules). `HeistWorld`: builds the bank, spawns guards and police.
- `BankLayout` (map as data, built by `HouseBuilder` with `layout = BankLayout`), `Enemy3D` (guards / cops), `Bullet3D`, `GunController` (aim and shoot), `CrimeHUD` (wish panel, health, loot, alarm, crosshair).
- Player3D got `take_damage`, regeneration and `look_override` (aiming); the household quests and the bus event are switched off in crime mode (`QuestManager.enabled`, `EventManager.enabled`).

## Not done yet
No gun / siren sounds (the audio set has none), no second player in the heist, no ammo (guns never run dry). Bank icons and money art are placeholders.
