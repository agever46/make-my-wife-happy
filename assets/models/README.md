# 3D models (Blender -> Godot)

Drop `.glb` (or `.gltf`) exports here. The game looks for a file with the exact name below; if none exists it uses
a built-in placeholder, so you can replace models one at a time. No code changes needed.

## Export rules
- 1 Blender unit = 1 metre. The house grid is 1 m x 1 m, so a fridge is about 0.9 x 1.9 x 0.8.
- **Origin at the bottom-centre of the object, on the floor (Z = 0 in Blender).**
- Model front faces **-Y in Blender** (glTF export "+Y up" turns this into +Z in Godot, which is what the game expects).
- Apply scale and rotation (Ctrl+A) before exporting. Export as glTF Binary (.glb), "+Y Up", with materials.
- Flat, stylized materials with a small bevel on the edges look best. No lights or cameras in the file.

## Names
| File | Footprint (cells) | Notes |
|---|---|---|
| `Interact_Fridge` | 1 x 1 | station `fridge` |
| `Interact_CoffeeMachine` | 1 x 1 | station `coffee_machine`; include the counter it stands on |
| `Interact_TrashCan` | 1 x 1 | station `trash_can` |
| `Interact_Dumpster` | 2 x 1 | station `dumpster` |
| `Char_Wife` | standing, ~1.7 m, front +Z | station `wife`. She sits on the couch AND walks / cooks, so model her standing with pivots `LegL`/`LegR` (hip), `KneeL`/`KneeR`, `ArmL`/`ArmR` (shoulder); the couch pose is made by rotating them. Optional `Skull`, `BrowL`, `BrowR` get the mood animation |
| `Char_Husband` | standing | the player; optional child nodes `LegL`, `LegR`, `ArmL`, `ArmR` (pivot at hip / shoulder) get the walk swing |
| `Prop_Counter` | 1 x 1 | kitchen counter |
| `Prop_Couch` | 3 x 1 | back towards -Z |
| `Prop_CoffeeTable` | 1 x 1 | |
| `Prop_Rug` | 3 x 2 | flat, no collision |
| `Prop_TV` | 2 x 1 | TV on its stand |
| `Interact_Stove` | 1 x 1 | station `stove`; include the counter |
| `Interact_Sink` | 1 x 1 | station `sink`; include the counter |
| `Interact_WashingMachine` | 1 x 1 | station `washing_machine` |
| `Interact_Stain` | 1 x 1 | flat stain on the carpet, shown only while its quest is active |
| `Interact_Clothesline` | 2 x 1 | station `clothesline` |
| `Interact_Mailbox` / `Interact_LeashHook` / `Interact_Dog` / `Interact_Car` | 1x1 / 0.4x1 / 1x1 / 2x1 | yard and hall stations |
| `Interact_ToyBox` | 1 x 1 | station `toy_box` |
| `Interact_Pantry` | 1 x 1 | station `pantry` (pasta) |
| `Interact_TomatoBed` / `Interact_CarrotBed` / `Interact_HerbBed` | 1x0.7 / 0.9x0.7 / 1x0.6 | garden beds in the yard |
| `Interact_BuildTable` | 1.5 x 1.5 | station `build_plate` (kids' brick table; the 6x6 stud base plate sits at y = 0.78) |
| `Interact_BrickBox` | 0.8 x 0.6 | station `brick_box` |
| `Char_Guard` / `Char_Cop` | standing, ~1.8 m | bank guard and police officer with a toy-like gun; optional child nodes `LegL`/`LegR`, `ArmL`/`ArmR` (the right arm is raised when aiming), `Head` |
| `Interact_VaultDoor` | 0.5 x 3 | station `vault_door` in the bank |
| `Interact_CashRegister` | 1 x 1 | stations `cash_1`..`cash_4` |
| `Interact_MoneyPile` | 1 x 1 | stations `vault_cash_1`..`3` |
| `Interact_Van` | 1.4 x 2.8 | station `getaway_van`, front towards +Z |
| `Prop_Crate` / `Prop_Bench` | 1x1 / 2x0.7 | cover in the bank |
| `Interact_WeaponRack` | 1.6 x 0.6 | gun shop; stations `rack_shotgun` / `rack_smg` / `rack_rifle` |
| `Interact_VestStand` | 1 x 0.8 | gun shop |
| `Char_Shopkeeper` | standing | gun shop; same pivots as the other people |
| `Interact_GiftStand` | 1.2 x 1.2 | display case in the mall (`gift_necklace`, `gift_ring`, ...) |
| `Char_Ped_A` / `_B` / `_C` | standing | pedestrians in the city; optional `LegL`/`LegR`, `ArmL`/`ArmR` |
| `Car_starter` / `Car_sedan` / `Car_sports` / `Car_super` | ~1 x 2 m, **nose towards +Z** | the four cars (drivable and on show); wheels not animated |
| `Interact_UpgradeBench` / `Interact_ToolChest` / `Interact_Podium` | 1.4x0.7 / 1x0.6 / 2x2.8 | garage and car dealer furniture |
| `Interact_SlotMachine` / `Prop_Roulette` | 1x1 / 2x1.2 | casino |
| `Interact_ServerRack` | 1 x 1 | the agency's servers, 2 m tall |
| `Char_Agent` / `Char_Broker` | standing | agency guard (dark suit), the info broker |
| `Prop_DiningTable` | 2 x 1 | |
| `Prop_Chair` | 0.6 x 0.6 | back towards -Z |
| `Prop_Bus` | 2.2 x 5 | the school bus; front towards +Z, door on the -X side |
| `Char_Kid_A` / `Char_Kid_B` | child, ~1.0 m | optional child nodes `LegL`/`LegR` (hip pivot), `KneeL`/`KneeR`, `ArmL`/`ArmR` get the walk and sit animation |

Where each one stands is set in `scripts/world3d/HouseLayout.gd` (cell, size, rotation).

- `Car_police` - police car (white, blue stripe, light bar with child nodes `LightRed` / `LightBlue` that the chase script flashes). Placeholder until a real model is supplied.
- `Char_Disguise` - the husband in a pink dress, blond wig and sunglasses (same pivots as `Char_Husband`: LegL/LegR, ArmL/ArmR, Head). Placeholder.
- `Prop_AlarmBox` - red alarm box with a yellow light (home security prop). `Prop_Camera` - pole with a camera. `Car_heli` - small helicopter with a `Rotor` pivot (placeholder boxes).
- `Car_police_heli` (blue helicopter with spotlight, `Rotor` pivot), `Car_riot` (water cannon truck, `LightRed`/`LightBlue`), `Car_tank` (army tank). Generated placeholders.

- `Car_starter.glb` is a real model (Meshy). Its export is not in the usual orientation; `ModelLoader.FIXES` rotates and scales it. Add an entry there for other Meshy cars instead of editing the file.
| `Weapon_pistol` / `Weapon_shotgun` / `Weapon_smg` / `Weapon_rifle` | barrel ~0.35 / 0.85 / 0.5 / 0.95 m | held weapons (husband, guards, cops) and the gun shop display; DONE 2026-12-09: Meshy models shrunk by `tools/meshy_decimate.py`, barrel to +Z, origin at the grip, real size baked in (see `docs/ART.md`, `docs/ASSETS.md`) |
