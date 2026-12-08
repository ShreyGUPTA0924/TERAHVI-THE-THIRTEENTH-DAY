# PERFORMANCE_TARGETS.md — Intel Iris Xe & Low-End PC Optimization Charter

## 1. Hardware Targets (Provisional Measurement Baselines)

| Tier | CPU / GPU / RAM | Resolution & Preset | FPS Target |
| :--- | :--- | :--- | :---: |
| **Minimum (Primary Baseline)** | 11th+ Gen i5 / **Intel Iris Xe Integrated** / 8 GB RAM (16 GB on dev PC) | `1280×720` (720p) Low | **>= 30 FPS** |
| **Recommended** | Mid-range Quad/Hexa-core / **GTX 1050 Ti – GTX 1650** / 16 GB RAM | `1920×1080` (1080p) Medium | **>= 60 FPS** |

## 2. Target Package Footprint
- **Target Installation Size:** **~3 – 5 GB** (provisional budget: ~1.5 GB compressed textures/materials, ~0.8 GB OGG/WAV audio & multi-stem reels, ~0.7–1.5 GB 3D meshes/characters/animations, ~0.2 GB engine & scripts).

## 3. Mandatory Optimization Practices
1. **Baked Indirect Lighting (`LightmapGI`):** Pre-bake Rawat Kothi and exterior village lightmaps for crisp bounce lighting at near-zero runtime GPU cost; reserve real-time shadow-casting lights strictly for the player's kerosene lantern/camcorder IR and 1–2 key flickering bulbs per room.
2. **Texture Compression & Resolution Caps:** Use VRAM-compressed **VRAM Compressed (`BPTC`/`S3TC`)** textures; cap walls/floors at `1024×1024` (Low) / `2048×2048` (Medium), and small props at `512×512`.
3. **Occlusion Culling & Room Streaming:** Author `OccluderInstance3D` meshes inside thick stone Rawat Kothi walls and stream Devgarh exterior vs interior sub-scenes cleanly to keep active draw calls `< 600` on Iris Xe.
4. **LODs & Controlled Particles:** Enforce LOD0–LOD2 on exterior deodar trees and furniture; use lightweight billboard/GPU rain sheets rather than thousands of alpha-overdraw particles.
5. **Mirror Budget:** Activate mirror `SubViewport` rendering **only** when the player is inside the mirror's room/FOV cone and the cloth covering is partially/fully open; cap mirror `SubViewport` at `512×512` (Low) or `768×768` (Medium) with halved update rate if distant.
6. **Shader Discipline:** Keep `bodycam_optics.gdshader` to a single fast fullscreen pass (no heavy multi-tap Gaussian blur or costly raymarching).
