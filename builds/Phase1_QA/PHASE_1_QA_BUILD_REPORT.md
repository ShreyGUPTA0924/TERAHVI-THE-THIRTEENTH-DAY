# PHASE_1_QA_BUILD_REPORT.md — Standalone Windows QA Readiness Report

> **Branch:** `phase-1-qa-review` (branched from `phase-1-kothi-shell` commit `8fd8c24`)
> **Engine:** Godot `4.7.2.stable.official` (Windows x64)

---

## 1. Build & Export Verification
- **Standalone Export Status:** Exported directly via `Godot_v4.7.2-stable_win64_console.exe --headless --export-release "Windows Desktop"` using `export_presets.cfg`.
- **Included Resources:** `include_filter="*.csv,*.json,*.md,*.gdshader"` ensures `story/MASTER_CLUE_MATRIX.csv`, `assets/audio/nagra_poc/waveform_peaks.json`, `assets/audio/voice_samples/voice_manifest.json`, shaders, textures, `.ogg` ambiences, and `.wav` SFX pack into `TERAHVI_Phase1_QA.pck`.
- **Automated Smoke & QA Suites:** Verified both inside the Godot project (`phase1_smoke.tscn` + `phase1_qa_audit.tscn` under `mobile` and `gl_compatibility`, exit code `0`) and directly against the standalone exported `TERAHVI_Phase1_QA.exe` (`--quit-after 3` Main Menu + autoload boot returned `ExitCode 0` with zero errors under both `mobile` and `--rendering-method gl_compatibility`).

---

## 2. What Was Verified Programmatically vs. What Requires Human Visual Inspection

### Verified Programmatically (Direct Automated Observation)
- **Strict First-Person:** Confirmed only 2 `Camera3D` nodes exist in `rawat_kothi.tscn` (player FPS camera + mirror `SubViewport` reflection camera); full body rig (`Torso`, `LeftFoot`, `RightHand`, etc.) present.
- **All 10 Zones & Navigation Fixes:** Confirmed 10 `Area3D` zone triggers (`Entrance & Dehleez` through `Storeroom & Sealed Wall`). During QA code audit, spotted and fixed:
  1. A `0.4m` upper floor slab gap at the top of the staircase landing (`X = 1.4..1.8`).
  2. North balcony railing slightly crossing the stairwell mouth (`Z = -1.82`).
  3. Potential grazing-angle Z-fighting offsets on the *Aipan* floor mat (`Y = 0.015 -> 0.018`), entrance porch (`Y = 0.0 -> -0.04`), and corridor mirror frame/cloth (`Z = -5.44 -> -5.43`).
  4. Added a real interactive sliding wooden desk drawer (`StudyDeskDrawer`, `kothi_drawer.gd`) in Devendra's Study.
- **Subtle Clue Interaction:** Verified `ReticleDot` (`2 px` default, `4 px` hover), zero emissive materials across all builder meshes (`emissive_count == 0`), and `Old Brass Key` pickup -> `InventorySystem`.
- **Audio & 4-Stem Sync:** Verified all 9 audio buses (`Master`, `Music`, `Environment`, `Dialogue`, `Effects`, `Stem_*`), 4-stem Nagra synchronization (`spread < 0.08s`), and presence of stone/wood footsteps + room ambiences.
- **Save/Load & Settings Persistence:** Verified `Low/Medium/High` preset persistence, `Dehleez` choice persistence, `GameState` save/load round-trip, and safe `false` rejection of corrupted JSON saves (switched to silent `JSON.new().parse()`).

### Requires Owner's Personal Visual & Gameplay Inspection (Honest Boundary)
Because AI cannot sit at the monitor and inspect live 3D frames, mouse feel, or acoustic mood subjectively, the following items in `QA_TEST_CHECKLIST.md` remain for your hands-on review:
- Subjective mouse-look feel, stair climbing smoothness, and doorway collision comfort.
- Visual aesthetics of procedural PBR textures (stone, plaster, wood, slate), UV tiling, lighting mood across `MORNING`..`NIGHT` (`T` key), and shadow softness.
- Visual inspection of mirror reflection framing/cloth draping and subtle hover sheen readability.
- Real-world headphone listening across rooms and Nagra stem clarity.

---

## 3. Known Limitations & Outstanding Items (Expected for Phase 1 Scope)
1. **Placeholder Geometry Quality:** Furniture (chairs, CRT TV, pressure cooker, utensils, beds, trunks) currently uses clean architectural primitive meshes with PBR/solid materials rather than sculpted Blender `.glb` props (`ASSET_REGISTER.csv`).
2. **NPCs & Full Story Events Absent:** Per Section 22 scope rules, Dadi/Kaka/Meera/Chotu/Panditji 3D characters and Day 1–13 scripted horror sequences are intentionally deferred to Phase 2–5.
3. **Time-of-Day Shortcut (`T` Key):** A debug/QA key (`T`) cycles `MORNING -> NIGHT` manually for lighting inspection; this will be replaced by narrative time progression in Phase 2.
4. **Provisional AI Voice Samples:** `edge-tts` samples live in `assets/audio/voice_samples/` and will be wired to NPCs in Phase 2 (`NagraAnalyzerUI` already plays the Phase 0 4-stem prototype).
5. **Hardware Coverage:** Tested on `Intel(R) Iris(R) Xe Graphics` (16 GB RAM); physical **Intel UHD 620** and **AMD Radeon** iGPUs remain untested provisional targets.
6. **Sub-Menu Key Remapping:** Keyboard remapping persists in `user://settings.cfg`, while `Mouse Wheel` equipment cycling is fixed to wheel events.
