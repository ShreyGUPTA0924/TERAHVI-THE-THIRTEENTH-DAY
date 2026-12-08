# PHASE_1_COMPLETION_REPORT.md — Rawat Kothi: Playable Atmosphere Shell

> **Status:** **PHASE 1 COMPLETE (STOPPED BEFORE PHASE 2 AS INSTRUCTED)**
> **Branch:** `phase-1-kothi-shell` (branched cleanly from Phase 0 `62b100e`, preserving `bd1b923`)
> **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Primary Renderer:** `mobile` | **Fallback:** `gl_compatibility`

---

## 1. Implemented Features
- **Core Game Systems (Autoloads):** `SettingsManager`, `ClueDatabase` (`MASTER_CLUE_MATRIX.csv` loader & prerequisite validator), `InventorySystem`, `ObjectiveSystem`, `BehaviourTracker`, `DehleezSystem`, `GameState`, and `SaveSystem` (versioned JSON save/load for `autosave` and `slot_1`..`slot_3`, including corrupted-file rejection).
- **First-Person Bodycam Player (`player_bodycam.tscn`):** Full physical body rig (sweater torso, arms, hands, legs, footwear, hidden head proxy for shadows/mirrors), stride-synced stone/wood footsteps, crouching, sprinting, hand reach animations, restrained `bodycam_optics.gdshader`, equippable **Kerosene Lantern**, **2003 MiniDV Camcorder** (with IR Night-Vision shader), and **Portable Field Recorder**.
- **Subtle Clue Interaction Style:** `2 px` low-opacity reticle dot (`4 px` on hover), minimal contextual `[E]` prompt, subtle `0.08` rim sheen hover only—zero permanent outlines or bright glowing markers.
- **10-Zone Navigable Rawat Kothi (`rawat_kothi.tscn`):**
  1. Main Entrance & *Dehleez* (porch steps, wooden threshold, *Aipan* art, shoes outside).
  2. *Aangan* Central Courtyard (open sky, stone trough/brass vessel, bench, potted plants, winter dust particles).
  3. Main Living Room (*diwan*, coffee table, 2003 newspaper, CRT TV, 1986 framed portrait, Nov 2003 calendar, light switch).
  4. Dining Room (large table with space for 13 chairs, 6 chairs, steel *thalis*/glasses, brass jug).
  5. Traditional Kitchen (counter, pressure cooker, copper/brass pots, masala *dabbas*, pickup Old Brass Key, broom).
  6. *Puja* Room & Corridor Mirror Alcove (wooden platform, brass *diyas*, synchronized `MirrorRig` with mourning cloth).
  7. Protagonist's Bedroom (upper west wing: bed, woollen blanket, cupboard, desk, books).
  8. Upper Floor & Deodar Staircase (14 steps + ramp collider, railings, upper *Aangan* balconies).
  9. Devendra's Study (upper east wing: Nagra IV-S workstation, `14TH DAY` box `CLUE_003`, rotary landline, desk note, reel shelves).
  10. Storeroom & Concealed Lower-Level Cavity (trunks, wooden almirah, sealed plaster/vent slit shell).
- **Menus & Core UIs:** Atmospheric 3D `MainMenu`, `PauseMenu` (Save/Load slots), `SettingsMenu` (`Low`/`Medium`/`High`, Resolution, Scale, Fullscreen, VSync, Shadows, Textures, Fog, Post-Processing, AA, 5 Audio buses, Accessibility & Key Remapping), `InventoryUI` (`Tab`), `HouseLedgerUI` (`J` paper notebook with Journal, Clues, 1986 Photo inspection, House Map, Objectives), `NagraAnalyzerUI` (wired to Phase 0 4-stem WAVs + live bus mixers + spline/splice-repair prototype), and `DehleezPromptUI`.
- **November Kumaon Atmosphere & Spatial Audio:** 6-stage time-of-day cycle (`MORNING`, `MIDDAY`, `AFTERNOON`, `SUNSET`, `EVENING`, `NIGHT` via `T` test key) + 3D spatialized audio emitters (`courtyard_november_ambience.ogg`, `study_clock_hum.ogg`, `kitchen_room_tone.ogg`, stone/wood footsteps, door creak, switch click).

---

## 2. Created Scenes & Modified Scripts
- **New Scenes:** `scenes/ui/main_menu/main_menu.tscn`, `scenes/ui/settings/settings_menu.tscn`, `scenes/ui/main/pause_menu.tscn`, `scenes/ui/inventory/inventory_ui.tscn`, `scenes/ui/ledger/house_ledger_ui.tscn`, `scenes/ui/nagra/nagra_analyzer_ui.tscn`, `scenes/ui/main/dehleez_prompt_ui.tscn`, `scenes/player/player_bodycam.tscn`, `scenes/environment/rawat_kothi/rawat_kothi.tscn`, `tests/automated/phase1_smoke.tscn`.
- **New & Updated Scripts:** `scripts/systems/...` (8 autoload scripts), `scripts/player/player_bodycam.gd`, `scripts/interaction/interactable_object.gd`, `scripts/interaction/kothi_door.gd`, `scripts/benchmarks/mirror_reflection.gd`, `scripts/environment/{kothi_material_library.gd, november_atmosphere.gd, kothi_room_zone.gd, rawat_kothi_builder.gd, rawat_kothi_controller.gd}`, `scripts/ui/{main_menu.gd, settings_menu.gd, pause_menu.gd, inventory_ui.gd, house_ledger_ui.gd, nagra_analyzer_ui.gd, dehleez_prompt_ui.gd}`, `tests/automated/phase1_smoke_tests.gd`.

