# PRE_PHASE_1_AUDIT.md — Final Pre-Phase 1 Continuity & Technical Audit

> **Status:** **READY FOR PHASE 1 (STOPPED BEFORE STARTING PHASE 1)**
> **Audit Scope:** Existing Phase 0 story files, technical/camera/performance specs, `project.godot`, and renderer validation on `Intel(R) Iris(R) Xe Graphics`.

---

## 1. Narrative Continuity Audit & Patches Applied

### Critical Issue Caught & Patched: 1994 Knowledge vs. Day 12 Reveal
- **Original Contradiction:** Earlier drafts of `STORY_BIBLE.md`, `MASTER_TIMELINE.md`, `FAMILY_TREE.md`, and `CLUE_003` implied that at age 18 in `1994`, the protagonist confronted Devendra over contradictory identity/birth records—and on Day 1 rewinds played *"I thought you were Aarav."* If he already knew he was not Devendra's biological son in 1994, the Day 12 reveal would lose dramatic impact.
- **Patched Resolution:**
  - **1994 Knowledge:** At 18, while assembling college admission paperwork, the boy spotted redacted 1986 relief files and Devendra's secretive mirror avoidance. He fought with Devendra over family secrecy and coldness (*"Aapne mujhe kabhi apna beta maana hi nahi"*—meant figuratively in anger) and left for Delhi **still believing he was Aarav Rawat**.
  - **Day 1 Tape (`CLUE_003`):** Adjusted so the clipped 1994 snag on Day 1 stays eerie without spoiling the swap (*"You were never supposed to know what happened that night"* / *"Don't let them count thirteen"*).
  - **Day 12 Impact:** When Mahendra finally calls him **"Dev"** and the unclipped 1994 tape + birth certificates are uncovered, Devendra's 1994 line (*"Maine tujhe apne bete ki tarah pala"*) lands literally for the first time.

### Remaining Narrative Verification (All Confirmed Consistent)
- **Devendra's Final Confession:** Confirmed recorded on the night of `15 Nov 2003` shortly **before** his fatal cardiac arrest while trying to call Mahendra.
- **Three `14TH DAY` Master Reel Origins:** (1) `1986` 14th-day boy confession (*"Maine darwaza band kar diya tha"*), (2) `1994` teenager confrontation captured on the study Nagra desk, (3) `2003` Devendra pre-cardiac-arrest confession spliced onto the end.
- **1986 Registry & Bodies:** Consistent (`12` named adult bodies recovered + `1` missing 10-year-old child `AARAV RAWAT` = `13` total entries).
- **Funeral Arrival & Cremation Timing:** Arrives by mountain bus; Kaka stalls at pickup and stops for a black cat so an elder relative lights the open pyre under sunset *muhurat* pressure on Kaka's prior phone instruction.

---

## 2. Graphics Renderer & Integrated GPU Decisions

- **Primary Renderer (`mobile` Preserved):** Preserved `renderer/rendering_method="mobile"` in `project.godot`, supported by verified isolated prototype benchmarks on `Intel(R) Iris(R) Xe Graphics` (`119.27 FPS` avg / `79.33 FPS` min / `0` errors at `1080p MEDIUM` in `graphics_benchmark.tscn`).
- **Compatibility Fallback (`gl_compatibility` Enabled & Tested):** Set `renderer/rendering_method.mobile="gl_compatibility"` and `rendering/rendering_device/fallback_to_opengl3=true` in `project.godot`, and verified `--rendering-method gl_compatibility` runs error-free (`116.75 FPS` at `720p LOW`, `113.66 FPS` at `1080p MEDIUM`, `106.46 FPS` at `1080p HIGH`).
- **Hardware Targets & Presets:**
  - **Provisional Minimum Target:** Intel UHD 620-class integrated GPU, 8 GB RAM (`1280×720 LOW`, target 30 FPS — *untested on physical UHD 620; do not claim guaranteed support until measured*).
  - **Recommended Integrated Target:** Intel Iris Xe-class, 16 GB RAM (`1920×1080 MEDIUM`, target 30–60 FPS).
  - **Presets (`LOW` / `MEDIUM` / `HIGH`):** Documented in `docs/PERFORMANCE_TARGETS.md` and `docs/HARDWARE_COMPATIBILITY_MATRIX.md`.

---

## 3. First-Person Conventions & Subtle Clue Interaction Style

Updated `AGENTS.md`, `docs/BODYCAM_CAMERA_SPEC.md`, `docs/TECHNICAL_ARCHITECTURE.md`, and `docs/PHASE_1_IMPLEMENTATION_PLAN.md` to explicitly lock:
- **100% First-Person Bodycam Perspective:** Complete body rig (hands, arms, torso, legs, footwear, grounded shadows, mirror reflections), walk/sprint/crouch/mouse-look, zero third-person cutscenes.
- **Core Game Conventions:** Inventory & evidence collection, *House Ledger* journal & soft objectives, Manual + Autosave Load slots, Main Menu & Pause Menu, Settings & Accessibility, Directional 3D Audio (`AudioStreamPlayer3D`) + subtitles, and both the **handheld Nagra/cassette field recorder** and **2003 MiniDV camcorder**.
- **Subtle Clue Interaction Style:** Tiny `2–3 px` reticle dot, minimal single-line prompt (`[E]`), very slight hover indication only, **no** permanent object outlines, **no** bright yellow or glowing clue markers, and natural environmental discovery.

---

## 4. Performance Validation Policy & Prototype Disclaimer

- **Prototype Disclaimer:** The Phase 0 `~116–119 FPS` results (`camera_poc.tscn` and `graphics_benchmark.tscn`) are **isolated prototype benchmarks only—NOT full-game performance predictions**.
- **Phase 1 Representative Benchmark Scenes Defined:**
  1. `Rawat Kothi Ground Floor & Aangan` (furnished rooms, courtyard mist, baked `LightmapGI`, dynamic bulbs, doors, covered mirror).
  2. `Devgarh Approach & Winter Fog Test` (exterior stone street, mist, drizzle particles, occlusion culling).
- **Required Phase 1 Metrics:** Average FPS, **1% low FPS**, frame times (avg/p95/max ms), RAM usage, rendering errors, and dual verification under **both `mobile` (Primary) and `gl_compatibility` (Compatibility Fallback)**.

---

## 5. Unresolved Items Carried Into Phase 1+

1. **`[CONSULTATION REQUIRED]`** Exact Kumaoni *Terahvi* day counting (`16–28` vs `16–29 Nov`), domestic *shok* mirror customs, and dialect review.
2. Provisional `edge-tts` audio must be replaced/licensed before commercial release.
3. Physical Intel UHD 620 and AMD Radeon integrated GPU testing remains pending (unverified outside the dev Intel Iris Xe machine).
4. Manual user gameplay/visual inspection remains deferred until full development completion per `PROJECT_RULES.md`.

---

## 6. Final Verdict
All narrative, technical, interaction, and compatibility audits pass. **TERAHVI is ready to begin Phase 1 upon explicit instruction.**
