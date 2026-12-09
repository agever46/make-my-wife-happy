# Art direction (decided by the owner, 2026-12-06)

**Reference = `assets/models/Car_starter.glb`** (the Old Beater, made with Gemini -> Meshy). Everything in the game should look like it:
stylized 3D cartoon, painterly hand-painted textures with soft shading, worn/rusty/patched details, chunky rounded forms, a bit of
character (mismatched parts, dents, a crooked antenna), slightly dull metals. The flat-colour beveled boxes in `PlaceholderFactory.gd`
are only PLACEHOLDERS until each thing gets a model like this. The "classic hand-drawn cartoon" prompt (see ASSETS.md) was NOT chosen.

## Pipeline
1. Gemini image with the template below (CAR replaced by the thing).
2. Meshy image-to-3D (textured, remeshed triangles). Optional extra images: exact side view and front view.
3. Put the `.glb` in `assets/models/<Name>.glb` (names in `assets/models/README.md`). Downscale textures to 1024 px (see the Car_starter row in ASSETS.md).
4. Check orientation: the game wants the front at +Z, origin at the bottom centre, 1 unit = 1 m. If the export is different, add the yaw / scale
   to `ModelLoader.FIXES` instead of editing the file.
5. Record file, tool, date and prompt in `docs/ASSETS.md`.

## Prompt template (same style as the first car)
"A stylized 3D-cartoon game asset: THING, chunky and toy-like, simple rounded forms, painterly hand-painted texture with soft shading and clean soft
outline, worn and characterful (patches, dents, rust where it fits), low-poly friendly look. Camera: three-quarter front view from slightly above,
the WHOLE object visible and centred. Pure plain white background, soft even lighting, no cast shadow, no ground, no text, no logos, no people.
Single object only."
Characters: add "full body, standing, arms slightly away from the body, neutral pose" and ask Meshy for a T/A-pose rig only if animation is needed
(the game animates `LegL/LegR/ArmL/ArmR` pivots; Meshy models would need rigging first - not solved yet).

## Rules
- No brand, show or character names in prompts (describe the look in words).
- Same style for every car (sedan, sports, supercar, police, taxi, truck...), props and buildings; keep the proportions toy-like (cars ~1 x 2 m).

## Weapons (planned 2026-12-08: Gemini image -> Meshy)
Four models, replacing the box guns of `PlaceholderFactory.attach_gun` (the husband, guards and cops) and the display gun in the gun shop:
`Weapon_pistol`, `Weapon_shotgun`, `Weapon_smg`, `Weapon_rifle` (`assets/models/Weapon_<id>.glb`, ids from `Weapons.gd`).
- Target size in the game (barrel length): pistol ~0.35 m, SMG ~0.5 m, shotgun ~0.85 m, rifle ~0.95 m. Meshy exports are usually bigger or smaller: the scale goes into `ModelLoader.FIXES`, not into the file.
- Orientation: the barrel must point to +Z after the fix (the arm is turned forward when aiming); origin near the grip. Fix with `yaw` in `ModelLoader.FIXES`, as for `Car_starter`.
- Gemini prompt = the template above, with THING replaced and the camera line changed to "three-quarter SIDE view from slightly above, the barrel pointing to the right" (a long thin object is foreshortened from the front). If Meshy struggles, add an exact side view as a second image.
- THING texts (toy-like, no real brands or markings): pistol = "a chunky toy-like cartoon pistol: rounded oversized slide, big friendly grip, scuffed dull-metal body, a worn wooden grip, a small dent and a bit of rust, stubby barrel"; shotgun = "a chunky toy-like cartoon pump-action shotgun: fat barrel, big sliding pump handle, worn wooden stock with a crack held together by a strip of tape, dull dark metal with rust spots"; SMG = "a chunky toy-like cartoon submachine gun: boxy rounded body, stubby barrel, a long curved magazine hanging below, a short stock, scratched dull metal with one mismatched painted patch"; rifle = "a chunky toy-like cartoon hunting rifle with a scope: long barrel, big worn wooden stock, a round chunky scope, dull metal with rust and a strip of tape".
- DONE 2026-12-09: Gemini concept images (`docs/art-source/weapons/`) -> Meshy -> `tools/meshy_decimate.py` -> `assets/models/Weapon_<id>.glb`. Meshy exports came as 450k-860k triangles: always decimate (the tool) before they go into the game; aim for 8-10k triangles for a held item, 1024 px textures. Tell Meshy to use a low polycount when generating: it did not respect that this time.
- In game: `PlaceholderFactory.weapon_model(id)` loads the model; `attach_gun` turns it 90 degrees about X so the barrel follows the raised arm (the old box guns pointed UP when aiming; the fallback boxes still do). The gun shop racks show the model lying on the shelf (`ShopWorld._show_weapon_on_rack`, scale 1.4).
- Optional: the same white-background images can become the 2D weapon icons of the HUD and the gun shop (`Item3D.ICONS`) after cutting out the background.

