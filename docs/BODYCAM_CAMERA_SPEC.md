# BODYCAM_CAMERA_SPEC.md — First-Person Bodycam Perspective & Rig Architecture

> **Governing Rule:** 100% first-person perspective across the entire game. No third-person cameras or conventional cinematic cutaways.

---

## 1. Camera Rig Hierarchy (`scenes/player/player_bodycam.tscn`)

```text
Player (CharacterBody3D, height 1.72m standing / 1.05m crouched)
 ├── CollisionShape3D (CapsuleShape3D, r=0.32m, h=1.70m)
 ├── BodyMeshRoot (Full first-person body rig, casts shadows via ShadowOnly/Main pass)
 │    ├── Torso & Kurta/Sweater Mesh (visible when looking down)
 │    ├── Legs & Footwear Mesh (synchronized walk/crouch cycle)
 │    └── Arms/Hands Rig (reaches for doors, switches, camcorder, Nagra deck)
 ├── HeadPivot (y = 1.54m standing, slight bodycam lower-chest/chin feel ~1.48m–1.54m)
 │    ├── CameraOffset (inertia, subtle breathing sway, footstep vertical bob)
 │    │    └── Camera3D (FOV 84° default, near=0.05m, adjustable 75°–95°)
 │    ├── BodycamOpticsLayer (CanvasLayer / ColorRect Screen Shader)
 │    ├── CamcorderViewfinderLayer (toggled when handheld 2003 Camcorder is raised)
 │    └── HandheldLightPivot (Kerosene Lantern / Torch / Camcorder IR Light)
 └── InteractionRayCast3D (range 2.2m, mask = Interactables)
```

---

## 2. Lens & Motion Characteristics

### Motion System
- **Inertia:** Exponential velocity smoothing (`accel = 10.0`, `decel = 12.0`) so starts/stops carry natural body weight.
- **Breathing & Footsteps:** Restrained sine-wave breathing (`0.004m` amplitude at `0.26 Hz`), scaled footstep bob synced to stride cadence (`walk = 3.2 m/s`, `run = 5.0 m/s`), dampened near zero when inspecting objects.
- **Turn Smoothing:** Subtle rotational spring lag (`cam_lag_weight`) giving authentic body-mounted steadiness without input sluggishness.
- **Crouching:** Smooth capsule & head-height interpolation (`1.52m` -> `0.95m`) with slowed stride (`1.8 m/s`).

### Optics Shader (`scripts/player/bodycam_optics.gdshader`)
- **Restrained Barrel Distortion:** `k1 = -0.04` default (subtle wide-angle curvature, toggleable to `0.0`).
- **Chromatic Aberration:** `0.0012` radial edge separation only.
- **Mild Vignette & Dynamic Film Grain:** Low-amplitude analog sensor grain scaled in dark areas.
- **Exposure Adaptation:** Godot `Environment` auto-exposure tuned gently for warm interior tungsten -> cold Kumaoni courtyard mist transitions.

---

## 3. Full Body, Shadows & Mirror Reflections
- **No Floating Hands:** Torso, shoulders, sweater sleeves, legs, and boots are always rendered in-world so glancing down grounds the player inside Aarav/Dev's body.
- **Shadow Pass:** Player body casts real directional/spot shadows onto stone floors and walls.
- **Mirrors (`scenes/props/mirror_surface.tscn`):** Synchronized `SubViewport` reflection camera mirrored across the mirror plane (`mirror_cam.global_transform = reflect(player_cam)`), rendering the full body rig cleanly (`cull_mask` includes full head/body proxy so covered/uncovered mirrors reflect accurately).

---

## 4. Handheld 2003 Camcorder & Night-Vision Mode
- Separate physical device (`F` or `Right-Click` / `Tab` toggle) distinct from the base visual framing:
  - Displays `2003-11-XX` MiniDV timestamp, battery bar, `REC / STBY`, narrower viewfinder crop, and optional IR Night-Vision pass (`green-grey monochrome + soft IR spot light`) for dark basement/courtyard inspection.

---

## 5. Accessibility & Comfort Controls
All exposed in Pause/Options and live-tested in `camera_poc.tscn`:
- **Camera Sway Intensity:** `0% – 100%` (0% disables bob/breathing motion cleanly).
- **Lens Distortion:** `0% – 100%` (0% removes barrel warp & chromatic aberration).
- **Motion Blur:** `Off / Low` (off by default on integrated GPUs).
- **Field of View:** `75° – 95°` (`84°` default).
- **Mouse Sensitivity & Invert Y.**
- **High-Contrast Subtitles & Speaker Tags:** Mandatory for every audio cue and whispered line.
