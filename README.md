# TERAHVI: THE THIRTEENTH DAY

> *A family can bury a body. It cannot bury a name.*

**TERAHVI** is a first-person bodycam-inspired Indian psychological horror game set in **Devgarh** (Kumaon, Uttarakhand) in **November 2003**. Built in **Godot 4.7.2 Stable** (GDScript) for Windows 64-bit PCs, prioritizing integrated GPU compatibility (`mobile` primary with verified `gl_compatibility` fallback).

---

## Project Structure

- `AGENTS.md` — Permanent rules for 100% first-person bodycam POV, locked story canon, subtle interactions, and integrated-GPU optimization.
- `story/` — Locked narrative documents (`STORY_BIBLE.md`, `MASTER_TIMELINE.md`, `FAMILY_TREE.md`, `MASTER_CLUE_MATRIX.csv`, `OMEN_SYSTEM.md`).
- `docs/` — Technical specifications, `HARDWARE_COMPATIBILITY_MATRIX.md`, `PRE_PHASE_1_AUDIT.md`, `PHASE_0_COMPLETION_REPORT.md`, and `PHASE_1_COMPLETION_REPORT.md`.
- `scenes/` — `ui/` (Main Menu, Pause, Settings, Inventory, House Ledger, Nagra, Dehleez), `player/` (`player_bodycam.tscn`), `environment/rawat_kothi/` (10-zone navigable ancestral mansion), and `benchmarks/`.
- `scripts/` — Modular GDScript subsystems (`systems/game_state/`, `clue_database/`, `behaviour_tracker/`, `save_system/`, `dehleez/`, `inventory/`, `objectives/`), environment builders, player/camera, and UI.
- `tools/` — Offline Python + `edge-tts` + `FFmpeg` + `Pillow` voice, 4-stem Nagra audio, PBR texture, and ambience pipelines.
- `tests/` — Phase 0 Python validator (`validate_phase0.py`) + Phase 1 automated Godot smoke suite (`tests/automated/phase1_smoke.tscn`).

---

## Running & Validating (Godot 4.7.2)

- **Launch Game (Main Menu -> Rawat Kothi):** Open `project.godot` in Godot 4.7.2 and press `F5`, or run from CLI:
  - Primary (`mobile`): `Godot_v4.7.2-stable_win64.exe --path TERAHVI`
  - Compatibility Fallback: `Godot_v4.7.2-stable_win64.exe --path TERAHVI --rendering-method gl_compatibility`
- **Controls:** `WASD` Move | `Shift` Sprint | `Ctrl`/`C` Crouch | `E` Interact/Inspect | `F` Lantern/Light | `V` Camcorder | `N` IR Night Vision | `Mouse Wheel` Cycle Equipment | `Tab` Inventory | `J` House Ledger | `T` Cycle November Time-of-Day | `Esc` Pause.
- **Automated Checks:**
  - `python tests/validate_phase0.py`
  - `Godot_v4.7.2-stable_win64_console.exe --path TERAHVI --scene res://tests/automated/phase1_smoke.tscn`

---

## Current Status

- **Phase 0:** Complete (`phase-0-foundation`).
- **Phase 1 (Core Engine, Menus, Systems & 10-Zone Rawat Kothi Shell):** Complete (`phase-1-kothi-shell`). Ready for **Phase 2** upon instruction.
