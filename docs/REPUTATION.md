# Reputation, heat and the crime family

## Rank (30 ranks, `Reputation.gd`)
From **Small Fry** (1) to **Head of the Family** (30). Shown top-left: rank, a bar to the next rank, and your heat.
- Points: a robbery gives `loot / 10` times the risk level (easy 1.0, medium 1.4, hard 1.8, extreme 2.5); stolen files count at their price;
  honest money gives 1 point per $100. Being busted costs 5% of your points.
- Points needed: `40 * (rank - 1)^1.6` (rank 5 = 367, 10 = 1,345, 20 = 4,446, 30 = 8,747).
- Ranks gate the luxury villas (10 / 14 / 18 / 22) and decide how hard the family fights you (8 / 14 / 20 / 26).

## Heat (0-100, shown as 0-5 stars `HEAT ***--`)
- Robbery: +10, +20 if the alarm went off. Cools by 0.12 per second (3x faster at home, 1.5x with the lawyer). Honest money: -1 heat per $40. Busted: halved.
- Stars make the police harder (`Campaign.heated_level`): 3 stars - even an easy place now sends a chase car; 4 stars - one more car; every star: chase cars +4% speed,
  officers see 8% further, the police come 10% earlier at a robbery and the waves 5% more often.

## The Vermillion family (invented)
Notices you at rank 8 (a letter), and each stage adds:
1. (rank 8) takes 10% of your tills every 2.5 minutes.
2. (rank 14) 35% chance to wreck your car (-35% condition) whenever you step out into the street; tax 15%.
3. (rank 20) tips off the police (they arrive 40% earlier and one more officer wave) and goons in black suits ambush you in the city (40% of the time, 2 goons); tax 20%.
4. (rank 26) war: goons every time (3), tax 25%.
- **Goons** (`Ambush.gd`): not police. They are slower than you on foot. If they touch you they beat you up (you lose 20% cash, she is upset). They appear on a free street 35-65 m away (out of sight), walk along the streets when a building is in the way, and every 3 s learn roughly where you are (unless you hide). They never give up in the first 20 s. Escape: be more than 45 m away for 8 s, or go inside. They show on the minimap as black dots with a white ring.
- **Tribute** (phone, key 3): $500 / 1,200 / 2,500 / 4,500 keeps the family quiet for 8 minutes (no tax, no sabotage, no tip-offs, no goons).
- Not built: a boss fight at rank 30, hits on your properties, and allied families.

## Luxury villas (`Properties.VILLAS`, the rich quarter in the east)
Hilltop Villa $30,000 (rank 10), Royal Manor $60,000 (14), Crystal Estate $100,000 (18), The Grand Oaks $200,000 (22). Each earns 2% of its price per minute (honest money)
and makes her 10% less unhappy at home. The map is now 180 x 84 m with a fifth street.
