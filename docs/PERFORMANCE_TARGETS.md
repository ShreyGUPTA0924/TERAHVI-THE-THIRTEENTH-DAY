# PERFORMANCE_TARGETS.md — Integrated GPU Compatibility & Scalability Charter

> **Non-Negotiable Priority Order:**
> 1. Game launches reliably on ordinary Windows PCs (no dedicated GPU required).
> 2. Stable and playable performance.
> 3. Realistic materials, lighting, and atmosphere.
> 4. Optional cinematic effects.

---

## 1. Primary Rendering Baseline
- **Primary Baseline Renderer:** Godot 4.7.2 **`gl_compatibility` (OpenGL 3.3 / ANGLE)**.
- **Rationale:** Vulkan/Forward+ must never be an exclusive launch requirement because older integrated GPUs (Intel UHD 620-class, older AMD Radeon integrated) frequently lack stable Vulkan 1.3 drivers. Every shader, material, particle, and mirror setup must work cleanly under `gl_compatibility`.

---

## 2. Provisional Hardware Tiers

| Tier | Target Hardware | Resolution & Preset | Target FPS |
| :--- | :--- | :--- | :---: |
| **Minimum (Integrated Baseline)** | **Intel UHD 620-class** or equivalent AMD Radeon integrated, 8 GB RAM, Windows 10/11 64-bit | `1280×720` (720p), **LOW** | **30 FPS** |
| **Recommended Integrated** | **Intel Iris Xe-class** / modern Radeon Vega/RDNA iGPU, 16 GB RAM | `1920×1080` (1080p), **MEDIUM** | **30–60 FPS** *(scene-dependent)* |
| **Higher-End Systems (Optional)** | Dedicated GPU (GTX 1050 Ti / 1650+ or RX 570+), 16 GB RAM | `1080p+`, **HIGH** | **60+ FPS** |

*(All targets are engineering baselines subject to continuous benchmarking on real hardware.)*

---

## 3. Graphics Scalability Presets (`LOW` / `MEDIUM` / `HIGH`)

Every preset must preserve realistic materials, readable lighting, household props, strong atmosphere, and clear first-person presentation—using optimization rather than stripping the world bare.

| Setting | LOW (UHD 620 / Older iGPU) | MEDIUM (Intel Iris Xe Default) | HIGH (Capable / Dedicated GPU) |
| :--- | :--- | :--- | :--- |
| **Render Resolution Scale** | `0.85` (or native 720p `1.0`) | `1.0` (1080p / 720p) | `1.0` (1080p+) |
| **Shadow Quality** | Key directional/flashlight soft off or low-res (`1024`), bulb shadows disabled (rely on baked `LightmapGI`) | Flashlight + 1 key room light shadow (`2048`), soft filter low | Full room + flashlight shadows (`2048–4096`), soft shadows |
| **Texture Quality** | Compressed `S3TC/BPTC`, max `1024×1024` walls/floors, `512×512` props | Max `1024–2048` walls, `512–1024` props | Full `2048` PBR maps + detail normals |
| **Fog & Atmosphere** | Lightweight distance `Fog` (no volumetric pass) | Tuned exponential distance `Fog` + soft mist | High-density layered mist + light shafts/halos |
| **Environmental Particles** | Reduced dust/rain particle count (`<= 35%`) | Standard dust motes & winter drizzle (`70%`) | Full particle density (`100%`) |
| **Post-Processing / Optics** | Vignette + optional barrel warp (`0–1` slider); chromatic aberration/grain reduced or user-toggleable | Restrained barrel distortion, mild vignette, light grain | Full bodycam optical treatment + subtle bloom |
| **Mirror Reflections** | `256×256` `SubViewport` updated on-room entry only (or disabled if mirror is covered) | `512×512` `SubViewport` active only when uncovered & nearby | `768×768` live mirror `SubViewport` |

**Gameplay-Safety Rule:** Disabling expensive effects (grain, chromatic aberration, shadows on secondary bulbs, fog density, particles) must **never** obscure essential clues, text, or navigation.

---

## 4. Mandatory Optimization Techniques
1. **Baked Indirect Lighting (`LightmapGI`):** Primary lighting mood across Rawat Kothi & Devgarh.
2. **Instanced Repeated Props (`MultiMeshInstance3D`):** Plates, chairs, rafters, dry leaves, pebbles.
3. **Occlusion Culling (`OccluderInstance3D`):** Inside thick Kumaoni stone walls.
4. **LODs & Texture/Audio Compression:** `S3TC/BPTC` VRAM compression; `OGG Vorbis` for long ambience/stems; target `3–5 GB` install footprint.
5. **No Mandatory Dedicated-GPU Features:** Never rely on hardware raytracing, Forward+ compute decals, or heavy multi-pass screen-space reflections.

---

## 5. Measured Benchmark Results
See `docs/HARDWARE_COMPATIBILITY_MATRIX.md` and `docs/PHASE_0_COMPLETION_REPORT.md` for live measured metrics from `scenes/benchmarks/graphics_benchmark.tscn` on `Intel(R) Iris(R) Xe Graphics`.
