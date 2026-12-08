# HARDWARE_COMPATIBILITY_MATRIX.md — Supported & Unsupported Configurations

> **Policy:** Only mark configurations as **Verified** after direct testing. All untested tiers remain **Provisional Target** until benchmarked on physical hardware.

---

## 1. Compatibility Matrix

| Hardware / Configuration | GPU Class / API | Target Mode | Expected / Measured Status | Notes & Fallbacks |
| :--- | :--- | :--- | :--- | :--- |
| **Intel Iris Xe Graphics** *(Dev Machine, 16 GB RAM)* | Integrated GPU, Vulkan 1.3 (`mobile` primary) & OpenGL 3.3 (`gl_compatibility` fallback) | `720p LOW` / `1080p MEDIUM` | **Verified on Isolated Prototypes Only (Not Full Game)** | Measured prototype results recorded in `PHASE_0_COMPLETION_REPORT.md` & `PRE_PHASE_1_AUDIT.md`. Recommended integrated graphics target. |
| **Intel UHD 620 / 630** *(8 GB RAM)* | Integrated GPU, `gl_compatibility` fallback (OpenGL 3.3) / Vulkan where supported | `720p LOW` (target 30 FPS) | **Provisional Minimum Development Target (Untested on physical UHD 620)** | Relies on Compatibility fallback, baked `LightmapGI`, `0.85` scale, single shadow caster, and low-res mirror `SubViewport`. |
| **AMD Radeon Vega 3 / Vega 8 / RDNA2+ iGPU** *(8–16 GB RAM)* | Integrated GPU, OpenGL 3.3 (`gl_compatibility`) | `720p LOW` – `1080p MEDIUM` | **Provisional Supported Target (Untested)** | Uses standard `gl_compatibility` OpenGL path; avoid vendor-specific extensions. |
| **Older Intel HD 4000 / 520 / Pre-620 iGPUs** *(8 GB RAM)* | Legacy OpenGL 3.3 | `720p LOW` (`0.75` scale, minimal shadows) | **Best-Effort Compatibility** | Driver stability varies; allow disabling mirror `SubViewport` & post-processing cleanly. |
| **Dedicated GPUs (GTX 1050 Ti / 1650 / RTX / RX 570+)** | Dedicated GPU | `1080p+ HIGH` (60+ FPS) | **Provisional Higher-End Target (Untested)** | Optional; never required to run or finish the game. |

---

## 2. Explicitly Unsupported Configurations

| Configuration | Reason Unsupported |
| :--- | :--- |
| **32-bit Windows OS** | Godot 4.7.2 Windows build targets 64-bit (`win64`) and requires 64-bit address space for 3–5 GB assets/audio streaming. |
| **Windows 7 / Legacy GPUs without OpenGL 3.3** | Godot 4 `gl_compatibility` requires OpenGL 3.3 / ANGLE compatibility; older OpenGL 2.1/3.0 drivers fail to initialize shaders. |
| **Systems with `< 8 GB` System RAM (e.g., 4 GB RAM)** | Integrated GPUs share system RAM as VRAM; 4 GB leaves insufficient headroom for Windows + 3D scenes + audio stems, risking paging stutters or OOM crashes. |
| **Mobile / Browser WebGL Builds** | Out of scope; target is native Windows 64-bit PC only. |
