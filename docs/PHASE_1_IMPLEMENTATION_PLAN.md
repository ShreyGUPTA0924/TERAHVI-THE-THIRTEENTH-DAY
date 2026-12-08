# PHASE_1_IMPLEMENTATION_PLAN.md — Core Engine, Accessibility & Rawat Kothi Greybox

> **Do Not Begin Phase 1 Until Phase 0 Sign-Off.**
> **Goal:** Build the runnable core Godot architecture, full accessibility/comfort settings, the `GameState` + `HouseLedger` + `Dehleez` + `NagraAudio` system scaffolds, and the navigable 3D **Rawat Kothi** interior/courtyard layout.

---

## 1. Phase 1 Milestones & Tasks

### Task 1.1 — Core Autoloads & Save/Load Framework
- Implement `systems/state/game_state.gd` matching `GAME_STATE_SPEC.md` schema (`user://save_slot_0.json` serialization + migration version).
- Implement `systems/narrative/clue_database.gd` loading `story/MASTER_CLUE_MATRIX.csv` at boot/editor-tool time to validate every Clue ID and flag.
- Implement `systems/narrative/behaviour_tracker.gd` (`BEHAVIOURAL_HORROR_SPEC.md`) tracking mirror gaze, cupboard choice, hesitation, and walking pace locally.

### Task 1.2 — Production First-Person Bodycam Rig, Subtle Interaction & UI
- Upgrade the Phase 0 `camera_poc` player into `scenes/player/player_bodycam.tscn` (`BODYCAM_CAMERA_SPEC.md`):
  - Complete body rig (jacket/kurta torso, arms, hands, trousers, boots) with shadow casting & mirror reflection layer.
  - Physical interaction animations (hand reach for doors, drawers, light switches, telephone receiver, Nagra buttons).
  - **Subtle Clue Interaction Style:** Tiny `2–3 px` center reticle dot, subtle hover opacity/sheen lift, minimal lower-center prompt (`[E]`), zero permanent outlines, and zero bright yellow or glowing clue markers.
  - Equippable **2003 MiniDV Camcorder** (viewfinder + IR Night Vision) and **Portable Field Recorder**.
  - **Inventory, Evidence & Soft Objectives:** Physical item/evidence collection routed into House Ledger + quiet handwritten objective reminders.
  - **Directional Audio & Subtitles:** Spatialized 3D sound emitters (`AudioStreamPlayer3D`) wired to speaker-tagged subtitles.
- Implement **Main Menu, Pause Menu, Save/Load Slots & Accessibility/Graphics Settings**:
  - Camera Sway `(0–100%)`, Lens Distortion `(0–100%)`, FOV `(75°–95°)`, Motion Blur `(Off/Low)`, Mouse Sensitivity, Invert Y, Subtitles Toggle & Size, Graphics Presets (`LOW 720p UHD 620 Target` / `MEDIUM 1080p Iris Xe` / `HIGH`), plus Resolution Scale, Shadow Quality, Fog, and Particle toggles under `mobile` primary with `gl_compatibility` fallback (`HARDWARE_COMPATIBILITY_MATRIX.md`).

### Task 1.3 — Rawat Kothi 3D Greybox-to-Textured Shell (`scenes/locations/rawat_kothi.tscn`)
- Build accurate, scale-checked architectural layout of **Rawat Kothi** (2 floors + courtyard + sealed lower passage):
  - Front wooden **Dehleez** & stone **Aangan** (courtyard with old well & veranda).
  - Ground floor: Dining/Living Hall, Traditional Kitchen, *Puja* Room, Grandmother's Room, Storeroom (+ hidden staircase cavity behind cupboard), Locked Study (Devendra's room).
  - Upper floor: Aarav's Bedroom, Mahendra's Room (with lockable door for Day 5), Corridor with Plaster/Vent Slit, Upper Balcony looking toward misted valley.
- Add `OccluderInstance3D` stone wall occluders + initial `LightmapGI` bake test.
- Fetch & apply **CC0 PBR textures** (Poly Haven / AmbientCG stone, slate, damp timber, lime plaster) via automated download script and update `ASSET_REGISTER.csv`.

### Task 1.4 — Signature System Scaffolds
- `systems/dehleez/dehleez_controller.gd`: Nighttime trigger + 3-choice prompt UI (`Aarav` / `Silent` / `Dev`).
- `systems/journal/house_ledger_ui.gd`: Tabbed journal (Entries, Clues, Photographs, Map) supporting silent mutations.
- `systems/audio/nagra_analyzer_ui.gd`: Functional 4-bus stem mixer + oscilloscope waveform + scrubbing player wired to Phase 0 PoC stems.
- **Kumaon November Atmosphere:** Cold valley fog shader, pale afternoon directional sunlight vs warm 60W tungsten interior bulbs, flickering bulb script, and continuous ambient wind/distant temple bell/pressure cooker bus.

### Task 1.5 — Automated Phase 1 Validation Suite
- Headless Godot boot check (`--headless --quit`) verifying zero parse/script errors across all autoloads and scenes.
- Automated `GameState` save/load round-trip unit test & `MASTER_CLUE_MATRIX.csv` integrity check.
- Automated FPS telemetry script walking fixed paths across two representative Phase 1 benchmark scenes (`Rawat Kothi Ground Floor & Aangan` and `Devgarh Approach & Winter Fog Test`), measuring **average FPS, 1% lows, frame times (ms), RAM usage, and rendering errors** under **both `mobile` (Primary) and `gl_compatibility` (Compatibility Fallback)** on Intel Iris Xe (`720p LOW` and `1080p MEDIUM`).

---

## 2. Phase 1 Definition of Done
- Player boots into Main Menu -> Settings -> Rawat Kothi in 100% first-person bodycam view.
- All rooms of Rawat Kothi are navigable with interactive doors, light switches, covered mirrors, handheld camcorder, House Ledger UI, and functional 4-stem Nagra PoC playback.
- Automated headless tests & Iris Xe frame-time benchmark pass and are logged in `PHASE_1_COMPLETION_REPORT.md`.
