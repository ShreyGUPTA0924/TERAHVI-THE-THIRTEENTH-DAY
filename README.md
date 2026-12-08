# TERAHVI: THE THIRTEENTH DAY

> *A family can bury a body. It cannot bury a name.*

**TERAHVI** is a first-person bodycam-inspired Indian psychological horror game set in **Devgarh** (Kumaon, Uttarakhand) in **November 2003**. Built in **Godot 4.7.2 Stable** (GDScript) for Windows PC.

---

## Project Structure

- `AGENTS.md` — Permanent non-negotiable rules for camera, canon, architecture, and verification.
- `story/` — Locked narrative documents (`STORY_BIBLE.md`, `MASTER_TIMELINE.md`, `FAMILY_TREE.md`, `MASTER_CLUE_MATRIX.csv`, `OMEN_SYSTEM.md`).
- `docs/` — Technical specifications, system specs, asset register, performance targets, Phase 1 plan, and Phase 0 completion report.
- `systems/` — Modular GDScript game systems (`audio/`, `interaction/`, `journal/`, `dehleez/`, `narrative/`, `state/`).
- `scenes/` & `scripts/` — Playable Godot scenes, player controller, benchmarks (`scenes/benchmarks/camera_poc.tscn`).
- `tools/` — Python + `edge-tts` + `FFmpeg` offline voice & multi-stem audio pipelines.
- `assets/` — Audio samples, multi-stem Nagra PoC audio, textures, models, characters, animations, UI.
- `tests/` — Automated Phase 0+ validation scripts.
- `builds/` — Exported Windows executables (later phases).

---

## Current Status

- **Phase 0 (Foundation, Story Lock, AI Voice/Audio Pipeline & Camera Benchmark):** In progress / concluding.
- **Next:** Phase 1 — Core Engine, Accessibility Menu, and Rawat Kothi Vertical Geometry (`docs/PHASE_1_IMPLEMENTATION_PLAN.md`).
