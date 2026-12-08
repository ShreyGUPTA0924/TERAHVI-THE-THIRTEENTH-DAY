# TERAHVI: THE THIRTEENTH DAY — Phase 1 QA Build Guide (`QA_README.md`)

> **Build:** Phase 1 Visual & Gameplay Acceptance Test (`phase-1-qa-review`)
> **Engine:** Godot `4.7.2.stable` (Windows x64) | **No Godot Editor Required**

---

## 1. Launching the Standalone Build

Double-click **`TERAHVI_Phase1_QA.exe`** in this folder (keep `TERAHVI_Phase1_QA.pck` in the same directory).

### Testing All 5 Graphics Configurations
1. **Mobile — 720p Low:** Launch `TERAHVI_Phase1_QA.exe` -> `Settings` -> `Graphics` -> click **Low** -> `Save & Apply`.
2. **Mobile — 1080p Medium:** Launch `TERAHVI_Phase1_QA.exe` -> `Settings` -> `Graphics` -> click **Medium** -> `Save & Apply`.
3. **Mobile — 1080p High:** Launch `TERAHVI_Phase1_QA.exe` -> `Settings` -> `Graphics` -> click **High** -> `Save & Apply`.
4. **Compatibility — 720p Low:** Run from PowerShell/CMD:
   ```powershell
   .\TERAHVI_Phase1_QA.exe --rendering-method gl_compatibility
   ```
   Then select **Low** (`1280 x 720`) in `Settings` -> `Graphics`.
5. **Compatibility — 1080p Medium:** Run with `--rendering-method gl_compatibility` and select **Medium** (`1920 x 1080`).

*(Helper `.bat` launchers are also included in this folder for quick 1-click Compatibility testing.)*

---

## 2. Default Controls

| Key / Input | Action |
| :--- | :--- |
| `W A S D` | Walk |
| `Shift` | Sprint |
| `Ctrl` / `C` | Crouch |
| `Mouse` | Look around |
| `E` | Interact / Open Door or Drawer / Inspect / Pick up |
| `F` | Toggle Lantern / Light |
| `V` | Raise / Lower 2003 MiniDV Camcorder |
| `N` | Toggle Camcorder IR Night Vision *(when camcorder raised)* |
| `Mouse Wheel` | Cycle Handheld Equipment *(Lantern / Camcorder / Field Recorder)* |
| `Tab` | Open / Close Inventory (`Satchel`) |
| `J` | Open / Close House Ledger (`Journal / Clues / Photos / Map / Objectives`) |
| `T` | Cycle November Time-of-Day (`MORNING -> MIDDAY -> AFTERNOON -> SUNSET -> EVENING -> NIGHT`) |
| `Esc` | Pause Menu / Close Open Panels |

---

## 3. Guided 10-Zone Inspection Route

1. **Zone 1 — Entrance & Dehleez:** Spawn on the stone approach/porch. Look down at your boots/trousers/torso, examine the shoes outside, inspect the **Dehleez** wooden threshold (`[E]`) and choose `"Aarav"` or `"Remain Silent"`, then open the front door (`[E]`).
2. **Zone 2 — Aangan Courtyard:** Step across the *Aipan* mat into the open-sky courtyard. Look up at the slate eaves & winter dust motes, inspect the stone water trough/brass vessel and wooden bench, listen to the mountain wind/distant temple bell.
3. **Zone 3 — Main Living Room (West Ground Door):** Enter via the west courtyard door. Toggle the light switch by the door (`[E]`), inspect the *Kumaon Sandesh* newspaper on the table, the CRT TV, Nov 2003 wall calendar, and the **1986 Framed Portrait** on the west wall.
4. **Zone 4 — Dining Room (East Ground Door):** Cross back through the *Aangan* into the East dining room. Inspect the 6-chair table, steel *thalis*, steel glasses, and brass water jug.
5. **Zone 5 — Traditional Kitchen (North off Dining):** Walk north into the kitchen. Listen to the kitchen room tone, inspect the pressure cooker, brass/copper pots, masala *dabbas*, and pick up the **Old Brass Key** (`[E]`) from the shelf (verify it appears in `Tab` Inventory).
6. **Zone 6 — Puja Room & Mirror Alcove (North-Center Gallery):** Walk west out of the kitchen past the stairs into the *Puja* room (`brass diyas`, wooden platform), then step slightly left to the **Corridor Mirror Alcove**. Move, crouch, and toggle equipment while watching your synchronized full-body reflection beneath the draped white cloth.
7. **Zone 8 — Staircase & Upper Gallery:** Climb the deodar staircase (`X = +3.0`) to the upper floor (`Y = 3.2`). Walk along the upper wooden balconies overlooking the *Aangan* courtyard.
8. **Zone 7 — Protagonist's Bedroom (Upper West Door):** Open the upper west door, enter the bedroom, check bed/blanket/desk/cupboard/window sightlines.
9. **Zone 9 — Devendra's Study (Upper East Door):** Cross the upper corridor to the east study door. Listen to the wall clock tick & 50Hz hum, **open/close the sliding desk drawer** (`[E]`), read **Devendra's Desk Note**, inspect **`14TH DAY` Reel Box (`CLUE_003`)**, and operate the **Nagra IV-S Recorder** (`[E]`) to scrub and mix all 4 synchronized stems.
10. **Zone 10 — Storeroom & Sealed Cavity (Ground Northwest):** Descend the stairs, enter the northwest storeroom door (`[E]`), inspect the wooden trunks, almirah, and the **Sealed Plaster Section** on the north wall.
