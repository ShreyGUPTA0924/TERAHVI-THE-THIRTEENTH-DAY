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
- **Camera PoC & Validation:**
  - `scenes/benchmarks/camera_poc.tscn`, `scripts/player/player_bodycam.gd`, `bodycam_optics.gdshader`, `camcorder_overlay.gdshader`, `mirror_reflection.gd`, `interactable_door.gd`, `inspectable_prop.gd`, `camera_poc_controller.gd`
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

## 4. Camera Benchmark & Renderer Recommendation (Intel Iris Xe)

Measured directly via Godot `4.7.2.stable.official` on `Intel(R) Iris(R) Xe Graphics` (`1280×720`, automated 3.0s traversal through `camera_poc.tscn` including `SubViewport` mirror reflection, shadow-casting lights, and screen-space optics shader):

| Renderer Backend | Driver / API Reported | Frames / Time | Measured Avg FPS | Avg Frame Time | Errors |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **`gl_compatibility`** | OpenGL API 3.3.0 | 350 / 3.005s | **116.47 FPS** | **8.33 ms** | **0** |
| **`mobile`** | Vulkan 1.3.205 (Forward Mobile) | 351 / 3.005s | **116.82 FPS** | **8.30 ms** | **0** *(after layer fix)* |

- **Critical Benchmark Finding:** During initial `mobile` testing, `MirrorCamera3D` shared visual layer visibility with `MirrorMesh`, causing a Vulkan framebuffer-attachment feedback error every frame (`Attempted to use the same texture in framebuffer attachment and a uniform`). Isolating `MirrorMesh` to Layer 3 (`layers = 4`) and excluding it from `MirrorCamera3D.cull_mask` (`1048571`) eliminated the error completely.
- **Renderer Recommendation:** Adopt **`Forward Mobile` (`mobile`)** for Phase 1+ development because it provides cleaner PBR speculars, `LightmapGI` support, and sharper shadows for wet Kumaoni stone on **Intel Iris Xe** and GTX 1050 Ti-class GPUs—while keeping shader syntax (`bodycam_optics.gdshader`) compatible with **`Compatibility` (`gl_compatibility`)** as a fallback preset for older non-Vulkan laptops.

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
