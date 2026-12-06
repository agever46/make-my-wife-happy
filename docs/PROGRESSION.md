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

## Honest money (legal, slow, safe)
- **Properties** (`Properties.gd`): most closed doors in the city are for sale (stay at the door to buy). Restaurants $2,500, garages $3,000,
  shops $3,500, pubs $5,000, clubs $8,000, the hotel $12,000, rental houses $1,800. Each earns 3-5% of its price per minute into a till
  (it holds 12 minutes of income: visit to collect; stay at the door). Owned places are outlined green on the minimap and the sign says YOURS.
- **Delivery job**: at a restaurant door press E: bring the meal to the marked house on foot before the timer ends (40 s + distance). $80-150 per delivery.
  Not possible during a police chase (a chase cancels the job).
- **Honest requests** (HUD, under her wish): "Dinner out" $300, "New dress" $600, "Help with the bills" $1,000, "A family day out" $1,600, then it repeats 50% bigger.
  Only LEGAL money counts (deliveries and property income), never robbery money. Done = +25..45 happiness. Slower than a robbery, but nobody chases you.

## Standing: rank, heat and the family
See REPUTATION.md: 30 ranks, heat stars that make the police sharper, luxury villas, and the Vermillion crime family that taxes, sabotages and ambushes you from rank 8.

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