---

## 3. New Procedural Assets (`ASSET_REGISTER.csv` Updated)
- `tools/texture_pipeline/generate_kothi_textures.py` → 5 PBR sets (`kumaon_stone`, `slate_roof`, `aged_plaster`, `deodar_wood`, `cement_floor`; 20 maps at 1024×1024) + 5 prop textures (`aipan_traditional.png`, `aipan_with_rekha.png`, `calendar_nov_2003.png`, `newspaper_2003.png`, `family_photo_1986.png`).
- `tools/audio_pipeline/generate_kothi_audio.py` → 3 looping `.ogg` room ambiences + 5 `.wav` foley SFX.

---

## 4. Renderer Configuration & Measured Full-House Benchmarks (Intel Iris Xe)
Measured on `Intel(R) Iris(R) Xe Graphics` (Windows 64-bit, 16 GB RAM) running automated traversal inside `rawat_kothi.tscn -- --kothi-bench`:

| Renderer & Preset | Load Time | Avg FPS | 1% Low FPS | Avg / P99 Frame ms | Draws / Prims | Static RAM | Godot VRAM | Errors |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`mobile` — 720p LOW** (`0.85` scale) | `30.28 ms` | **117.78 FPS** | **70.68 FPS** | `8.49 / 14.15 ms` | `46` / `5,304` | `59.88 MB` | `92.32 MB` | **0** |
| **`mobile` — 1080p MEDIUM** | `31.55 ms` | **93.66 FPS** | **59.52 FPS** | `10.68 / 16.80 ms` | `23` / `83,068` | `61.34 MB` | `156.84 MB` | **0** |
| **`mobile` — 1080p HIGH** | `29.76 ms` | **81.93 FPS** | **54.12 FPS** | `12.21 / 18.48 ms` | `23` / `88,048` | `61.56 MB` | `159.91 MB` | **0** |
| **`gl_compatibility` — 720p LOW** (`0.85` scale) | `37.95 ms` | **117.00 FPS** | **79.87 FPS** | `8.55 / 12.52 ms` | `120` / `5,304` | `50.04 MB` | `58.97 MB` | **0** |
| **`gl_compatibility` — 1080p MEDIUM** | `35.10 ms` | **68.70 FPS** | **37.09 FPS** | `14.56 / 26.96 ms` | `890` / `83,068` | `50.46 MB` | `70.03 MB` | **0** |

- **Benchmark Takeaway:** `mobile` is confirmed as the optimal primary renderer for Rawat Kothi (`23` batched draw calls vs `890` in OpenGL at `1080p MEDIUM`), while `gl_compatibility` at `720p LOW` (`117.00 avg / 79.87 1% low / 58.97 MB VRAM`) provides a strong, verified Compatibility fallback for non-Vulkan GPUs. Intel UHD 620 remains a provisional target (untested on physical UHD 620 hardware).

---

## 5. Errors Discovered & Corrected During Phase 1
1. Fixed unquoted commas inside 5 rows of `story/MASTER_CLUE_MATRIX.csv` caught by `ClueDatabase.get_csv_line()`.
2. Fixed `Variant` inferred typing errors in `rawat_kothi_controller.gd`, `class_name` preload resolution in `rawat_kothi_builder.gd`, `Array[Dictionary]` assignment in `game_state.gd`, and SubResource naming in `player_bodycam.tscn`.
3. Silenced `gl_compatibility` `screen_space_aa` warning by guarding `SettingsManager` when running on OpenGL.

---

## 6. Automated Verification Results & Unresolved Issues
- `tests/validate_phase0.py`: **PASSED** (Phase 0 files, clues, voices, and 4-stem audio intact).
- `tests/automated/phase1_smoke.tscn`: **PHASE_1_SMOKE_PASSED: All 20 automated checks verified** on both `mobile` and `gl_compatibility`.
- **Unresolved Items Carried Forward:**
  1. `[CONSULTATION REQUIRED]` Regional Kumaoni ritual/dialect verification (`STORY_BIBLE.md`).
  2. Physical Intel UHD 620 & AMD Radeon iGPU hardware benchmarking not yet performed (only dev Iris Xe measured).
  3. High-detail Blender furniture/props and rigged NPC `.glb` characters deferred to Phase 2–3 (`ASSET_REGISTER.csv`).
  4. Manual visual & gameplay-feel inspection deferred until full build per `PROJECT_RULES.md`.

---

## 7. Phase 2 Recommendations
1. Implement **Day 1 (Funeral Arrival -> Study `14TH DAY` Splice)** and **Day 2 (Devgarh Bazaar -> *Nimbu-Mirchi* -> Interactive *Aipan* Painting -> First Silent Ledger Rewrite)**.
2. Bake `LightmapGI` inside Rawat Kothi once higher-detail furniture meshes are placed.
3. Wire provisional AI Hindi voice cues from `assets/audio/voice_samples/` directly to Day 1–2 interactions and subtitles.
