# Make My Wife Happy - notes for Claude (read first)

Godot 4.3 stylized-3D "cartoon GTA" (GL Compatibility). The wife wants expensive gifts; the husband robs places, drives a city, evades police and builds a life.
Owner speaks **Hebrew**: answer in Hebrew, short and plain: done / not done / next step. Code, comments, docs and commit messages in **English**.

## Working rules (decided by the owner)
- After every change: commit and push to the designated branch (currently `main`). Never open a PR unless asked, never rewrite history.
- Test headless with `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . res://tmp_x.tscn` (throw-away test scene + runner node added under `get_tree().root`, logs/screenshots to /tmp/claude-0/), check for `SCRIPT ERROR` / `Parse Error`, delete the temp files before committing. Run `godot --headless --path . --import` twice after script changes.
- Be honest: say what was verified (headless, screenshot) vs only compiled; never claim feel, sound or balance that was not measured. Balance numbers are guesses until the owner plays.
- One short design doc per feature in `docs/`. Record EVERY asset, prompt and tool in `docs/ASSETS.md`.
- No secrets, tokens or keys in the repo or chat. No real brand/show/character names in prompts or in the game (invented ones: "Bureau of Nosy Affairs", "Vermillion family").
- Art direction: `docs/ART.md` (the Meshy "Old Beater" model is the reference for everything; box models in `PlaceholderFactory.gd` are placeholders).

## Where things are
- Autoloads: GameManager, Campaign (central logic, save, scenes), QuestManager, EventManager, GameMode, Sfx, DebugConsole.
- Scenes: Main (home), City, Heist, Shop, Mall, Garage, Dealer, Broker. Docs: CRIME, CITY, HOME, PROGRESSION, REPUTATION, CONTROLS, SOUND, ART, ASSETS, DEBUG.
- Models: `assets/models/<Name>.glb` replaces the placeholder with the same name (see `assets/models/README.md`); orientation fixes go in `ModelLoader.FIXES`.
- Features built: heists, city (180x84), car dealer/garage, police chase (cars, foot cops, dogs, helicopter/riot truck/tank by handcuff heat), hiding, costumes, phone (taxi, scanner, helicopter), properties, jobs, patrol call, reputation ranks, Vermillion family, home upgrades + thieves, camouflage paint, save system.

## Next steps (owner's plan)
1. **Sound**: go through `docs/SOUND.md` with the owner, then create the sounds and wire them in `Sfx.gd` (engine/siren/helicopter are dynamic).
   ElevenLabs: there is NO MCP connector. The owner saved an API key as a network secret on the cloud environment (host `api.elevenlabs.io`, header `xi-api-key`); the proxy adds it, so just call the API without any key, e.g.
   `curl -X POST "https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128" -H "Content-Type: application/json" -d '{"text":"...","duration_seconds":2.0,"prompt_influence":0.5,"model_id":"eleven_text_to_sound_v2"}' -o x.mp3`
   (worked on 2026-12-07). Convert mp3 -> mono ogg into `audio/` (trim leading silence with `-af silenceremove=start_periods=1:start_threshold=-40dB:start_silence=0.02`; `reload` had 0.8 s of silence), keep the original in `docs/sound-originals/`, record each prompt in `docs/ASSETS.md`. Never print or store the key. If a call returns 401/403 the key is missing in that environment: use request_credential.
2. More cars in the Meshy style (sedan, sports, supercar, police): prompt template is in `docs/ART.md`.
3. Playtest round: the owner plays, sends notes, we fix one by one; balance pass.
4. Later: main menu with Continue, daily missions, police-career shift, boss at rank 30, multiplayer ideas.
