"""Phase 0 4-Stem Nagra Audio Proof-of-Concept Builder.

Generates 4 synchronized 10-second stems (44.1kHz, 16-bit mono WAV):
  1. stem_1_environment.wav   (Kumaon cold wind + intermittent light drizzle)
  2. stem_2_electrical_hum.wav (50Hz Indian mains hum + harmonics + Nagra motor hiss)
  3. stem_3_voices.wav        (Devendra archival tape line + spliced hint)
  4. stem_4_room_anomaly.wav  (Slow upstairs footsteps + 0.3s pre-clap inhale + child whisper)
Plus a verification combined mix and waveform peak envelope JSON for UI scrubbing.
"""

from __future__ import annotations

import asyncio
import json
import os
import shutil
import subprocess
import wave
from pathlib import Path
import edge_tts
import numpy as np


ROOT_DIR = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT_DIR / "assets" / "audio" / "nagra_poc"
TMP_DIR = ROOT_DIR / "tools" / "audio_pipeline" / "_tmp"

SAMPLE_RATE = 44100
DURATION_SEC = 10.0
NUM_SAMPLES = int(SAMPLE_RATE * DURATION_SEC)


def find_ffmpeg() -> str:
    env_ff = shutil.which("ffmpeg")
    if env_ff:
        return env_ff
    winget_ff = (
        Path(os.environ.get("LOCALAPPDATA", ""))
        / "Microsoft"
        / "WinGet"
        / "Packages"
        / "Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe"
        / "ffmpeg-9.1-full_build"
        / "bin"
        / "ffmpeg.exe"
    )
    if winget_ff.exists():
        return str(winget_ff)
    raise FileNotFoundError("ffmpeg executable not found.")


def write_pcm16_wav(path: Path, data: np.ndarray, sr: int = SAMPLE_RATE) -> None:
    clipped = np.clip(data, -0.98, 0.98)
    pcm = (clipped * 32767.0).astype(np.int16)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def read_pcm16_wav(path: Path) -> np.ndarray:
    with wave.open(str(path), "rb") as wf:
        frames = wf.readframes(wf.getnframes())
    arr = np.frombuffer(frames, dtype=np.int16).astype(np.float32) / 32767.0
    return arr


def pad_or_trim(arr: np.ndarray, target_len: int = NUM_SAMPLES) -> np.ndarray:
    if len(arr) >= target_len:
        return arr[:target_len]
    out = np.zeros(target_len, dtype=np.float32)
    out[: len(arr)] = arr
    return out


def build_stem_1_environment(rng: np.random.Generator) -> np.ndarray:
    t = np.linspace(0.0, DURATION_SEC, NUM_SAMPLES, endpoint=False, dtype=np.float32)
    white = rng.standard_normal(NUM_SAMPLES).astype(np.float32)
    # Simple 1-pole lowpass shaping for wind + cold rain bed
    wind = np.zeros(NUM_SAMPLES, dtype=np.float32)
    alpha = 0.018
    acc = 0.0
    for i in range(NUM_SAMPLES):
        acc = acc + alpha * (white[i] - acc)
        wind[i] = acc
    gust = 0.45 + 0.35 * np.sin(2.0 * np.pi * 0.17 * t) + 0.15 * np.sin(2.0 * np.pi * 0.41 * t)
    drizzle = rng.standard_normal(NUM_SAMPLES).astype(np.float32) * 0.018
    return (wind * gust * 1.6 + drizzle).astype(np.float32)


def build_stem_2_electrical_hum(rng: np.random.Generator) -> np.ndarray:
    t = np.linspace(0.0, DURATION_SEC, NUM_SAMPLES, endpoint=False, dtype=np.float32)
    # 50 Hz Indian AC mains hum + harmonics + Nagra motor whine + tape hiss
    hum = (
        0.16 * np.sin(2.0 * np.pi * 50.0 * t)
        + 0.09 * np.sin(2.0 * np.pi * 100.0 * t)
        + 0.05 * np.sin(2.0 * np.pi * 150.0 * t)
        + 0.015 * np.sin(2.0 * np.pi * 620.0 * t)
    )
    hiss = rng.standard_normal(NUM_SAMPLES).astype(np.float32) * 0.028
    return (hum + hiss).astype(np.float32)


def place_impulse(buf: np.ndarray, time_sec: float, duration_sec: float, freq: float, amp: float) -> None:
    idx = int(time_sec * SAMPLE_RATE)
    length = int(duration_sec * SAMPLE_RATE)
    if idx + length >= len(buf):
        return
    lt = np.linspace(0.0, duration_sec, length, endpoint=False, dtype=np.float32)
    env = np.exp(-lt * (14.0 / max(duration_sec, 0.05)))
    sig = np.sin(2.0 * np.pi * freq * lt) * env * amp
    buf[idx : idx + length] += sig


