# AGENTS.md — Permanent Project Rules for TERAHVI: THE THIRTEENTH DAY

> **Scope:** Applies to every developer, AI coding agent, designer, and script operating inside `TERAHVI/`. Read before modifying any file.

---

## 1. Non-Negotiable Camera & Perspective Constraints
1. **100% First-Person Bodycam-Inspired Perspective:** Every playable moment, intro, transition, and ending must remain strictly inside the protagonist's physical first-person POV.
2. **Zero Third-Person Cutscenes:** Never spawn an external cinematic camera, third-person follow cam, crane shot, or detached floating camera.
3. **Full Physical Body Presence:** The player must have a complete body rig (hands, arms, sleeves, torso, legs, footwear), cast grounded shadows, and display synchronized reflections in mirrors/glass.
4. **Restrained Camera Optics:** Keep barrel distortion, subtle chromatic aberration, vignette, exposure adaptation, and film grain comfortable for multi-hour play. Expose all comfort toggles in accessibility settings.
5. **Camcorder Separation:** The bodycam lens look is a visual framing treatment for 2003 realism—not a literal bodycam device. The protagonist's handheld **2003 Camcorder** is an explicit equippable item with its own viewfinder overlay and optional night vision.

## 2. Story Canon & Cultural Integrity Locks
6. **Preserve Established Canon:** Follow `story/STORY_BIBLE.md`, `story/MASTER_TIMELINE.md`, and `story/FAMILY_TREE.md`. Never silently alter character ages, relationships, or dates (`1986` landslide, `1994` departure, `2003` return).
7. **The Core Truth Is Fixed:** The protagonist is biologically **Dev Rawat** (Mahendra & Sushila's son); **Aarav Rawat** (Devendra's son) died in the 1986 landslide. Do not invent competing identity twists.
8. **Respectful Cultural Boundaries:** Never portray authentic Kumaoni *Aipan* or Hindu rites as dark magic. Clearly isolate the Rawat family's fictional additions (extra *Aipan* straight *rekha*, *Dehleez* midnight name rule, private second remembrance). Do not present regional folk beliefs as universal Indian dogma.
9. **Restrained Domestic Horror:** No cheap jump-scare loops, no endless "turn around and nobody is there" gags, no walls smeared with horror slogans.

## 3. Engineering, Audio & Asset Discipline
10. **Modular GDScript:** Separate gameplay logic (`scripts/`, `systems/`) from audio/visual assets (`assets/`). Communicate across systems via typed signals and a central `GameState` autoload.
11. **Four-Stem Audio Architecture:** Investigative Nagra tapes must rely on offline-authored 4-stem mixes (environment, electrical hum, voices, room movement) controlled by Godot audio buses—never fake arbitrary AI stem separation at runtime.
12. **Privacy-Respecting Behavioural Tracking:** Only track deterministic, local in-game player interactions (mirror time, door hesitation, photo revisits, pace). Never collect external files, mic input without explicit gameplay prompt, or system telemetry.
13. **Asset Licence Compliance:** Record every texture, model, font, and audio clip in `docs/ASSET_REGISTER.csv`. Use CC0 or explicitly cleared commercial licences only. Never clone real actors' voices.
14. **Lower-End PC First (Intel Iris Xe Target):** Target 30+ FPS at 720p Low on integrated GPUs and 60 FPS at 1080p Medium on GTX 1050 Ti-class GPUs, keeping install footprint around 3–5 GB.
15. **Verification & Git Integrity:** Keep meaningful commits on feature/phase branches. Never claim a file, scene, shader, voice clip, or test passes without running and observing actual verification output.
