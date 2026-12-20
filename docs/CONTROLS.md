# Controls

## Keyboard (player 1)
- Move: WASD or arrow keys.
- Work at a station: HOLD E or Space. Tap E / Space: pick up or drop an item.
- Esc: pause. Enter: restart after the day ends. F1, ` or typing `debug`: debug console.

## Camera
- The camera follows the husband and stays inside the map. **Mouse wheel** or **+ / -** zooms (distance 8 to 25, default 15); the level is remembered in `user://settings.cfg`.
- **At home, in the city and in the heists the top view can be turned**: **Q** / **R** turn it 45 degrees, or hold the **right (or middle) mouse button** and drag (about 46 degrees per 100 px). Walking keys follow the turned view. Use it to see the door of a building that is hidden behind it. If the mouse does not look around, you are probably in the top view: the bottom of the screen says so, press **V** for the mouse camera.
- **At home** hold E or Space at the car in the yard: you get in and DRIVE it out onto the road (east edge); the city opens when you reach the road. E or Space gets you out again. **The car key is E or Space everywhere in the game** (home, city, after a bank): same key in and out.
- **Home and city: chase camera** (third person, behind the husband or the car; default on). Mouse = look around (the mouse is captured while playing; it is released in the pause menu, the phone and the debug console), W walks where the camera looks, the wheel or + / - zooms, **V** switches to the top view and back (remembered). In the car the view swings behind the car by itself; move the mouse to look around, it re-centres after 1 s without mouse movement. See `docs/CAMERA.md`.
- **Heists: the same chase camera.** The crosshair is the middle of the screen, the mouse aims, left button shoots, the wheel switches weapons, **V** = top view (mouse aiming like before). Walls between the camera and the husband disappear.
- Debug console: `zoom <8-25>`. Settings are in `scripts/world3d/CameraRig.gd` (`default_distance`, `follow_speed`, `look_ahead_north`).

## Mouse (player 1, works together with the keyboard)
- **Left click on the floor:** walk there. Hold and drag to follow the cursor.
- **Left click on a station / kid / wife:** walk there and work until the step is done (no need to hold anything).
- **Left click on an item:** walk to it and pick it up.
- **Right click:** drop the item you carry, or pick up the nearest one.
- **Hover:** stations and items glow softly and the cursor turns into a hand.
- A key press cancels the mouse order. There is no path finding: the husband veers around a corner a few times and then gives up, so steer around big obstacles yourself.
- Click anywhere on the Game Over / Day Complete screen to start again; click on the Pause screen to continue.

Implementation: `Player3D.gd` (`_unhandled_input`, `_click_at`, `_nav_input`), picking via camera ray against the stations' `pick_aabb()` and a sphere around items.

## Crime game (default)
- Home: as above. Hold E / Space at the car to start the bank job, hold E at the wife to give her what she wants.
- Heist: WASD move, mouse aim, hold left mouse button to shoot, hold E to loot / crack the vault / get out. **You leave the bank on foot**; your car waits outside where you parked it, run to it and press E / Space to get in (also during the police chase). See `docs/CRIME.md`.

## Driving (city)
- WASD / arrows: gas, brake / reverse, steer. E or Space: get out of / into the car (exception: next to a broken engine, holding E fixes it; Space still gets you out). Walk into a door to enter a building.
