# Camera

Two modes in `scripts/world3d/CameraRig.gd`:

1. **Top view** (default in the house, the shops and the heists): angled diorama camera, see `docs/CONTROLS.md`.
2. **Chase camera** (city only, `CameraRig.enable_chase()` called by `CityWorld`; V toggles, the choice is saved in `user://settings.cfg`, key `camera/chase`, default on):
   third person behind the husband (over the right shoulder) or the car, like a shooter.
   - Mouse look: yaw and pitch, sensitivity `CHASE_SENS` (0.003 rad/px). The mouse is captured only while `GameManager.is_playing()`, the game is not paused and `capture_allowed` is true (`CityWorld` turns it off while the phone or the debug console is open).
   - On foot: `yaw` is copied to `Player3D.input_yaw`, so W walks away from the camera, A/D strafe. The character turns to face where it walks.
   - Driving: `CityWorld` sets `follow_yaw` (car heading + PI); the camera swings behind the car, except for 1 s after the last mouse movement (free look). The car keeps its own steering (A/D).
   - Distances: 4.2 m on foot, 7 m in the car (+ half of the speed pull-back `extra_distance`), FOV 68 (top view 38). Wheel zoom 0.6x to 2.2x.
   - A ray from the character to the camera (world layer) pulls the camera in front of walls.
   - The minimap stays north-up; a yellow wedge shows where the camera looks.

Not done / open: heists and the house stay in top view (the cut-away interiors do not suit a camera behind the character); no aiming in the city (no guns there); values (distance, pitch, sensitivity, shoulder offset) are first guesses, not tuned by feel; gamepad not handled; the sky is a flat colour, visible now at the horizon.
