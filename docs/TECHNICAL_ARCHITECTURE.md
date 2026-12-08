# TECHNICAL_ARCHITECTURE.md — Godot 4.7.2 Systems & Module Design

## 1. Engine & Toolchain
- **Engine:** Godot `4.7.2.stable.official` (Windows 64-bit, GDScript).
- **Audio Preprocessing:** Python `3.12` + `edge-tts` + `FFmpeg 9.1` + `NumPy`.
- **Testing & QA:** Automated Python static/structure validator (`tests/validate_phase0.py`) + Godot headless script/scene validation + FPS benchmark scene.

## 2. Autoload & Subsystem Layout

| Layer | Path | Responsibility |
| :--- | :--- | :--- |
| **State Singleton** | `systems/state/` | `GameState`: Day (`1..13`), time block, flags, clues, save/load (`user://`). |
| **Narrative Director** | `systems/narrative/` | Chapter triggers, dialogue lines, subtitle queue, ending evaluator. |
| **Dehleez Controller** | `systems/dehleez/` | Midnight threshold triggers, `Aarav` / `Silent` / `Dev` states, pre-emptive Day 10 call. |
| **House Ledger** | `systems/journal/` | Diary UI, dynamic map labels, silent text mutation rules, photo inspection. |
| **Nagra Audio System** | `systems/audio/` | 4-bus stem sync, EQ/notch filters, scrubbing, waveform peaks, splice puzzle. |
| **Interaction Framework** | `systems/interaction/` | `Interactable` base class, subtle reticle/minimal prompt hover, doors, drawers, *Aipan* painting, plaster sealing, inventory/evidence pickup, handheld recorder & camcorder toggles. |
| **UI & Persistence** | `systems/ui/` | Main Menu, Pause Menu, Save/Load slot selector, Settings & Accessibility panel, soft objectives & directional subtitles. |
| **Spatial Audio** | `systems/audio/` | 3D directional household/voice emitters (`AudioStreamPlayer3D`) + subtitle bridge. |
| **Player & Optics** | `scripts/player/` | `CharacterBody3D` movement, full body rig, mirror `SubViewport` sync, `bodycam_optics.gdshader`. |

## 3. Signal-Driven Decoupling
- Interactables and world triggers emit typed signals (`clue_discovered(clue_id)`, `mirror_gaze_updated(seconds)`, `threshold_crossed(choice)`).
- UI layers (`HouseLedgerUI`, `NagraUI`, `SubtitleOverlay`, `DehleezPrompt`) listen to `GameState` without embedding story logic inside 3D prop scripts.

## 4. Renderer Policy (`Mobile` Primary + Verified `Compatibility` Fallback)
- **Primary Renderer:** **`mobile` (Forward Mobile)** is preserved as the primary renderer in `project.godot`, supported by verified isolated prototype benchmarks on Intel Iris Xe (`119.27 FPS` avg, `79.33 FPS` min, `0` errors).
- **Compatibility Fallback:** **`gl_compatibility` (OpenGL 3.3 / ANGLE)** is enabled via `rendering/rendering_device/fallback_to_opengl3=true` and `--rendering-method gl_compatibility`, and verified error-free on integrated graphics (`116.75 FPS` at 720p Low, `113.66 FPS` at 1080p Medium) so older Intel UHD 620 / non-Vulkan integrated GPUs run reliably.
- **Scalability Layer:** `LOW`, `MEDIUM`, and `HIGH` presets dynamically scale resolution factor, shadow casters, particle emission counts, mirror `SubViewport` sizing, and screen-space optics passes without altering gameplay readability.
