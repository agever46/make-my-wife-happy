# Assets and AI disclosure

| File | Tool | Date | Prompt |
|---|---|---|---|
| `icon.svg` | hand-written SVG (AI-assisted code) | 2026-11-08 | placeholder heart icon |

All code in this repo so far was written with Claude Code (AI-assisted). No generated art or audio yet.

| `assets/characters/husband_walk.png` | Gemini (image generation, using husband_front as reference); background removed, 5 frames packed into a sheet (127x325 each) with a Python script | 2026-11-08 | "Using this exact character (same face, clothes, art style, proportions, same camera angle), draw 4 walking-cycle frames in a single row on a pure white background: left leg forward, legs together passing, right leg forward, legs together passing. Same size and same foot ground line in every frame." |
| `assets/characters/wife_happy.png`, `wife_neutral.png`, `wife_angry.png` | Gemini (image generation, husband image as style reference); background removed and split into three equal sprites with a Python script | 2026-11-11 | "Same art style as this character (stylized 3D-cartoon, painterly shading, clean outline, vibrant colors). A woman in her 30s sitting on a cozy purple sofa, holding a TV remote, seen from a 3/4 top-down game camera angle, full sofa visible. Draw 3 versions side by side in one row on a pure white background: (1) happy and smiling, (2) neutral, slightly impatient, raised eyebrow, (3) furious, arms crossed, red face. Same woman, same sofa, same size and position in all three. No shadows, no text." |
| `assets/props/coffee_machine.png`, `fridge.png`, `trash_can.png`, `dumpster.png`, `tv.png` | Gemini (image generation, husband image as style reference); background removed and split into five sprites with a Python script | 2026-11-11 | "Same art style as this character (stylized 3D-cartoon, painterly shading, clean outline, vibrant colors). Game furniture props seen from a 3/4 top-down game camera angle, each one separate with clear space between them, in one row on a pure white background: (1) espresso coffee machine on a small kitchen counter, (2) tall white fridge, (3) kitchen trash can with a lid, (4) large green street dumpster, (5) flat TV on a low TV stand, seen from behind/side. No shadows, no text." |
| `assets/tiles/floor_wood.png` | AI image generation (tool not recorded by the owner; likely Gemini), resized 1024 -> 256 px with Python | 2026-11-11 | Seamless tileable top-down wooden parquet floor, painterly cartoon style (prompt from the owner's chat). |
| `assets/tiles/grass.png` | AI image generation (likely Gemini), resized 1024 -> 256 px with Python | 2026-11-11 | Seamless tileable top-down green lawn grass, painterly cartoon style, flat even lighting, no shadows, no objects, 512x512 (prompt from the owner's chat). |
| `assets/items/coffee.png`, `coffee_milk.png`, `trash_bag.png`, `keys.png` | Gemini (image generation, husband image as style reference); background removed, split and resized (max 96 px) with a Python script | 2026-11-11 | "Same art style as this character (stylized 3D-cartoon, painterly shading, clean outline, vibrant colors). Small game item icons, each one separate with clear space between them, in one row on a pure white background: (1) a mug of black coffee, (2) a mug of coffee with milk foam, (3) a tied black trash bag, (4) a bunch of house keys with a heart keychain. No shadows, no text." |

Note (2026-11-12): the 3D version uses only the item icons (`assets/items/`) and the wife face crops (`assets/characters/wife_*.png`, HUD portrait). The other 2D sprites (husband, wife-on-sofa, furniture, tiles) are kept in `assets/` but are no longer used by the game; the 3D world uses built-in placeholder meshes until Blender models are added to `assets/models/`.
| `assets/items/laundry.png`, `mail.png`, `leash.png`, `grocery_bag.png`, `sponge.png`, `remote.png` | PLACEHOLDERS drawn with a Python (PIL) script, not AI-generated | 2026-11-12 | n/a - to be replaced with Gemini art in the same style as the other item icons (same file names, ~96 px tall, transparent background). |
| `assets/items/dinner_plate.png`, `ingredients.png`, `water.png`, `ketchup.png`, `cookie.png`, `toy.png` | PLACEHOLDERS drawn with a Python (PIL) script, not AI-generated | 2026-11-12 | n/a - to be replaced with Gemini art in the same style as the other item icons (same file names, ~96 px tall, transparent background). |

| `audio/*.ogg` (pickup, drop, step_done, quest_new, quest_complete, quest_failed, coin, wife_happy, wife_angry, meter_warning, step_wood, day_win, game_over, ui_click, work_loop) | ElevenLabs sound effects (model `eleven_text_to_sound_v2`) via the ElevenLabs MCP; mp3 converted to mono ogg and trimmed with a short fade-out (work_loop is a loop). Originals: `docs/sound-originals/*_elevenlabs_2026-11-13.mp3` | 2026-11-13 | Cartoony casual-game prompts (e.g. "A short cheerful two-note ding-ding confirmation chime with a sparkle, bright and bouncy, casual cooking game task step done"). Played by `scripts/autoload/Sfx.gd` (autoload), which listens to GameManager / QuestManager signals. AI-generated, KNOWN source. |
| `assets/items/pasta.png`, `tomato.png`, `carrot.png`, `basil.png`, `cheese.png` | PLACEHOLDERS drawn with a Python (PIL) script, not AI-generated | 2026-11-13 | n/a - to be replaced with Gemini art in the same style as the other item icons (same file names, ~96 px tall, transparent background). |
| `assets/items/brick_red.png`, `brick_blue.png`, `brick_yellow.png`, `brick_green.png` | PLACEHOLDERS drawn with a Python (PIL) script, not AI-generated | 2026-12-04 | n/a - original brick icons (rounded body, two studs). If replaced with AI art: do not name any brand in the prompt (see docs/BRICKS.md). |
| `assets/items/money_bag.png`, `ring.png`, `coat.png`, `plane.png`, `sports_car.png`, `house.png`, `pistol.png` | PLACEHOLDERS drawn with a Python (PIL) script, not AI-generated | 2026-12-04 | n/a - icons of the wife's wishes and the money bag; to be replaced with art in the same style (same file names, ~96 px, transparent background). No brand names in prompts. |
| `assets/items/vest.png`, `bank.png`, `gun_shop.png` | PLACEHOLDERS drawn with a Python (PIL) script, not AI-generated | 2026-12-05 | n/a - vest and destination icons; to be replaced with art in the same style (same file names). No brand names in prompts. |
| `assets/items/pistol.png`, `shotgun.png`, `smg.png`, `rifle.png` (128 px) | cut out of the Gemini weapon concept images (`docs/art-source/weapons/`) with `tools/make_weapon_icons.py` (Pillow: white background removed by a flood fill from the border, soft edge, cropped, fitted to 128x128 with a 6 px margin) | 2026-12-10 | replaces the PIL placeholders; same prompts as the 3D weapons (see `docs/ART.md` "Weapons"). Wide guns (shotgun, rifle) are thin in a square icon; the HUD box is 44x32 with aspect kept. |
| `assets/items/necklace.png`, `mall.png` | PLACEHOLDERS drawn with a Python (PIL) script, not AI-generated | 2026-12-06 | n/a - the gold necklace and the shopping mall icon; to be replaced with art in the same style (same file names). |
| `assets/items/wrench.png` | PLACEHOLDER drawn with a Python (PIL) script | 2026-12-06 | n/a - the garage icon. |
| `assets/items/casino.png`, `agency.png`, `broker.png`, `intel_memo.png`, `intel_photos.png`, `intel_blackfile.png` | PLACEHOLDERS drawn with a Python (PIL) script | 2026-12-06 | n/a - icons of the new places and of the stolen files. The agency is invented ("Bureau of Nosy Affairs"); no real organisation, name or logo is used. |
| `assets/items/costume.png` | PLACEHOLDER drawn with a Python (PIL) script | 2026-12-07 | n/a - the costume shop icon (wig and sunglasses). `Char_Disguise` is a placeholder model built in code (`PlaceholderFactory.gd`). |
| `assets/items/hospital.png`, `police.png`, `pub.png`, `restaurant.png`, `clothes.png`, `club.png`, `phone.png`, `taxi.png` | PLACEHOLDERS drawn with a Python (PIL) script | 2026-12-07 | n/a - icons of the new city places and of the phone / taxi apps. To be replaced with art in the same style (same file names). No brand names. |

## Home security / helicopter (placeholders)
`Prop_AlarmBox`, `Prop_Camera`, `Car_heli` are generated beveled boxes in `PlaceholderFactory.gd` (no external assets, no prompts). Replace with real models of the same names later.
`Car_traffic_0/1/2` (ordinary city traffic: hatchback, sedan, van, any body colour): generated beveled boxes in `PlaceholderFactory.traffic_car()` (2026-12-17, no prompts); a `Car_traffic_<n>.glb` would replace them (`docs/TRAFFIC.md`).
`Car_police_heli`, `Car_riot`, `Car_tank`: generated placeholders in `PlaceholderFactory.gd`; handcuff meter is drawn in code (`CrimeHUD.Cuffs`).

## Car_starter (Old Beater) - prompt for the real model
Planned pipeline (owner): Gemini image -> Meshy image-to-3D -> `assets/models/Car_starter.glb` (rules in `assets/models/README.md`: ~1 x 2 m, origin bottom-centre, nose towards +Z, apply scale/rotation). DONE 2026-12-06: owner generated it (Gemini -> Meshy image-to-3D, "Rusty Blue Door Runabout") and supplied the GLB.

Gemini prompt (2026-12-06): "A stylized 3D-cartoon game asset: a tiny, tired old beater car, boxy and chunky, slightly too short for its height, like a toy. Faded tan-brown body with patches of orange rust, one door replaced by a mismatched light-blue door from another car, a dented grey bumper, small round slightly dim headlights, cracked cloudy windows, a bent tail pipe, dull worn tires with plain grey hubcaps, one antenna. Cute and characterful, painterly shading, clean soft outline, simple rounded forms, low-poly friendly look. Camera: three-quarter front view from slightly above, the WHOLE car visible and centred, car about twice as long as wide. Pure plain white background, soft even lighting, no cast shadow, no ground, no text, no logos, no license plate text, no people. Single object only."
Optional second image for Meshy multi-view: same prompt with "exact side view, flat orthographic, nose pointing right" and a third with "exact front view".

| `assets/models/Car_starter.glb` | Gemini image -> Meshy AI (image-to-3D, textured, remeshed tris), supplied by the owner; textures downscaled 2048 -> 1024 px with a Python (PIL) script (14.8 MB -> 5.6 MB) | 2026-12-06 | the Car_starter prompt above. AI-generated, known source. Export: length along X, nose at -X, 2.46 x 1.4 x 1.6 m; corrected in `ModelLoader.FIXES` (yaw 90, scale 0.78 -> nose +Z, ~1.9 m long). |

## Car prompts in a classic hand-drawn cartoon style (2026-12-06) - NOT CHOSEN
The owner preferred the Meshy Old Beater look instead; the art direction is in `docs/ART.md`.
Owner asked for a "classic cat-and-mouse cartoon" look. The prompt describes the style in words and does NOT name the show or any brand (see the no-brand rule above). Not generated yet; if used, record the result here.

Template (replace CAR): "A single CAR in the style of a classic 1940s-50s hand-painted Hollywood slapstick cartoon: flat, warm saturated colors with soft painted shading, thick dark ink outlines of uneven weight, exaggerated chunky rounded shapes, big bulging round headlights like eyes, a wide goofy grille like a grin, bent and patched like it survived a hundred crashes, squash-and-stretch proportions, simple shapes, no realistic details, no photographic texture. Three-quarter front view from slightly above, the whole car visible and centred, car about twice as long as wide. Pure plain white background, even lighting, no cast shadow, no ground, no text, no logos, no people. Single object only."
Old Beater: CAR = "tired old beater car, faded tan-brown with orange rust patches, one mismatched light-blue door, dented grey bumper, bent exhaust pipe, one antenna".

## Sound samples, round 1 (2026-12-07)
ElevenLabs sound-generation API (model `eleven_text_to_sound_v2`, key stored as an environment secret, not in the repo), mp3 -> mono ogg (ffmpeg, vorbis q4). Originals: `docs/sound-originals/<id>_elevenlabs_2026-12-07.mp3`. NOT wired into the game yet: waiting for the owner's OK on the samples.
| id | length | loop | prompt |
|---|---|---|---|
| `audio/motorcycle_idle.ogg` | 4 s | yes | KEPT FOR MOTORCYCLES (owner: it sounds like a big cruiser motorcycle). Was generated as "engine_idle" with: "A small rattly old car engine idling, steady low putter with a slight wobble, cartoony casual game loop" |
| `audio/siren_near.ogg` | 4 s | yes | "A police car siren wailing up and down, close and loud, classic two-tone, cartoony casual game loop" |
| `audio/shot_pistol.ogg` | 1 s | no | "A single punchy pistol shot with a short echo, cartoony casual game sound effect, not too violent" |
| `audio/alarm_loop.ogg` | 4 s | yes | "A bank burglar alarm bell ringing loudly and continuously, urgent, cartoony casual game loop" |
| `audio/cash_register.ogg` | 1.5 s | no | "A cheerful cash register cha-ching with a coin ring, cartoony casual game sound effect" |

Round 1b (2026-12-07): the car engine was replaced by two candidates (the first one sounded like a motorcycle). Not wired yet; the chosen one becomes `audio/engine_idle.ogg`.
- `car_engine_a`: "A small old four-cylinder passenger car engine idling, smooth higher-pitched buzzy hum with a light mechanical rattle, enclosed car engine bay sound, not a motorcycle, no deep potato-potato rumble, casual game loop"
- `car_engine_b`: "An old tired economy hatchback car engine idling, thin whirring four-cylinder motor with a ticking valve rattle and an occasional small sputter, not a motorcycle, casual game loop"

Round 1c (2026-12-07), owner's verdict on the engine candidates: **B = "engine about to break" -> KEPT as `audio/engine_worn.ogg`** (use when the car condition is low, before it dies); **A rejected** (file removed). Two new candidates for the HEALTHY car engine, not wired yet (the chosen one becomes `audio/engine_idle.ogg`):
- `car_engine_c`: "A normal healthy family sedan car engine idling smoothly and steadily, soft low even hum, calm and consistent, no sputtering, no rattling, no misfires, heard from outside the car, casual game loop"
- `car_engine_d`: "A reliable small gasoline car engine running at idle, steady warm purr with a gentle low rumble, perfectly regular rhythm, clean and quiet, no coughing, no clunks, casual game loop"

Round 1d (2026-12-07), owner's verdict: **C = healthy car engine -> `audio/engine_idle.ogg`** (chosen; not wired yet). **D kept for boats -> `audio/boat_engine_idle.ogg`** (for the yacht / marina later; not wired). Prompts: see Round 1c.

## Sound samples, round 2: driving and chase (2026-12-07)
Same tool and process as round 1 (ElevenLabs sound-generation, `eleven_text_to_sound_v2`, mp3 -> mono ogg). Waiting for the owner's verdict, NOT wired yet. Note: the API allows only 6 parallel requests; two were retried.
| id | length | loop | prompt |
|---|---|---|---|
| `engine_die` | 2.5 s | no | "A tired old car engine coughs, sputters and dies with a final clunk and a small metallic rattle, cartoony casual game sound effect" |
| `car_scrape` | 1.2 s | no | "A car scraping sideways along a concrete wall, metal screech with a dull thud, short, cartoony casual game sound effect" |
| `police_arrive` | 2 s | no | "A short tense police alert sting: two quick siren whoops followed by a low dramatic brass hit, cartoony casual game sound effect" |
| `busted` | 2.5 s | no | "Handcuffs clicking shut with a metal clack, followed by a sad descending trombone wah-wah-wah, cartoony casual game sound effect" |
| `escaped` | 2 s | no | "A short triumphant relief sting: a quick upward whoosh and a cheerful bright jingle, cartoony casual game sound effect" |
| `police_car_ram` | 1 s | no | "A heavy car bump: a dull crunch of metal and a rattle of plastic, short, cartoony casual game sound effect" |
| `helicopter_loop` | 4 s | yes | "A police helicopter hovering overhead, steady thumping rotor blades with a turbine whine, seamless loop, cartoony casual game loop" |
| `dog_bark` | 1.5 s | no | "A police dog barking twice, sharp and angry, cartoony casual game sound effect" |

Round 2b (2026-12-07), owner's verdict: all of round 2 fine EXCEPT: `car_scrape` does not sound like a scrape but is perfect as a **rejection / "not allowed" sound -> renamed `audio/denied.ogg`** (use for impossible or forbidden actions: not enough money, locked door, ...). `helicopter_loop` had background noise: removed. New candidates (not wired yet):
- `car_scrape_a`: "Metal side of a car grinding along a rough stone wall: a harsh grating scrape that fades out, scratchy and gritty, no engine, no voices, dry, cartoony casual game sound effect" (1.2 s)
- `car_scrape_b`: "A short harsh metallic scraping screech of a car body dragging against a brick wall, with a small crunch at the start, no engine, no voices, dry, cartoony casual game sound effect" (1.5 s)
- `helicopter_a` (4 s loop): "Only the isolated sound of helicopter rotor blades chopping the air, a clean steady thump-thump-thump rhythm with a faint turbine hum, no wind, no background noise, no other sounds, dry, seamless loop"
- `helicopter_b` (4 s loop): "A close hovering helicopter with a clean deep rhythmic whop-whop-whop of the main rotor and a light whine, studio-clean isolated sound effect, no ambience, no wind, no voices, no radio, seamless loop"
Approved in round 2 (files in `audio/`): engine_die, police_arrive, busted, escaped, police_car_ram, dog_bark.

Round 2c (2026-12-07), owner's verdict: **both scrapes are good -> `audio/car_scrape_a.ogg` and `audio/car_scrape_b.ogg`, to be played alternately / at random (with a little pitch variation) so scraping does not get boring.** The owner changed their mind about the helicopter: the FIRST version (with the surrounding noise) is the one to use -> `audio/helicopter_loop.ogg` restored (same prompt as round 2). `helicopter_a` / `helicopter_b` rejected and removed.

## Sound samples, round 3: weapons and heist (2026-12-07)
Same tool and process (ElevenLabs sound-generation, `eleven_text_to_sound_v2`, mp3 -> mono ogg), two batches of 6 (API limit). Waiting for the owner's verdict, NOT wired yet. `shot_pistol` was approved in round 1.
| id | length | prompt |
|---|---|---|
| `shot_shotgun` | 1.5 s | "A single deep boomy shotgun blast with a pump-action cock afterwards, cartoony casual game sound effect, not too violent" |
| `shot_smg` | 1.5 s | "A short burst of fast submachine gun shots, rapid rat-tat-tat, cartoony casual game sound effect, not too violent" |
| `shot_rifle` | 1.5 s | "A single sharp high-power rifle shot with a long echo, cartoony casual game sound effect, not too violent" |
| `shot_enemy` | 1 s | "A single distant dull pistol shot from an enemy far away, flatter and quieter than a close shot, cartoony casual game sound effect" |
| `hit_player` | 1 s | "A cartoon character getting hit: a short comic oof grunt with a soft thump, funny and not painful, casual game sound effect" |
| `enemy_knocked_out` | 1.5 s | "A cartoon bonk on the head followed by a wobbling boing and little twinkling stars, comedy knockout, casual game sound effect" |
| `loot_pickup` | 1.2 s | "A quick rustle of paper cash being grabbed into a bag with a tiny coin jingle, cartoony casual game sound effect" |
| `reload` | 1.5 s | "A pistol magazine being slid out and a fresh one clicked in with a metallic clack, cartoony casual game sound effect" |
| `weapon_switch` | 0.8 s | "A quick gun being drawn from a holster with a soft metallic click, cartoony casual game sound effect" |
| `bullet_hit_wall` | 0.8 s | "A bullet hitting a concrete wall with a dry crack and a small ricochet whine, cartoony casual game sound effect" |
| `vault_open` | 3 s | "A heavy bank vault door unlocking: tumbler clicks then a deep metallic clunk and a slow creaking swing, cartoony casual game sound effect" |
| `van_escape` | 2.5 s | "A getaway van door sliding shut with a bang then the engine revving and tyres screeching away, cartoony casual game sound effect" |

Round 3b (2026-12-07), owner's verdict: `vault_open` sounded like a wooden safe and `van_escape` was not good: both removed. New candidates (not wired yet), with the leading silence trimmed:
- `vault_open_a` (3.5 s): "A massive steel bank vault door: heavy metal bolts retracting one after another with deep mechanical clanks, then a slow ponderous grinding swing of a multi-ton steel door with a deep resonant boom at the end, large reverberant metal room, no wood, no creaking"
- `vault_open_b` (3.5 s): "A big round bank vault wheel spinning with a ratcheting metallic whirr, then thick steel locking bolts sliding back with loud clunks and a heavy hydraulic hiss as the vault door opens, deep, metallic and echoing, no wood"
- `van_escape_a` (2.5 s): "A cargo van accelerating away fast: engine revving up hard with loud tyre screech and a short skid, then the engine sound fading into the distance, no door sounds, cartoony casual game sound effect"
- `van_escape_b` (2.5 s): "A big boxy delivery van tearing off from standstill: squealing wheelspin burnout, loud revving diesel engine climbing in pitch, then driving away and fading out, cartoony casual game sound effect, no voices"
Round 3c (2026-12-07), owner's verdict: both `vault_open_a` and `vault_open_b` are good (keep both, play a random one each time); the van escape is good too, but the getaway vehicle in heists is now the player's own car (no more van), so car versions were generated for comparison (not wired yet, leading silence trimmed):
- `car_escape_a` (2.5 s): "A small old car accelerating away fast from standstill: engine revving up hard with a tyre screech and a short skid, then the engine fading into the distance, no door sounds, cartoony casual game sound effect, no voices"
- `car_escape_b` (2.5 s): "A beat-up old family car tearing off: chirping wheelspin, a rattly little engine climbing in pitch, then driving away and fading out, cartoony casual game sound effect, no voices"
Owner's final pick: `car_escape_a` (it plays when you escape a heist in your car). `car_escape_b` and `van_escape_a/b` were deleted.
Round 3 sounds the owner did not comment on (shotgun, smg, rifle, enemy shot, hit, knockout, loot pickup, reload, weapon switch, bullet hit wall) are assumed OK until said otherwise.

Round 4 (2026-12-07, ElevenLabs `eleven_text_to_sound_v2`, prompt_influence 0.5, leading silence trimmed, not wired yet, waiting for the owner's verdict). Loops were generated with `"loop": true`:
| id | length | prompt |
|---|---|---|
| `city_ambience` (loop) | 12 s | "Calm city street ambience: distant traffic hum, a few faint car horns far away, birds chirping, a light breeze, no voices, no music, seamless loop, casual game ambience" |
| `engine_drive` (loop) | 5 s | "A small old car engine driving at a steady medium speed, a rattly four cylinder engine humming under load, seamless loop, no tyre noise, casual game sound effect" |
| `door_enter` | 1.5 s | "A building door opening with a short little bell chime and then closing softly behind you, cartoony casual game sound effect" |
| `door_locked` | 1.2 s | "A locked door handle rattling twice then a dull thud, a closed door that will not open, cartoony casual game sound effect" |
| `hide_rustle` | 1.5 s | "A person quickly diving into a leafy bush: rustling leaves and branches shaking then settling, cartoony casual game sound effect" |
| `dumpster_lid` | 1.8 s | "A metal dumpster lid lifting with a creak and then clanging shut over someone hiding inside, cartoony casual game sound effect" |
| `buy` | 1.2 s | "A cheerful purchase confirmation: a bright sparkly chime with a couple of coins clinking, short and happy, no cash register, cartoony casual game sound effect" |
| `property_bought` | 3 s | "A triumphant short fanfare with sparkles and a jingle of house keys for buying a new property, bright brass and chimes, no voices, cartoony casual game sound effect" |
| `rank_up` | 2.5 s | "A rising level-up fanfare: ascending glittering notes ending in a bright shiny chord, no voices, cartoony casual game sound effect" |
| `thief_raid_success` (thieves robbed you) | 3 s | "Burglars sneaking into a house and grabbing a loot bag: a window creak, hurried tiptoeing footsteps, a jingling sack and a sneaky little getaway sting, cartoony casual game sound effect" |
| `thief_raid_fail` (thieves stopped) | 3 s | "A home alarm blaring while a guard dog barks angrily and burglars run away yelping in panic, cartoony casual game sound effect" |
| `wife_gift` | 3 s | "A big happy surprise moment: sparkling harp glissando, twinkling chimes and a warm joyful chord, no voices, cartoony casual game sound effect" |

Round 5 (2026-12-07): the owner supplied 4 mp3 files of a man shouting in pain (file names `a_man_shouting_in_pa_1..4`, made outside this repo with a sound tool the owner did not name). Each is 1.03 s, stereo 48 kHz. Converted to mono ogg, leading silence trimmed, level matched to a mean of about -15 dB with a -3 dB peak limiter: `audio/enemy_hurt_1..4.ogg`. Originals: `docs/sound-originals/enemy_hurt_N_owner-provided_2026-12-07.mp3`. Wired: see round 5b below.
Round 5b (2026-12-07), owner's verdict: no cry on every hit. The cry plays only when the officer or guard falls down (knocked out), and it replaces the old `enemy_knocked_out` bonk, which did not fit: that sound (ElevenLabs, round 3) was deleted.

Weapons (2026-12-08): the 4 guns, pipeline Gemini image -> Meshy image-to-3D (see `docs/ART.md` "Weapons").
Step 1 done (2026-12-08): the owner generated 4 concept images in Gemini (image tool of the owner's Gemini account, from the prompts in `docs/ART.md` "Weapons"; the owner did not say which Gemini model). Kept as source/reference in `docs/art-source/weapons/` (a `.gdignore` keeps Godot from importing them):
| File | Size | Notes |
|---|---|---|
| `pistol_gemini_2026-12-08.jpg` | 1024x1024 | pistol, barrel to the right, 3/4 view; rusty slide, wooden grip, brass sights |
| `shotgun_gemini_2026-12-08.jpg` | 1344x756 | pump-action, taped wooden stock, ribbed pump handle |
| `smg_gemini_2026-12-08.jpg` | 1152x864 | boxy body, long curved magazine, front grip, green patch |
| `rifle_gemini_2026-12-08.jpg` | 1344x756 | hunting rifle with scope, taped wooden stock, brass scope rings |
Step 2 done (2026-12-09): the owner ran Meshy image-to-3D (textured) on each image and uploaded the exports: `Meshy_AI_Stylized_Pistol / Shotgun / Submachine_Gun / Sniper_Rifle_20261209_image-to-3d-texture.glb` (Meshy settings: not reported; the files were NOT low-poly: 450k-860k triangles, 4096 px textures, 45-54 MB each, so they are not in the repo). Barrel pointed to -X in the exports, models normalised to 1.9 units long.
Step 3 done (2026-12-09), by me with `tools/meshy_decimate.py` (pymeshlab quadric edge collapse with texture coordinates, then textures downscaled; deterministic, re-running gives the same bytes):
| File | Triangles | Length | Textures | Notes |
|---|---|---|---|---|
| `assets/models/Weapon_pistol.glb` | 8000 | 0.38 m | base 1024 jpg, metal/rough 512, normal 1024 | barrel +Z, origin at the grip, 1.7 MB |
| `assets/models/Weapon_shotgun.glb` | 8000 | 0.90 m | same | 1.7 MB |
| `assets/models/Weapon_smg.glb` | 10000 | 0.55 m | same | 1.9 MB |
| `assets/models/Weapon_rifle.glb` | 8000 | 1.00 m | same | 1.8 MB |
Command used (grip = grip position in the original file, read off a side render): `python3 tools/meshy_decimate.py IN.glb assets/models/Weapon_<id>.glb FACES LENGTH GRIP_X GRIP_Y`; pistol `8000 0.38 0.62 -0.20`, shotgun `8000 0.90 0.40 -0.05`, SMG `10000 0.55 0.36 -0.05`, rifle `8000 1.00 0.50 -0.05`. Orientation, size and grip origin are baked into these files (no `ModelLoader.FIXES` entry). The tool needs `pymeshlab`, numpy, Pillow (and `libopengl0` on a bare Linux box). Godot extracted the textures next to each GLB (`Weapon_<id>_0.jpg`, `_1.png`, `_2.png`), like for `Car_starter`.
Tool: pymeshlab 2025.7 (MeshLab filter `meshing_decimation_quadric_edge_collapse_with_texture`).


Cars round 2 (2026-12-19, by Muse with the owner's approval of 60 Meshy credits): sedan, sports, police and taxi in the Old Beater style.
Concept images generated with Muse's image model from the `docs/ART.md` prompt template (chunky toy-like car, painterly hand-painted texture, worn details, three-quarter front view, plain white background, no text/logos/people; police = white/blue with red-blue light bar and no lettering, taxi = yellow with checker stripe and blank roof sign). Kept in `docs/art-source/cars/<name>_concept_2026-12-19.webp`.
Meshy image-to-3D via API (textured, PBR, target polycount 30000, texture 2k, texture model meshy-7), 15 credits each, 60 total (balance 783 -> 723):
| File | Meshy task | Faces | Notes |
|---|---|---|---|
| `assets/models/Car_sedan.glb` | 01a29020-e603-7325-b1ed-0233863874fa | 31224 | teal family sedan, patched door, crooked antenna |
| `assets/models/Car_sports.glb` | 01a29021-eae7-7235-b49a-ae280cdf0253 | 30525 | red sports car, cream stripe, rear spoiler |
| `assets/models/Car_police.glb` | 01a29022-a1f3-73a3-ba65-8d7a7e9b353c | 31404 | white/blue police car, light bar, no lettering |
| `assets/models/Car_taxi.glb` | 01a29023-53db-7307-9908-cba514099fe4 | 30861 | yellow taxi, checker stripe, blank roof sign |
Exports: length along X, nose at -X, origin at the centre, ~0.96 m long. Orientation/scale/lift corrections live in `ModelLoader.FIXES` (yaw 90, scale 2.0 -> ~1.92 m, lift so wheels touch the floor); `ModelLoader` gained an optional `lift` fix. Verified 2026-12-19 in Godot 4.3: all five cars side by side (nose +Z, grounded, starter-sized), City and Dealer scenes load with the new sedan/sports on the dealer podiums, zero script errors. Godot extracted textures next to each GLB (`Car_<name>_0.jpg`, `_1.png`, `_2.png`).

Characters round 1 (2026-12-20, by Muse with the owner's approval of 180 Meshy credits; balance 684 -> 504):
Concept images generated with Muse's image model from the `docs/ART.md` template adapted for characters
(chunky toy-like, painterly hand-painted texture, full-body front view, symmetrical A-pose, plain white
background, no text/logos), kept in `docs/art-source/characters/<name>_concept_2026-12-20.webp`.
Meshy image-to-3D via API (textured, PBR, target polycount 30000, texture 2k, texture model meshy-7,
A-pose), 15 credits each, then Meshy rigging (biped, with fingers) 5 credits each. The rigging output's
Walking and Running GLBs were merged into one GLB per character in Blender 5.3.1 (both actions kept as
NLA tracks, exporter helper icosphere removed); origin bottom-centre, front +Z, real height in metres.
Installed under the existing model names so `ModelLoader.spawn` picks them up with the code placeholder
as fallback; `Char_Ped_C` aliases `Char_Ped_B`'s file (`ModelLoader.ALIASES`) instead of duplicating it.
Animation: `ModelLoader.drive_animation(model, speed)` plays Walking/Running by ground speed (gentle
idle sway when standing), hooked into Player3D, Pedestrian3D, Enemy3D, FootCop3D, Wife3D and Kid3D.
Guns attach to the right-hand bone on rigged characters (`PlaceholderFactory.attach_gun`); the arm does
not raise to aim. Outfit recolour and the disguise still use the code husband (no GLB for them).
The wife has no sitting pose: seated, she is sunk into the couch (Wife3D._pose_seated).
| File | Character | Height | Faces | Model task | Rig task |
|---|---|---|---|---|---|
| `assets/models/Char_Husband.glb` | husband, blue shirt, stubble | 1.75 m | 31242 | 01a2905f-550e-71d3-abda-0cc36cedeb77 | 01a29060-24a4-7780-9c2c-00062f5d6eb9 |
| `assets/models/Char_Wife.glb` | wife, pink top, bun | 1.65 m | 27298 | 01a29062-9309-70f6-ab69-34c19e247a14 | 01a29063-97d9-713c-9e14-098afabab415 |
| `assets/models/Char_Kid_B.glb` | kid boy, green shirt | 1.15 m | 31088 | 01a29064-3fa3-7443-b475-58695a885a35 | 01a29065-bd63-7629-8e3e-b8ecc2d54aa5 |
| `assets/models/Char_Kid_A.glb` | kid girl, yellow dress, pigtails | 1.10 m | 31266 | 01a29066-465b-75b3-a711-77848fcd36a8 | 01a29066-f4bf-72ee-9bb4-b6b8d798d6f7 |
| `assets/models/Char_Cop.glb` | police officer, blue uniform, badge | 1.78 m | 31002 | 01a29067-8569-738f-97f1-5f60a876dbb6 | 01a29068-b2a2-7323-8c0e-1fd047f3c52c |
| `assets/models/Char_Guard.glb` | security guard, sunglasses | 1.78 m | 31396 | 01a29069-7720-75b2-a774-5eea13a56278 | 01a2906b-4635-76a3-9c8c-5975864c6ee5 |
| `assets/models/Char_Ped_B.glb` | pedestrian man, orange hoodie | 1.75 m | 30967 | 01a2906b-e363-7360-aea8-8070c658c5cd | 01a2906d-b308-775a-8c3e-85c1de6e299e |
| `assets/models/Char_Ped_A.glb` | pedestrian woman, teal coat, handbag | 1.68 m | 30793 | 01a2906e-4bb7-71da-8fde-d35bfa2949f5 | 01a2906f-a2ca-7228-9b6e-3f9e9dfcc706 |
| `assets/models/Char_Shopkeeper.glb` | shopkeeper, apron, bow tie | 1.72 m | 29656 | 01a29070-60f9-7396-abe2-54abc0c4b40f | 01a29071-39bb-7315-92c0-68bdfacb0a7b |
Verified 2026-12-20 in Godot 4.3: all nine side by side in Walking pose, Menu/Main/City/Heist load,
zero script errors. Godot extracted textures next to each GLB (`Char_<name>_Image_0.jpg`, `_1.png`, `_2.png`).

## Sound pack (2026-12-20)
ElevenLabs API (sound-generation `eleven_text_to_sound_v2` default + music endpoint), owner-approved ~5,100 credits (12 SFX x 200 + 3 music minutes x ~900). mp3 originals in `docs/sound-originals/<id>_elevenlabs_2026-12-20.mp3`; converted to mono ogg (ffmpeg, vorbis q4, loudnorm peak -3 dB, leading silence trimmed on SFX, short fade-out). Music loops in code via Sfx (same as music_day).
| id | length | prompt |
|---|---|---|
| `music_city` | 60 s loop | "Light jazzy instrumental driving loop for a cartoon crime-comedy video game: playful upright bass, brushed drums, vibraphone and soft piano, sunny cheerful city mood, seamless loop, no vocals" |
| `music_heist` | 60 s loop | "Tense sneaky heist instrumental loop for a cartoon crime-comedy video game: pizzicato strings, muted trumpet, ticking percussion and soft bass, playful suspense, seamless loop, no vocals" |
| `music_chase` | 60 s loop | "Fast frantic cartoon police chase instrumental loop for a comedy video game: driving drums, brass stabs, racing bass line, silly high energy, seamless loop, no vocals" |
| `engine_start` | 2 s | "A car key turning in the ignition followed by a cheerful cartoon engine starting and settling into idle, short, casual game sound effect, no voices" |
| `car_door` | 1 s | "A cartoon car door opening then closing with a solid friendly thud, short, casual game sound effect, no voices" |
| `tire_screech` | 1.5 s | "Car tires screeching sharply during a fast cartoon turn, short skid, casual game sound effect, no engine, no voices" |
| `car_crash_big` | 2 s | "A big cartoon car crash: heavy metal crunch, shattering glass and a final clunk, funny not violent, casual game sound effect" |
| `car_horn` | 1 s | "A friendly cartoon car horn double honk, beep beep, short and cheerful, casual game sound effect" |
| `heat_up` | 1 s | "Police wanted level increases: dramatic short brass sting with a handcuff click, tense cartoon game sound effect" |
| `cop_shout` | 1.5 s | "A cartoon police officer shouting angrily to stop, muffled and unintelligible with no clear words, short, casual game sound effect" |
| `glass_break` | 1.5 s | "A shop window shattering, bright glass break with tinkling shards falling, short cartoon game sound effect" (candidate, not wired: no breakable-glass event yet) |
| `step_pavement` | 0.5 s | "A single soft footstep on concrete pavement, one shoe tap, very short, dry, casual game sound effect" |
| `pedestrian_oof` | 1 s | "A cartoon man saying oof when bumped into, short comic grunt, funny not painful, casual game sound effect" |
| `found_in_hiding` | 1.5 s | "Dramatic discovery sting: a cop finds someone hiding, sharp orchestral hit with a whistle, cartoon game sound effect" |
| `upgrade_bought` | 2 s | "Home upgrade built: a few cheerful hammer taps then a happy sparkling chime, cartoon game sound effect" |

Landmark buildings round (2026-12-20, by Muse with the owner's approval of 150 Meshy credits; balance 504 -> 354):
Concept images generated with Muse's image model from the `docs/ART.md` template adapted for buildings
(chunky toy-like, painterly hand-painted texture, three-quarter front view, plain white background,
no text/letters/logos/people/cars), kept in `docs/art-source/buildings/<name>_concept_2026-12-20.webp`.
Meshy image-to-3D via API (textured, PBR, target polycount 30000, texture 2k, texture model meshy-7),
15 credits each, no rigging. Installed as `assets/models/Bld_<name>.glb`; `CityWorld.LANDMARK_MODELS`
maps building id -> model, scaled non-uniformly to the building's existing rect footprint and height,
front facing the street; colliders, door triggers, big facade signs and sign posts stay code, and the
code shell/dressing is skipped for these ten. If a GLB is missing the old code building renders.
Orientation checked in a lineup render: all fronts face +Z except the dealer (glass front -X, yaw 90
in `CityWorld.LANDMARK_YAW`). Door alignment is approximate: the model door is centred, the game's
door trigger stays at `door_x` (dealer door is on the model's side face).
| File | Building (id, rect, height) | Faces | Meshy task |
|---|---|---|---|
| `assets/models/Bld_home.glb` | home, 10x8, 3.4 | 23349 | 01a2908c-1b31-720c-9cca-4cfa41157961 |
| `assets/models/Bld_bank.glb` | city_bank, 11x11, 4.2 | 26172 | 01a2908d-0c0c-75ed-a557-b09a9556c20f |
| `assets/models/Bld_mall.glb` | mall, 10x8, 4.0 | 22374 | 01a2908d-076b-7218-86b5-d8b5a259852c |
| `assets/models/Bld_casino.glb` | casino, 10x11, 5.0 | 29453 | 01a2908d-0ecd-744b-8649-972cf6ea3ec0 |
| `assets/models/Bld_police.glb` | police, 19x11, 5.0 | 28291 | 01a2908d-085d-71c3-b0c4-b9f498c0c33b |
| `assets/models/Bld_hospital.glb` | hospital, 22x11, 6.6 | 29799 | 01a2908d-0cc3-74ff-b3a7-b940cdd08be0 |
| `assets/models/Bld_hotel.glb` | hotel, 9x8, 7.0 | 21888 | 01a2908d-0e9e-7461-8643-d2e4e9526819 |
| `assets/models/Bld_dealer.glb` | car_dealer, 9x8, 3.8 | 28723 | 01a2908d-0ae0-7619-b1d6-24f84d27fa5c |
| `assets/models/Bld_garage.glb` | garage, 9x8, 3.4 | 29061 | 01a2908d-09c3-7313-a8f9-01df1bd968c5 |
| `assets/models/Bld_gunshop.glb` | gun_shop, 9x8, 3.6 | 28532 | 01a2908d-0d7d-70f7-b2b9-d45e65badc5a |
Verified 2026-12-20 in Godot 4.3: City renders with all ten landmark shells, fronts facing the street,
zero script errors. Godot extracted textures next to each GLB (`Bld_<name>_0.jpg`, `_1.png`, `_2.png`).

## Sound fix round 2 (2026-12-20, local synthesis, no spend)
Playtest: groaning/laughing sound on entering car; tire screech too frequent/loud/long.
Root cause: ElevenLabs `engine_start.ogg` was mostly silence (0.4-1.2s) then a pure-tone
sweep 1930->705->380 Hz — a vocal-like groan, not an engine. `engine_idle`/`engine_worn`
are clean low loops (~100 Hz) and were kept.
- `audio/engine_start.ogg` REPLACED: locally synthesized (numpy+ffmpeg, mono ogg q4) starter
  crank (pulsed 52 Hz saw + filtered noise) -> ignition rev (58->115 Hz harmonics) -> idle
  settle, 1.25s, peak -2.3 dB. Original ElevenLabs mp3 kept in docs/sound-originals/.
- `audio/pickup.ogg` REPLACED (was silent, -63 dB peak): synthesized two-note chime
  (988/1319/1976 Hz sines), 0.38s, peak -3.6 dB.
- `audio/tire_screech.ogg` trimmed 1.48s -> 0.55s with fade, peak -5.1 -> -10.6 dB;
  trigger in Car3D now |steer|>0.95 and speed>max(10, 85% max_speed), cooldown 3000ms,
  call-site -14 dB (was steer>0.7, speed>8, 1500ms, -6 dB).
- `engine_start` v2 (2026-12-20): owner rejected v1 synthesis (did not sound like an
  engine start). Re-synthesized locally (numpy/scipy, no spend): key click + solenoid
  clunk, starter gear-mesh whine (~1.2 kHz harmonics + 800-2500 Hz band noise) amplitude/
  frequency-wobbled by uneven ~11 Hz compression pulses with low crank thumps and intake
  puffs, irregular first firings (weak/near-misfire pulses), exhaust impulse-response
  resonances, rev flare ~1350 rpm settling to ~750 rpm idle (25 Hz firing rate), 1.42s
  mono ogg q4, peak -3 dB. Alternative slower/deeper variant (8.6 Hz crank, 840 Hz whine,
  1.5s) delivered as engine_start_v2b.ogg for owner choice; not in game.
- `engine_start` v3 (2026-12-20): owner also rejected v2 synthesis. Two ElevenLabs
  variants generated (owner approved <=200 credits; 2 s each): A "Real car engine
  starting: key turn click, starter motor cranking whine for half a second, gasoline
  engine ignites and revs briefly, then settles into steady idle rumble. Close
  recording, dry, no music, no voices." B "Old small hatchback car starting up:
  starter cranks twice, engine catches with a sputter, exhaust putters into idle.
  Realistic field recording inside car, no speech, no music." Originals
  docs/sound-originals/engine_start_v3{a,b}_elevenlabs_2026-12-20.mp3; mono ogg q4
  peak -3 dB previews engine_start_v3{a,b}.ogg. Spectral check: A low ~100 Hz rumble
  throughout; B ~1.2 kHz starter whine then low idle; no vocal sweep in either.
  Owner approved BOTH (2026-12-20): A installed as `audio/engine_start.ogg` (healthy
  car), B installed as `audio/engine_start_old.ogg` (worn car, condition < 35),
  selected in Car3D driven setter.

## Footsteps replacement (2026-12-20)
- `audio/step_wood.ogg`, `audio/step_pavement.ogg` replaced with locally synthesized single footsteps (numpy+ffmpeg, mono ogg q4, peak -6.4 dB): heel-strike transient + sole noise + low thump; wood 0.22s hollow plank knock resonances, pavement 0.20s gritty sole tap. No paid generation. Owner reported previous steps did not sound real; samples sent for listening verdict.
- Footsteps v2 candidates (2026-12-20): owner rejected synthesized steps. Two
  ElevenLabs sequences (approved <=200 credits; 2 s each, ~80 credits each):
  wood "Single realistic footsteps walking on wooden floor indoors, sneakers, four
  clear steps, close dry recording, no music, no voices"; pavement "Single
  realistic footsteps walking on concrete pavement outdoors, sneakers, four clear
  steps, close dry recording, no music, no voices". Originals
  docs/sound-originals/step_{wood,pavement}_elevenlabs_2026-12-20.mp3. One clean
  step extracted from each (wood 0.82-1.07s, pavement 0.79-1.04s) as mono ogg q4
  0.25s peak -6 dB previews step_{wood,pavement}_v2.ogg; game files not yet replaced,
  awaiting owner listening verdict.

## Phase E home furniture round (2026-12-20)
Owner approved 12 Meshy items x 15 = 180 credits (balance 354 -> 174, verified).
Concepts in docs/art-source/furniture/<name>_concept_2026-12-20.webp, generated
with the image model, shared prompt prefix: "Cute stylized cartoon toy-like
painterly 3D game asset concept, single object centered, three-quarter front
view, plain white background, soft studio light, chunky rounded forms, no
people, no text, no logos, whole object visible with margin:" + item line
(purple 3-seat sofa; oval oak coffee table; TV on 2-drawer console; oak dining
table; chair with teal cushion; cream kitchen counter; mint retro fridge;
cream stove; sink cabinet with faucet; wood pantry with jars; front-load
washing machine; red espresso machine on side cabinet).
Meshy image-to-3D: meshy-t2.5, textured PBR, target polycount 30000, texture
2k, texture model meshy-7, no rigging. Installed under HouseLayout model names,
fit via ModelLoader.FIXES (origin centre, front +Z, scale/lift per cell):
- Prop_Couch task 01a29234-4b69-775a-8309-7c31983b1bd5
- Prop_CoffeeTable task 01a29235-00f3-7525-bbc3-a0728dbbbc41
- Prop_TV task 01a29235-b286-77f4-a871-16b26bebfec4
- Prop_DiningTable task 01a29236-62fb-70f8-a110-c17698c2c70b
- Prop_Chair task 01a29237-2a9f-72b6-9903-f84cfac007fa
- Prop_Counter task 01a29237-2c42-731f-b50b-3718e7fd7ce4
- Interact_Fridge task 01a29237-2bcd-731c-89c8-1b516ee69d92
- Interact_Stove task 01a29237-2b03-7630-a9a2-afabea09a20b
- Interact_Sink task 01a29238-30e9-7467-9f32-620193e42943
- Interact_Pantry task 01a29238-302b-77a2-8d9f-de34eabf99fe
- Interact_WashingMachine task 01a29238-2ece-711d-bb21-1b09308c986d
- Interact_CoffeeMachine task 01a29238-2f21-76a0-b264-fbb580b02977
Home dressing in code (HouseBuilder._build_home_dressing): wall pictures,
kitchen backsplash, rug pattern, floor/pendant lamps, plants by the TV.

## Library animations round (2026-12-20)
Owner approved 9 Meshy credits total (3 library animations x 3 credits; balance
174 -> 165, verified). Applied via Meshy animate API to the existing Phase A
rig tasks, merged into the existing GLBs in Blender 5.3.1 as extra NLA tracks
(Walking/Running, mesh, skins and textures preserved):
- Wife rig 01a29063-97d9-713c-9e14-098afabab415, animate task
  01a29245-a63e-700d-a493-b58bb8425b8a (6 credits): action 32 Chair Sit Idle
  Female -> clip `Sitting` (looping seated idle, replaces the code pose in
  Wife3D._pose_seated), action 52 Sit to Stand Transition Female -> clip
  `SitToStand` (played at 1.5x when she gets up to cook; walk waits for it).
- Husband rig 01a29060-24a4-7780-9c2c-00062f5d6eb9, animate task
  01a29247-50b6-7561-9959-22ea16fba814 (3 credits): action 234 Walk Forward
  While Shooting -> clip `GunAim` (chosen over bow/rifle/crouch variants as
  the pistol-appropriate aim; two-handed grip, arm raised). Wired:
  GunController sets Player3D.gun_aiming while aiming in the heist,
  ModelLoader.drive_animation plays GunAim by speed (slow in place standing);
  gun stays on the right-hand bone.

## Playtest fixes round (2026-12-20)
- GunAim clip copied for free from Char_Husband.glb into Char_Cop.glb / Char_Guard.glb (same Mixamo skeleton, rotation channels mapped by bone name, hips translation dropped) so police/guards aim with gun in hand; bullets spawn at muzzle.
- tire_screech.ogg rebuilt from the existing ElevenLabs original (1.4 s, pitched down, low-passed) — no new spend.

## One-hand aim + idle fix (2026-12-20, no spend)
tools/fix_gunaim_idle.py edited all Char_*.glb in place: GunAim left-arm
chain frozen in a down pose averaged from Walking (one-hand pistol hold,
owner request); static `Idle` clip added to every character (averaged
arms/legs/hips from Walking) so standing/knocked characters no longer
walk/run in place. Gun turned -90 degrees in the hand bone
(PlaceholderFactory.attach_gun) so the barrel points forward, not skyward.
