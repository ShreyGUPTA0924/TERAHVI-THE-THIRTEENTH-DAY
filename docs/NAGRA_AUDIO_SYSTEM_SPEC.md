# NAGRA_AUDIO_SYSTEM_SPEC.md — 4-Stem Audio Forensics & Acoustic Echo System

## 1. Technical Honesty & Architecture
Real-time DSP cannot magically unmix arbitrary overlapping audio tracks cleanly from a single mono waveform. Therefore, every interactive Nagra tape in **TERAHVI** uses **four synchronized, offline-authored audio stems** (prepared in Python + FFmpeg during production) played in lockstep through four dedicated Godot `AudioStreamPlayer` instances routed to named Godot audio buses:

| Stem Index | Godot Bus Name | Contents | Player Control |
| :---: | :--- | :--- | :--- |
| **1** | `Stem_Environment` | Wind, Himalayan winter rain, distant birds, outdoor ambient rumble | Gain slider + Low-pass cutoff |
| **2** | `Stem_Hum` | 50 Hz Indian AC mains hum, Nagra motor whine, oxide tape hiss | Notch filter (`50Hz/100Hz/150Hz`) + Gain slider |
| **3** | `Stem_Voice` | Primary dialogue / Devendra / Sushila / Child voices | Gain boost + Bandpass (`300Hz–3.4kHz`) |
| **4** | `Stem_RoomAnomaly` | Hidden floor footsteps, whispers behind plaster, breathing, spoon scrape | Gain boost + High-pass clarity filter |

## 2. Core Interactive Features (`systems/audio/nagra_analyzer.gd`)
1. **Transport Controls:** Play, Pause, Variable-Speed Scrub (`-2.0x` to `+2.0x`), Rewind Counter (tracks `tape_14_rewinds`).
2. **Real-Time Waveform Display:** Precomputed peak envelope array (`.json` or `PackedFloat32Array`) rendered on a clean CRT/LCD oscilloscope UI, reacting dynamically to stem gain weights.
3. **Magnetic Tape Splice Repair (Day 13):** Certain reels (`14TH DAY`) contain damaged splice gaps where playback snags. Player aligns torn magnetic tape segments visually on a splicing block to unlock the 1986 & 2003 segments.
4. **Acoustic Impulse Echo Test (Day 3):** Player triggers a sharp handclap in Devendra's study; the analyzer visualizes the impulse peak and reveals an impossible **-0.30s pre-clap inhale waveform** right before the clap transient.
5. **Historical Date Tagging (Day 9):** Player listens to clues across stems (AIR news chime, steam vs diesel whistle, rain pattern) to tag reels accurately (`1986`, `1993`, `1994`, `2003`).
