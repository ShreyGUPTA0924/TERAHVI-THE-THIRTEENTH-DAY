# AUDIO_PIPELINE.md — Provisional AI Voice & Multi-Stem Nagra Pipeline

## 1. Installed Toolchain (Verified Phase 0)
- **Python:** `3.12.11` (`%LOCALAPPDATA%\Programs\Python\Python312\python.exe`)
- **Provisional TTS:** `edge-tts 7.4.2` (Microsoft Neural Indian voices; provisional offline generation only)
- **Audio DSP & Encoding:** `FFmpeg 9.1` (`Gyan.FFmpeg`) + `NumPy`

## 2. Offline Audio Processing Standards
- **Source Format:** Master intermediate generated as `48 kHz / 16-bit PCM WAV` for lossless FFmpeg filtering.
- **Godot Import Format:** Normalized `44.1 kHz / 16-bit WAV` (short SFX/dialogue) or `OGG Vorbis (q=6)` (ambient/long stems) to keep total install footprint within `3–5 GB`.
- **Loudness Normalization:** Target **`-16 LUFS`** integrated loudness (`-1.5 dBTP` true peak) for dialogue/stems via FFmpeg `loudnorm` / `dynaudnorm` so whispering scenes remain audible without sudden ear-piercing peaks.

## 3. Character Vocal Profiles (Provisional AI Mapping)

| Character | Base `edge-tts` Voice | FFmpeg DSP Signature | Role |
| :--- | :--- | :--- | :--- |
| **Aarav / Dev (27)** | `en-IN-PrabhatNeural` / `hi-IN-MadhurNeural` | Clean close room mic, gentle HPF `90Hz` | Protagonist thoughts, phone calls, 1994 argument |
| **Dadi (76)** | `hi-IN-SwaraNeural` | Rate `-12%`, subtle pitch `-6%`, warm low-mid boost `240Hz`, aged softening | Warm domestic dialogue, quiet late-game truth |
| **Kaka / Mahendra (51)** | `hi-IN-MadhurNeural` | Pitch `-11%`, chest resonance `+3dB @ 160Hz`, slight outdoor rolloff | Practical uncle -> weeping biological father |
| **Panditji (64)** | `hi-IN-MadhurNeural` | Rate `-14%`, pitch `-8%`, subtle stone temple tail reverb | Measured ritual precision |
| **Meera (25)** | `en-IN-NeerjaExpressiveNeural` / `hi-IN-SwaraNeural` | Clean outdoor ambience, slight presence boost `3kHz` | Direct neighbour & letter-keeper |
| **Chotu (16)** | `hi-IN-MadhurNeural` | Rate `+10%`, pitch `+14%` | Energetic bazaar boy -> rattled Day 9 witness |
| **Kamla (47)** | `hi-IN-SwaraNeural` | Rate `-8%`, pitch `-3%`, muted kitchen room tone | Stoic housekeeper |
| **Devendra (Archival)** | `hi-IN-MadhurNeural` | Pitch `-14%`, Nagra bandpass `220Hz–3.8kHz`, subtle magnetic flutter + tape saturation | 1986–2003 Nagra confession reels |
| **1986 Child Voices (Dev / Aarav, 10)** | `hi-IN-SwaraNeural` / `hi-IN-MadhurNeural` | Pitch `+24%` / `+28%` (formant-preserving `rubberband`/tempo-compensated `asetrate`), 1986 cassette coloration | Lullaby banter & `"Maine darwaza band kar diya tha"` |

## 4. Multi-Stem Nagra Proof-of-Concept (`tools/audio_pipeline/build_nagra_poc.py`)
Generates **4 synchronized `.wav` stems** (exact identical duration & sample rate) plus a verification preview mix:
1. `stem_1_environment.wav` — Kumaon winter night wind & intermittent drizzle (`NumPy` shaped pink/brown noise + slow LFO gusts).
2. `stem_2_electrical_hum.wav` — Authentic `50 Hz` Indian mains hum + `100 Hz / 150 Hz` harmonics + Nagra motor whine & tape hiss.
3. `stem_3_voices.wav` — Filtered 1993 Devendra archival line + subtle spliced child fragment.
4. `stem_4_room_anomaly.wav` — Faint slow ceiling footsteps + pre-clap inhale anomaly + buried whisper (`"Peechhe mat band karna"`).

## 5. Commercial & Linguistic Caveats
- Automated `edge-tts` lines are **strictly provisional placeholders** for Phase 0–5 development and internal validation.
- Final commercial release should either engage human Hindi/Kumaoni voice actors or explicitly licensed commercial voice pipelines reviewed by a fluent Hindi editor and Kumaoni dialect consultant.
