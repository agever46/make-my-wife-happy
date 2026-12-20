# Camera

Two modes in `scripts/world3d/CameraRig.gd`:

1. **Top view** (default in the shops; the second choice at home, in the city and the heists): angled diorama camera, see `docs/CONTROLS.md`. Where the chase camera exists (home included) Q / R or a right / middle mouse drag turns it, and click-to-walk works, so the mouse is never dead in this view.
2. **Chase camera** (home, city and heists, `CameraRig.enable_chase()` called by `Main`, `CityWorld` and `HeistWorld`; V toggles, the choice is saved in `user://settings.cfg`, key `camera/chase`, default on):
   third person behind the husband (over the right shoulder) or the car, like a shooter.
   - Mouse look: yaw and pitch, sensitivity `CHASE_SENS` (0.003 rad/px). The mouse is captured only while `GameManager.is_playing()`, the game is not paused and `capture_allowed` is true (`CityWorld` turns it off while the phone or the debug console is open; `Main` while the home menu / tutorial is open).
   - **Mouse-camera recovery (2026-12-20, owner: "the camera broke, the mouse cannot move it, maybe I pressed something"):** V is saved, so one stray press used to kill mouse look in every scene and across restarts, with no on-screen clue, and at home the top view could not be turned with the mouse at all. Now: a bottom hint reads "TOP VIEW - press V for the mouse camera" while the top view is on; V only toggles while playing with no menu/phone/console open; camera input is in `_input` (a HUD panel cannot swallow mouse motion); the capture is re-asserted every frame, so Esc / Alt-Tab / another node releasing the mouse heals next frame instead of leaving a free cursor that hits the screen edge; mouse motion turns the view whenever capture is wanted, even in the frame the OS released it; right-drag turns the top view at home too, and click-to-walk returns in the top view at home and in the city. A plain right click still drops/picks an item (it fires on release, only if the mouse did not drag).
   - On foot: `yaw` is copied to `Player3D.input_yaw`, so W walks away from the camera, A/D strafe. The character turns to face where it walks.
   - Driving: `CityWorld` sets `follow_yaw` (car heading + PI); the camera swings behind the car, except for 1 s after the last mouse movement (free look). The car keeps its own steering (A/D).
   - Distances: 4.2 m on foot, 7 m in the car (+ half of the speed pull-back `extra_distance`), FOV 68 (top view 38). Wheel zoom 0.6x to 2.2x.
   - A ray from the character to the camera (world layer) pulls the camera in front of walls.
   - The minimap stays north-up; a yellow wedge shows where the camera looks.

## Heists (2026-12-17)
- Same camera and the same saved V choice as in the city. Distance 3.8 m, look-at height 1.75 m (the husband is full size there).
- **Aiming:** the crosshair is the middle of the screen (the mouse is captured, so there is no cursor). `CameraRig.aim_point()` takes the point where the middle ray meets the bullet height (0.8 m), and `GunController` shoots from the husband at that point, so the shot lands where the crosshair is although the camera is over the shoulder. Looking at the sky or at a spot closer than 1.5 m falls back to "straight ahead".
- **Walls:** the rooms are small and the walls 2.4 m high, so the camera is not pulled in (that put it on the husband's back). Instead every wall, half wall and door-frame part between the camera and the husband, or within 1.2 m of the camera, is hidden (its shadow stays). They are in the group `cut_away`; the door frame only has a collider on `Station3D.LAYER_CAMERA` (16), so people and bullets ignore it.
- The wheel switches weapons (it does not zoom); + / - zoom. Station highlights under the mouse are off while the mouse is captured.
- Verified headless/xvfb: the walls vanish and come back (V back to the top view), W walks where the camera looks, a shot flies to the crosshair point. Not verified: how it feels, tight corners (the camera can still end up inside a corner room), gamepad.

Not done / open: no aiming in the city (no guns there); values (distance, pitch, sensitivity, shoulder offset) are first guesses, not tuned by feel; gamepad not handled; the sky is a flat colour, visible now at the horizon.
