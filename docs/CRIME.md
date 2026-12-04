# Crime game (default mode)

The old household game is still there: `mode home` in the debug console (and `mode crime` to come back). The choice is kept in `user://settings.cfg`.

## Story
The wife sits on the couch and wants expensive things, one after another:
diamond ring $2,000, fur coat $3,500, holiday in Paris $5,500, sports car $9,000, mansion $15,000.
To pay for them the husband robs the bank. Pay the wife (hold interact at her) and she is happy again; give her everything and you win.
The Wife-O-Meter still drops slowly (0.28/s at home, 0.1/s during a heist); at 0 she leaves you = game over.

## At home (hub)
- Same house, same graphics. The panel top right shows what she wants and how much money is missing.
- The **car** in the yard starts the heist (hold interact ~1 s, or click it).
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

## Cartoon style
Nobody is hurt in a gory way: fighters are **knocked out** (they fall over and stars circle their heads), bullets are chunky toy-like. Same graphics as before.

## Code map
- `GameMode` (autoload): crime / home switch. `Campaign` (autoload): the wife's wishes, paying, starting and finishing a heist, scene switches.
- `HeistManager`: loot, alarm, police waves (pure rules). `HeistWorld`: builds the bank, spawns guards and police.
- `BankLayout` (map as data, built by `HouseBuilder` with `layout = BankLayout`), `Enemy3D` (guards / cops), `Bullet3D`, `GunController` (aim and shoot), `CrimeHUD` (wish panel, health, loot, alarm, crosshair).
- Player3D got `take_damage`, regeneration and `look_override` (aiming); the household quests and the bus event are switched off in crime mode (`QuestManager.enabled`, `EventManager.enabled`).

## Not done yet
No gun / siren sounds (the audio set has none), only one bank, no weapons shop, no second player in the heist. Bank icons and money art are placeholders.
