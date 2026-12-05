# Progression: how the game keeps players

One open city, no separate levels. Progress comes in three layers.

## 1. Short (5-10 min): the loop
She wants something -> pick a place (risk level) -> rob it -> police chase / hide / escape -> buy the gift at the mall -> she is happy.
The chase, hiding, phone, clothes and cars make each robbery different.

## 2. Medium (chapters): her wish ladder
`Campaign.DEMANDS`: necklace, ring, coat, Paris trip, sports car, mansion. Each gift opens the next chapter: riskier places
(unlocked by robberies and by car tier), faster police. This is what a "level" is in this game.

## 3. Long (what brings you back): the family home + what you own
- **Home upgrades** (`HomeUpgrades.gd`, press U at home). Permanent, visible in the house, each with a real effect:
  - Comfy couch corner $600: her happiness drains 15% slower.
  - Lawyer on speed dial $1,500: busted fine halved, she is 30% less upset.
  - Home safe $2,500: if she leaves you, you keep 40% of your cash.
- Cars, upgrades, weapons, clothes, the police scanner and the gift ladder are kept too.

## Saving and failing (`Campaign.save_game`, `user://savegame.json`)
- Saved automatically a second after money changes and on every scene change (so buying, selling, robbing and paying are all kept).
- **The wife leaves (game over):** no restart from zero. You lose the cash (except the safe's share) and her mood resets; the gift ladder, cars,
  clothes and home upgrades stay. After the last gift (victory) a new family starts (the save is deleted).
- Debug console: `newgame` deletes the save, `save` saves now.

## Next (not built)
- More upgrades: kids' room, garden, garage (a second car), a nursery; each also unlocks something in the first (home) game.
- Reputation / "heat": repeated robberies make the police sharper; a lawyer, the phone and clothes lower it.
- Events in the city (rival robbery, tips from the broker), side jobs at the pubs and the hospital (see CITY.md: those doors are still closed).
- A main menu with Continue / New game (today the game continues automatically).
- Diegetic upgrade station instead of the U key.
