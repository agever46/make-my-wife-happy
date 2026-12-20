# Sound list (everything the game needs)

Status: HAVE = file exists in `audio/` ("wired" = also played by the game; "candidate" = generated, waiting for the owner's verdict, so NOT wired); MISSING = nothing yet. Priority: **P1** = the game feels dead without it, **P2** = clearly better with it, **P3** = polish.
Type: one-shot (OS), loop (LP), dynamic (DY: pitch/volume follows the game, e.g. engine speed), music (MU).
Wiring: `scripts/autoload/Sfx.gd` plays `audio/<id>.ogg`; a missing file is silent, so we can add them one at a time. `Sfx.play(id, db, pitch_jitter)` one-shot, `Sfx.play_random([ids])` variants, `Sfx.set_loop(channel, id, db, pitch)` a dynamic loop that the owner calls EVERY frame (it stops 0.2 s after the last call): channels `engine` (Car3D), `siren` and `heli` (Pursuit), `alarm` (HeistManager). Mono ogg, short fade-out, peak around -3 dB.

## 1. Driving (the car)
| id | what | type | prio | status |
|---|---|---|---|---|
| engine_idle | engine ticking over (healthy car) | LP | P1 | HAVE, wired: the car you drive; pitch and volume follow the speed |
| engine_drive | engine under load; pitch + volume follow the speed (`audio/engine_drive.ogg`, round 4) | DY | P1 | HAVE (not wired, candidate) |
| motorcycle_idle | idle of a big motorcycle, for the future motorcycles (sound exists: `audio/motorcycle_idle.ogg`) | LP | P3 | HAVE (not wired) |
| boat_engine_idle | boat engine for the yacht / marina; sound exists: `audio/boat_engine_idle.ogg` | LP | P3 | HAVE (not wired) |
| engine_worn | engine about to break (low car condition), loop; sound exists: `audio/engine_worn.ogg` | LP | P2 | HAVE, wired: replaces engine_idle when the car condition is under 35% |
| engine_die | engine coughs and dies ("ENGINE DIED") | OS | P1 | HAVE, wired |
| engine_fix_loop | tinkering/wrench while you hold E on the engine | LP | P2 | MISSING |
| engine_start | key turn + engine starts (getting in the car) | OS | P2 | HAVE, wired: Car3D driven setter (2026-12-20) |
| car_door | door open/close (get in / out) | OS | P2 | HAVE, wired: Car3D driven setter (2026-12-20) |
| tire_screech | sharp turns at speed | OS/DY | P2 | HAVE, wired: hard steer above 8 m/s, 1.5 s cooldown (2026-12-20) |
| car_scrape | scraping a wall / hitting a building; TWO variants (`car_scrape_a`, `car_scrape_b`) played at random | OS | P1 | HAVE, wired: random variant on a hard hit (max one per 0.5 s) |
| car_crash_big | hard impact | OS | P2 | HAVE, wired: impact above 7 (else scrape) (2026-12-20) |
| car_horn | horn (also for the taxi arriving) | OS | P3 | HAVE, wired: H while driving (2026-12-20) |
| smoke_hiss | damaged car smoking | LP | P3 | MISSING |

## 2. Police and the chase
| id | what | type | prio | status |
|---|---|---|---|---|
| siren_far / siren_near | police siren; louder and faster as the nearest car gets closer | DY | P1 | HAVE, wired: `siren_near` only, louder and higher as the nearest police car comes closer (silent beyond 80 m); no separate siren_far |
| police_arrive | "they are coming" sting when the chase starts | OS | P1 | HAVE, wired: when a chase starts |
| radio_chatter | police radio crackle for the scanner app | LP/OS | P2 | MISSING |
| busted | handcuffs click + sad sting | OS | P1 | HAVE, wired: caught in the city and downed in a heist |
| escaped | relief sting when you lose them | OS | P1 | HAVE, wired: you lost the police |
| police_car_ram | thud when a police car bumps you | OS | P1 | HAVE, wired: max one per 0.7 s |
| helicopter_loop | rotor, louder when close (3+ handcuffs) | DY | P1 | HAVE, wired: louder as the helicopter is closer |
| riot_truck_engine + water_cannon | heavy engine; water spray burst when it slows you | LP + OS | P2 | MISSING |
| tank_engine + tank_rumble | tracks clanking, deep rumble | LP | P2 | MISSING |
| dog_bark / dog_growl | dog unit spots you | OS | P1 | HAVE (dog_bark), wired: the dog unit appears, or sniffs / sees you |
| cop_shout | "Stop right there!" mumble (no real words needed) | OS | P2 | HAVE, wired: chase start, under police_arrive (2026-12-20) |
| whistle | patrol-call whistle | OS | P3 | MISSING |
| heat_up | handcuff count goes up | OS | P2 | HAVE, wired: Campaign.add_heat crossing a cuff (2026-12-20) |

## 3. Guns and the heist (the bank)
| id | what | type | prio | status |
|---|---|---|---|---|
| shot_pistol / shot_shotgun / shot_smg / shot_rifle | one per weapon | OS | P1 | HAVE, wired: `shot_<equipped weapon>` |
| shot_enemy | guard / cop shooting at you (a bit duller, distant) | OS | P1 | HAVE, wired |
| reload / dry_fire / weapon_switch | gun handling | OS | P2 | HAVE reload + weapon_switch; weapon_switch wired, reload NOT wired (there is no reload in the game yet), dry_fire MISSING |
| bullet_hit_wall | impact on cover | OS | P2 | HAVE, wired |
| hit_player | you are hit (cartoon "oof") | OS | P1 | HAVE, wired |
| enemy_hurt_1..4 | a guard / police officer GOES DOWN (knocked out): cry of pain, 4 variants at random, never the same twice in a row (owner-provided). Not played on every bullet. Replaces the old enemy_knocked_out bonk | OS | P1 | HAVE, wired |
| alarm_loop | bank alarm bell (starts when you fire or open the vault) | LP | P1 | HAVE, wired: rings from the first shot or the open vault until the heist ends |
| vault_open_a + vault_open_b | steel vault door (random one each time) | ElevenLabs | P2 | HAVE, wired (random one each time) |
| loot_pickup | cash grab / rustle | OS | P1 | HAVE, wired: register, vault cash and a copied file |
| car_escape_a | escaping a heist in your own car: tyres + engine | ElevenLabs | P2 | HAVE, wired |
| glass_break | window / display case | OS | P3 | HAVE (not wired, candidate: no breakable-glass event yet) (2026-12-20) |

## 4. Walking, the city, people
| id | what | type | prio | status |
|---|---|---|---|---|
| step_wood | footstep indoors | OS | - | HAVE |
| step_pavement / step_grass | outdoor steps | OS | P2 | HAVE step_pavement, wired: Sfx.footstep in City scene; step_grass still MISSING (2026-12-20) |
| city_ambience | distant traffic, birds (loop under everything) | LP | P1 | HAVE (not wired, candidate) |
| door_enter / door_locked | going into a building; the "closed" thud | OS | P1 | HAVE (not wired, candidates) |
| pedestrian_oof | you hit a pedestrian ("OOF!") | OS | P2 | HAVE, wired: Pedestrian3D.knock_down (2026-12-20) |
| hide_rustle / dumpster_lid | bush and dumpster hiding | OS | P1 | HAVE (not wired, candidates) |
| found_in_hiding | cop finds you | OS | P2 | HAVE, wired: Pursuit._found (2026-12-20) |
| costume_change / clothes_change | costume shop, Fashion House | OS | P2 | MISSING |
| phone_open / phone_tap / taxi_arrive | phone and taxi | OS | P3 | MISSING |
| helicopter_ride_home | your own helicopter taking off | OS | P3 | MISSING |
| goons_appear | Vermillion goons sting (family level 3+) | OS | P2 | MISSING |

## 5. Money, shops, home
| id | what | type | prio | status |
|---|---|---|---|---|
| coin | money received | OS | - | HAVE |
| buy | purchase ok | OS | P1 | HAVE (not wired, candidate) |
| denied | "not allowed / impossible" (not enough money, locked door...); sound exists: `audio/denied.ogg` | OS | P1 | HAVE, wired: not enough money / refused purchase, and stepping up to a shut or locked door |
| cash_register | shops, tills, property income | OS | P2 | HAVE, wired: every purchase and collecting a property's till |
| property_bought / rank_up | big sting: new property, new reputation rank | OS | P1 | HAVE (not wired, candidates) |
| upgrade_bought | home upgrade built (hammer + chime) | OS | P2 | HAVE, wired: Campaign.buy_home_upgrade (2026-12-20) |
| thief_raid_success / thief_raid_fail | thieves rob your home / are stopped (alarm, dog bark) | OS | P1 | HAVE (not wired, candidates) |
| tribute_paid / tax_taken | family collects | OS | P3 | MISSING |
| pickup, drop, work_loop, step_done, ui_click | home chores | OS/LP | - | HAVE |
| quest_new, quest_complete, quest_failed, wife_happy, wife_angry, meter_warning | home quests and wife | OS | - | HAVE |
| wife_gift | she receives the gift (big happy) | OS | P1 | HAVE (not wired, candidate) |
| dog_bark_home | the yard dog | OS | P3 | MISSING |

## 6. Menus and music
| id | what | type | prio | status |
|---|---|---|---|---|
| music_day | home music | MU | - | HAVE |
| music_city | driving music (light, jazzy) | MU | P1 | HAVE, wired: Sfx music state machine, crossfade (2026-12-20) |
| music_heist | tense heist loop | MU | P1 | HAVE, wired: Sfx music state machine, crossfade (2026-12-20) |
| music_chase | fast chase loop (swaps in when the chase starts) | MU | P1 | HAVE, wired: Pursuit sets chase music, crossfade (2026-12-20) |
| music_garage / music_shop | calm shop loops | MU | P3 | MISSING |
| menu_open / menu_close / menu_hover | home menu, car menu, phone | OS | P3 | MISSING |
| day_win, game_over | results | OS | - | HAVE |

## Totals
About 70 sounds are missing. Suggested order: P1 of sections 1, 2, 3 (driving, chase, guns, alarm) + city_ambience + music_city/chase/heist, then the rest.
Implementation notes: the engine and the siren are *dynamic* (they need code that sets pitch/volume every frame), the rest are plain `Sfx.play(id)` calls to add at the right place. Music should crossfade between city / chase / heist.
Record every file in `docs/ASSETS.md` (tool, date, prompt) like the first sounds.

## Fix round 2 (2026-12-20)
engine_start groan traced to the file itself (tone sweep); synthesis attempts rejected
by owner; final: ElevenLabs v3a clean start (healthy car) + v3b sputtering start as
engine_start_old (worn car, condition < 35), both owner-approved. pickup was silent;
replaced with synthesized chime (0.38s).
tire_screech trimmed to 0.55s, quieter, extreme-turn-only trigger. See docs/ASSETS.md.
