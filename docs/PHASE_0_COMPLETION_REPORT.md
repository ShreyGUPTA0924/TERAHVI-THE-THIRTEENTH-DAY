# PHASE_0_COMPLETION_REPORT.md — TERAHVI: THE THIRTEENTH DAY

> **Status:** **PHASE 0 COMPLETE (STOPPED BEFORE PHASE 1 AS INSTRUCTED)**
> **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` | **Branch:** `phase-0-foundation`
> **Target Hardware Verified:** Windows 64-bit, 16 GB RAM, `Intel(R) Iris(R) Xe Graphics`

---

## 1. Summary of Completed Deliverables

All **20 required files**, provisional AI voice samples, 4-stem Nagra audio proof-of-concept, isolated bodycam camera benchmark scene, validation script, and Git history exist inside `TERAHVI/`:

- **Root:** `AGENTS.md`, `README.md`, `project.godot`, `default_bus_layout.tres`, `.gitignore`
- **Story (`story/`):** `STORY_BIBLE.md`, `MASTER_TIMELINE.md`, `FAMILY_TREE.md`, `MASTER_CLUE_MATRIX.csv` (22 chronologically mapped clues + 13 landslide names), `OMEN_SYSTEM.md`
- **Specs (`docs/`):** `GAME_STATE_SPEC.md`, `DEHLEEZ_SYSTEM_SPEC.md`, `AIPAN_SYSTEM_SPEC.md`, `NAGRA_AUDIO_SYSTEM_SPEC.md`, `BEHAVIOURAL_HORROR_SPEC.md`, `BODYCAM_CAMERA_SPEC.md`, `AUDIO_PIPELINE.md`, `VOICE_TEST_GUIDE.md`, `ASSET_REGISTER.csv`, `TECHNICAL_ARCHITECTURE.md`, `PERFORMANCE_TARGETS.md`, `PROJECT_RULES.md`, `PHASE_1_IMPLEMENTATION_PLAN.md`, `PHASE_0_COMPLETION_REPORT.md`
- **Audio & Voice Pipelines:**
  - `tools/voice_pipeline/generate_voice_samples.py` -> 11 normalized `44.1kHz 16-bit WAV` samples + `assets/audio/voice_samples/voice_manifest.json`
  - `tools/audio_pipeline/build_nagra_poc.py` -> 4 frame-synced stems (`441,000` frames / `10.0s` each) + `nagra_poc_combined_preview.wav` + `waveform_peaks.json` in `assets/audio/nagra_poc/`
- **Camera PoC, Benchmark & Validation:**
  - `scenes/benchmarks/camera_poc.tscn`, `scenes/benchmarks/graphics_benchmark.tscn`, `scripts/player/player_bodycam.gd`, `bodycam_optics.gdshader`, `camcorder_overlay.gdshader`, `mirror_reflection.gd`, `interactable_door.gd`, `inspectable_prop.gd`, `camera_poc_controller.gd`, `graphics_benchmark_controller.gd`
  - `docs/HARDWARE_COMPATIBILITY_MATRIX.md`
  - `tests/validate_phase0.py`

---

## 2. Final Narrative Continuity Decisions & Family/Timeline Audit

- **Timeline Locked:** `1986` Landslide (boys age 10) -> `1994` Identity Confrontation & Departure (age 18) -> `2003` Return for Funeral & *Terahvi* (age 27).
- **Biological Lineage Locked:** Devendra & Nirmala (†~1979) = parents of **Aarav** (missing/died 1986). Mahendra (*Kaka*, 51) & Sushila (†early 1986) = biological parents of **Dev** (protagonist, raised as Aarav). Savitri Devi (*Dadi*, 76) = matriarch.
- **Day 1 Funeral & Arrival:** Dev arrives by mountain bus; Kaka stalls along the road (black cat stop) so the open pyre is lit before arrival under sunset *muhurat* pressure.
- **14TH DAY Master Reel:** Unified physical Nagra reel with 3 historical splices (**1986** child confession -> **1994** argument -> **2003** Devendra cardiac-arrest confession).
- **Table Counts:** Day 8 = **6 plates** (5 living/expected + 1 child plate); Day 12 = **13 chairs** (12 recovered landslide victims + 1 empty seat).
- **Cultural Distinctions:** Authentic Kumaoni *Aipan* and mourning customs remain respectful; Rawat-specific mechanics (extra straight *rekha*, *Dehleez* midnight rule, private second remembrance) are strictly isolated as fictional family acts.

---

## 3. Voice & Audio Pipeline Results

- **`edge-tts 7.4.2` + `FFmpeg 9.1`:** Successfully generated 11 normalized (`-16` to `-18 LUFS`) WAV samples covering Aarav/Dev (code-switching), Dadi, Kaka, Panditji, Meera, Chotu, Kamla, Devendra (Nagra flutter), 1986 child whisper, 1986 crying confession, and 300–3000Hz rotary phone audio.
- **4-Stem Nagra PoC:** Verified exact synchronization across all 4 stems (`44100 Hz`, mono, `441,000` samples = `10.00s` each) + precomputed 200-bucket oscilloscope envelope (`waveform_peaks.json`).

---

## 4. Graphics Benchmark & Renderer Recommendation (Intel Iris Xe)

Measured directly via Godot `4.7.2.stable.official` on `Intel(R) Iris(R) Xe Graphics` (`17098.7 MB` available RAM reported by OS) across both the initial `camera_poc.tscn` and the full multi-material/shadow/fog/window/particle `graphics_benchmark.tscn`:

### A. Initial Bodycam PoC (`camera_poc.tscn`, 1280×720, 3.0s)
| Renderer Backend | Frames / Time | Avg FPS | Avg Frame Time | Errors |
| :--- | :---: | :---: | :---: | :---: |
| **`gl_compatibility`** (OpenGL 3.3) | 350 / 3.005s | **116.47 FPS** | **8.33 ms** | **0** |
| **`mobile`** (Vulkan 1.3) | 351 / 3.005s | **116.82 FPS** | **8.30 ms** | **0** *(after mirror layer isolation)* |

### B. Full Graphics Benchmark (`graphics_benchmark.tscn`, 4.5s traversal)
Includes furnished dining room, 7 PBR/glass/cloth materials, 5 light sources, shadowed corridor pillars, transparent windows, fog, indoor dust + outdoor drizzle `CPUParticles3D`, live `SubViewport` mirror, and 15+ nearby props:

| Renderer & Preset | Load Time | Avg FPS | Min FPS | Avg / P95 / Max ms | Draw Calls / Prims | Static RAM | Godot VRAM |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **`gl_compatibility` — 720p LOW** (`0.85` scale) | `3.13 ms` | **116.75 FPS** | **64.74 FPS** | `8.56 / 9.72 / 15.45 ms` | `64` / `7,612` | `37.39 MB` | `58.32 MB` |
| **`gl_compatibility` — 1080p MEDIUM** | `3.19 ms` | **113.66 FPS** | **61.79 FPS** | `8.80 / 11.11 / 16.19 ms` | `307` / `41,500` | `37.65 MB` | `67.36 MB` |
| **`gl_compatibility` — 1080p HIGH** | `2.93 ms` | **106.46 FPS** | **60.60 FPS** | `9.39 / 10.42 / 16.50 ms` | `488` / `65,630` | `38.09 MB` | `71.90 MB` |
| **`mobile` (Vulkan) — 1080p MEDIUM** | `10.91 ms` | **119.27 FPS** | **79.33 FPS** | `8.38 / 10.42 / 12.61 ms` | `60` / `41,582` | `45.87 MB` | `173.65 MB` |

- **Critical Findings:**
  1. `gl_compatibility` used **~61% less Godot-reported VRAM** (`67.36 MB` vs `173.65 MB`) and loaded faster (`3.19 ms` vs `10.91 ms`) than `mobile` at `1080p MEDIUM` while exceeding 110 FPS average.
  2. Reducing real-time shadow casters in `LOW` dropped draw calls from `488` (`HIGH`) to `64` (**87% reduction**), giving strong headroom for Intel UHD 620-class minimum hardware.
  3. Isolating `MirrorMesh` to visual layer 3 (`layers = 4`) and excluding it from `MirrorCamera3D.cull_mask` (`1048571`) prevents recursive framebuffer attachment errors across backends.
- **Locked Renderer Recommendation:** Lock **`gl_compatibility` (OpenGL 3.3 / ANGLE)** in `project.godot` as the primary compatibility baseline so ordinary Windows PCs with Intel UHD, Intel Iris Xe, and AMD integrated graphics launch reliably without requiring Vulkan 1.3. See `docs/HARDWARE_COMPATIBILITY_MATRIX.md`.

---

## 5. Intel Iris Xe Performance Considerations

1. Reserve `SubViewport` live mirror rendering strictly for uncovered/partially-uncovered mirrors inside the active room (`render_target_update_mode` disabled when covered or distant).
2. Use `LightmapGI` baked indirect lighting + max 1–2 shadow-casting `OmniLight3D`s per room.
3. Cap environment PBR textures at `1024×1024` (Low) / `2048×2048` (Medium) with `S3TC`/`BPTC` compression.

---

## 6. Unresolved Issues & Consultation Items

1. **`[CONSULTATION REQUIRED]` Ritual & Dialect Verification:** Confirm exact inclusive *Terahvi* day counting (`16–28 Nov` vs `16–29 Nov`), Kumaoni domestic *shok* mirror practices, and dialect accuracy with a knowledgeable Kumaoni consultant.
2. **Commercial Voice Replacement:** Current `edge-tts` clips are strictly temporary development placeholders.
3. **Interactive Visual Inspection Pending:** Per Section 13 policy, manual playtesting (mouse-look feel, mirror reflection visual polish, Hindi pronunciation nuance) is deferred until full development is complete.

---

## 7. Next Step

Phase 0 is complete. Proceed to **Phase 1** (`docs/PHASE_1_IMPLEMENTATION_PLAN.md`) only upon user instruction.
