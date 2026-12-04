# Brick building (kids' build quests)

While the kids play, they ask the husband to build something with them: **"Mia: build me a TOWER!"** (tower, house, bridge; 5 bricks each).

## How it plays
- The build table (living room, top right) shows the target as see-through "ghost" bricks on a studded base plate; the next brick breathes.
- Each brick = two steps: grab the brick of the right colour from the **brick box**, then hold interact at the **table** to snap it on. The brick pops into place.
- Done in time: money + happiness, the model stays on the table. Out of time: the unfinished build falls apart and the wife loses happiness.
- Only one build at a time (`QuestData.group = &"build"`). Requires `kids_playing`. Debug: `quest build_tower_a`, `build_house_b`, `build_bridge_a`...

## Code
- `scripts/quests/BrickBlueprints.gd` - the data (colours, blueprints). Add a blueprint here and it is a new quest automatically.
- `QuestDB._build_quests()` turns blueprints into quests (steps alternate fetch / place).
- `scripts/world3d/Brick3D.gd` - the brick mesh (beveled box + studs); `BuildPlate3D.gd` - the table: ghosts, placing, falling apart.
- Logic -> world: `QuestManager.quest_step_done(quest, step_index)` (new signal) tells the table which brick to place.
- Items `brick_red|blue|yellow|green` (icons in `assets/items/`, placeholders drawn with a script).

## Copyright and trademark rules for this feature (not legal advice - ask a lawyer before a commercial release)
Generic interlocking building bricks as an idea are free to use; what is protected is the *brand and specific designs* of existing products.
- NEVER use the word "LEGO" (or Duplo, Technic, set names) or its logo anywhere: code, file names, docs, store page, tags, AI prompts.
- No minifigures or look-alikes, no copies of specific sets, no official models / photos / instructions.
- No "compatible with ..." or "in the style of ..." marketing.
- Our bricks are our own design: soft beveled edges, our own colours, our own names ("bricks", "blocks").
- When making brick art with an image generator, never name a brand, and check the result for logos or minifigure-like characters.
