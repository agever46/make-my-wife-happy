# First 15 minutes (2026-12-20)

Goal: a new player understands the game, robs the first bank, escapes,
buys the necklace and sees her reaction - without dying to the meter
while still learning the controls.

What changed:

- Main menu (`scenes/Menu.tscn`, now the main scene): Continue (only
  with a save), New Game (asks before deleting a saved family),
  How to Play, Quit.
- First-run tutorial card at home ("YOUR FIRST GIFT"): the five steps
  of the first loop with the exact keys. Dismissed once, remembered
  in the save (`tutorial_seen`); H brings it back at home.
- First-demand head start: while on gift 1 with no heists done, a run
  starts at 75 happiness with 120 seconds of no decay. Before this,
  60 happiness at 0.28/s gave about 3:34 total - too tight to learn
  driving + heist + mall + home. Now roughly 2:00 grace + 4:28 of
  decay, and the first gift adds +40.
- Save/load fix: happiness was saved but never restored. It is now
  loaded, floored at 15 so reloading is not instant death.
- Windows export preset (`export_presets.cfg`): Windows Desktop
  x86_64, output `../builds/MakeMyWifeHappy.exe`. Needs the Godot
  4.3 export templates installed on the build machine.

Still to verify by playing (owner): does the first bank reliably pay
enough for the $1,200 necklace in one run, and how the chase feels.