async def generate_tts_wav(ffmpeg_bin: str, text: str, voice: str, rate: str, pitch: str, filt: str, out_wav: Path) -> np.ndarray:
    raw_mp3 = out_wav.with_suffix(".mp3")
    comm = edge_tts.Communicate(text=text, voice=voice, rate=rate, pitch=pitch)
    await comm.save(str(raw_mp3))
    subprocess.run(
        [ffmpeg_bin, "-y", "-i", str(raw_mp3), "-af", filt, "-ar", str(SAMPLE_RATE), "-ac", "1", "-sample_fmt", "s16", str(out_wav)],
        check=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    return read_pcm16_wav(out_wav)


def normalize_lufs(ffmpeg_bin: str, wav_path: Path, target_i: str = "-16") -> None:
    tmp_out = wav_path.with_name(wav_path.stem + "_norm.wav")
    subprocess.run(
        [
            ffmpeg_bin,
            "-y",
            "-i",
            str(wav_path),
            "-af",
            f"loudnorm=I={target_i}:TP=-1.5:LRA=9",
            "-ar",
            str(SAMPLE_RATE),
            "-ac",
            "1",
            "-sample_fmt",
            "s16",
            str(tmp_out),
        ],
        check=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    shutil.move(str(tmp_out), str(wav_path))


async def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    TMP_DIR.mkdir(parents=True, exist_ok=True)
    ffmpeg_bin = find_ffmpeg()
    rng = np.random.default_rng(1986)

    # Stem 1: Environment
    s1 = pad_or_trim(build_stem_1_environment(rng))
    s1_path = OUT_DIR / "stem_1_environment.wav"
    write_pcm16_wav(s1_path, s1)
    normalize_lufs(ffmpeg_bin, s1_path, "-22")

    # Stem 2: Electrical hum
    s2 = pad_or_trim(build_stem_2_electrical_hum(rng))
    s2_path = OUT_DIR / "stem_2_electrical_hum.wav"
    write_pcm16_wav(s2_path, s2)
    normalize_lufs(ffmpeg_bin, s2_path, "-24")

    # Stem 3: Primary Devendra voice
    dev_voice = await generate_tts_wav(
        ffmpeg_bin,
        "महेंद्र... मैं सब जानता हूँ। वह तेरा बेटा है, लेकिन मैं उसे खोना नहीं चाहता।",
        "hi-IN-MadhurNeural",
        "-16%",
        "-11Hz",
        "highpass=f=240,lowpass=f=3600,vibrato=f=2.8:d=0.08",
        TMP_DIR / "devendra_line.wav",
    )
    s3 = np.zeros(NUM_SAMPLES, dtype=np.float32)
    start_idx = int(1.0 * SAMPLE_RATE)
    end_idx = min(NUM_SAMPLES, start_idx + len(dev_voice))
    s3[start_idx:end_idx] = dev_voice[: end_idx - start_idx]
    s3_path = OUT_DIR / "stem_3_voices.wav"
    write_pcm16_wav(s3_path, s3)
    normalize_lufs(ffmpeg_bin, s3_path, "-16")

    # Stem 4: Room anomaly (slow upstairs footsteps + 0.3s pre-clap inhale + buried whisper)
    s4 = np.zeros(NUM_SAMPLES, dtype=np.float32)
    # Slow footsteps above dining ceiling (1.1s spacing)
    for step_t in [0.8, 1.9, 3.0, 4.1, 5.2]:
        place_impulse(s4, step_t, 0.14, 92.0, 0.38)
    # Pre-clap inhale anomaly at 6.30s followed by sharp impulse clap at 6.60s
    inhale_idx = int(6.30 * SAMPLE_RATE)
    inhale_len = int(0.24 * SAMPLE_RATE)
    inhale_noise = rng.standard_normal(inhale_len).astype(np.float32) * np.hanning(inhale_len).astype(np.float32) * 0.14
    s4[inhale_idx : inhale_idx + inhale_len] += inhale_noise
    place_impulse(s4, 6.60, 0.08, 420.0, 0.72)

    whisper_voice = await generate_tts_wav(
        ffmpeg_bin,
        "पीछे मत बंद करना।",
        "hi-IN-SwaraNeural",
        "-22%",
        "+18Hz",
        "highpass=f=450,lowpass=f=3100,aecho=0.8:0.75:20:0.2",
        TMP_DIR / "whisper_line.wav",
    )
    w_idx = int(7.2 * SAMPLE_RATE)
    w_end = min(NUM_SAMPLES, w_idx + len(whisper_voice))
    s4[w_idx:w_end] += whisper_voice[: w_end - w_idx] * 0.65
    s4_path = OUT_DIR / "stem_4_room_anomaly.wav"
    write_pcm16_wav(s4_path, s4)
    normalize_lufs(ffmpeg_bin, s4_path, "-18")

    # Reload normalized stems to verify exact combined mix & waveform peak array
    stems = [read_pcm16_wav(p) for p in [s1_path, s2_path, s3_path, s4_path]]
    combined = np.sum([stems[0] * 0.45, stems[1] * 0.35, stems[2] * 0.90, stems[3] * 0.85], axis=0)
    combined_path = OUT_DIR / "nagra_poc_combined_preview.wav"
    write_pcm16_wav(combined_path, combined)
    normalize_lufs(ffmpeg_bin, combined_path, "-16")

    # Precompute 200 waveform envelope buckets for UI oscilloscope rendering
    buckets = 200
    bucket_size = NUM_SAMPLES // buckets
    peaks = {
        "duration_sec": DURATION_SEC,
        "sample_rate": SAMPLE_RATE,
        "buckets": buckets,
        "stems": {
            name: [
                round(float(np.max(np.abs(arr[i * bucket_size : (i + 1) * bucket_size]))), 4)
                for i in range(buckets)
            ]
            for name, arr in zip(
                ["environment", "electrical_hum", "voices", "room_anomaly"], stems
            )
        },
    }
    (OUT_DIR / "waveform_peaks.json").write_text(json.dumps(peaks, indent=2), encoding="utf-8")
    shutil.rmtree(TMP_DIR, ignore_errors=True)
    print(f"[AudioPipeline] Built 4-stem Nagra PoC + preview + waveform peaks in {OUT_DIR}")


if __name__ == "__main__":
    asyncio.run(main())
