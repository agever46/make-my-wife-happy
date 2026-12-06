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
