"""Procedural Household & Himalayan November Ambience/SFX Generator for Phase 1.

Generates lightweight 44.1kHz mono WAV/OGG environmental loops and tactile foley
sounds using NumPy + FFmpeg so Rawat Kothi has distinct room acoustics without
unlicensed internet clips or jumpscares.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import wave
from pathlib import Path
import numpy as np


ROOT = Path(__file__).resolve().parents[2]
AMB_DIR = ROOT / "assets" / "audio" / "ambience"
SFX_DIR = ROOT / "assets" / "audio" / "sfx"
TMP_DIR = ROOT / "tools" / "audio_pipeline" / "_kothi_tmp"
SR = 44100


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
    raise FileNotFoundError("ffmpeg not found")


def write_wav(path: Path, arr: np.ndarray) -> None:
    clipped = np.clip(arr, -0.96, 0.96)
    pcm = (clipped * 32767.0).astype(np.int16)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())


def encode_ogg_or_wav(ff: str, src_wav: Path, out_path: Path, lufs: str) -> None:
    cmd = [ff, "-y", "-i", str(src_wav), "-af", f"loudnorm=I={lufs}:TP=-2.0:LRA=8", "-ar", str(SR), "-ac", "1"]
    if out_path.suffix == ".ogg":
        cmd += ["-c:a", "libvorbis", "-q:a", "5", str(out_path)]
    else:
        cmd += ["-sample_fmt", "s16", str(out_path)]
    subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)


def lowpass_1pole(noise: np.ndarray, alpha: float) -> np.ndarray:
    out = np.zeros_like(noise)
    acc = 0.0
    for i in range(len(noise)):
        acc = acc + alpha * (noise[i] - acc)
        out[i] = acc
    return out


def build_ambience(ff: str, rng: np.random.Generator) -> None:
    AMB_DIR.mkdir(parents=True, exist_ok=True)
    dur = 12.0
    n = int(SR * dur)
    t = np.linspace(0.0, dur, n, endpoint=False, dtype=np.float32)

    # 1. Courtyard wind + distant temple bell chime + faint village dog bark
    w_raw = lowpass_1pole(rng.standard_normal(n).astype(np.float32), 0.015)
    gust = 0.45 + 0.35 * np.sin(2.0 * np.pi * (1.0 / 6.0) * t) + 0.15 * np.sin(2.0 * np.pi * (1.0 / 3.0) * t)
    courtyard = w_raw * gust * 1.8
    # Distant soft temple bell harmonics at t=4.0s
    b0 = int(4.0 * SR)
    blen = int(2.6 * SR)
    bt = np.linspace(0.0, 2.6, blen, endpoint=False, dtype=np.float32)
    bell = (np.sin(2.0 * np.pi * 660.0 * bt) * 0.5 + np.sin(2.0 * np.pi * 1320.0 * bt) * 0.25) * np.exp(-bt * 1.4) * 0.055
    courtyard[b0 : b0 + blen] += bell
    # Faint distant dog bark impulse around t=9.0s
    d0 = int(9.0 * SR)
    dlen = int(0.18 * SR)
    dt = np.linspace(0.0, 0.18, dlen, endpoint=False, dtype=np.float32)
    bark = np.sin(2.0 * np.pi * (380.0 - 110.0 * dt / 0.18) * dt) * np.hanning(dlen).astype(np.float32) * 0.045
    courtyard[d0 : d0 + dlen] += bark

    w_tmp = TMP_DIR / "courtyard.wav"
    write_wav(w_tmp, courtyard)
    encode_ogg_or_wav(ff, w_tmp, AMB_DIR / "courtyard_november_ambience.ogg", "-24")

    # 2. Study room tone (50Hz electrical hum + steady wall clock tick every 1.0s)
    study = (
        0.04 * np.sin(2.0 * np.pi * 50.0 * t)
        + 0.02 * np.sin(2.0 * np.pi * 100.0 * t)
        + lowpass_1pole(rng.standard_normal(n).astype(np.float32), 0.01) * 0.18
    )
    for sec in range(12):
        idx = int((sec + 0.25) * SR)
        clen = int(0.03 * SR)
        ct = np.linspace(0.0, 0.03, clen, endpoint=False, dtype=np.float32)
        freq = 1850.0 if sec % 2 == 0 else 1550.0
        study[idx : idx + clen] += np.sin(2.0 * np.pi * freq * ct) * np.exp(-ct * 140.0) * 0.25
    s_tmp = TMP_DIR / "study.wav"
    write_wav(s_tmp, study)
    encode_ogg_or_wav(ff, s_tmp, AMB_DIR / "study_clock_hum.ogg", "-24")

    # 3. Kitchen room tone (warm stove simmer + distant metallic steel settle)
    kitchen = lowpass_1pole(rng.standard_normal(n).astype(np.float32), 0.05) * 0.35 + 0.025 * np.sin(2.0 * np.pi * 120.0 * t)
    for st in [2.5, 7.8]:
        k0 = int(st * SR)
        klen = int(0.22 * SR)
        kt = np.linspace(0.0, 0.22, klen, endpoint=False, dtype=np.float32)
        kitchen[k0 : k0 + klen] += np.sin(2.0 * np.pi * 2420.0 * kt) * np.exp(-kt * 20.0) * 0.07
    k_tmp = TMP_DIR / "kitchen.wav"
    write_wav(k_tmp, kitchen)
    encode_ogg_or_wav(ff, k_tmp, AMB_DIR / "kitchen_room_tone.ogg", "-25")


def build_sfx(ff: str, rng: np.random.Generator) -> None:
    SFX_DIR.mkdir(parents=True, exist_ok=True)

    # Footstep stone
    flen = int(0.14 * SR)
    ft = np.linspace(0.0, 0.14, flen, endpoint=False, dtype=np.float32)
    stone_step = (
        np.sin(2.0 * np.pi * 115.0 * ft) * np.exp(-ft * 38.0) * 0.55
        + lowpass_1pole(rng.standard_normal(flen).astype(np.float32), 0.22) * np.exp(-ft * 30.0) * 0.45
    )
    write_wav(TMP_DIR / "fs_stone.wav", stone_step)
    encode_ogg_or_wav(ff, TMP_DIR / "fs_stone.wav", SFX_DIR / "footstep_stone.wav", "-18")

    # Footstep wood (warmer hollow thud)
    wood_step = (
        np.sin(2.0 * np.pi * 88.0 * ft) * np.exp(-ft * 26.0) * 0.65
        + lowpass_1pole(rng.standard_normal(flen).astype(np.float32), 0.12) * np.exp(-ft * 24.0) * 0.35
    )
    write_wav(TMP_DIR / "fs_wood.wav", wood_step)
    encode_ogg_or_wav(ff, TMP_DIR / "fs_wood.wav", SFX_DIR / "footstep_wood.wav", "-18")

    # Door wooden creak / latch
    dlen = int(0.45 * SR)
    dt = np.linspace(0.0, 0.45, dlen, endpoint=False, dtype=np.float32)
    creak = (
        np.sin(2.0 * np.pi * (175.0 + 35.0 * np.sin(2.0 * np.pi * 7.0 * dt)) * dt) * np.hanning(dlen).astype(np.float32) * 0.22
        + np.sin(2.0 * np.pi * 95.0 * dt) * np.exp(-dt * 12.0) * 0.35
    )
    write_wav(TMP_DIR / "door_creak.wav", creak)
    encode_ogg_or_wav(ff, TMP_DIR / "door_creak.wav", SFX_DIR / "door_creak.wav", "-18")

    # Switch / Dehleez latch click
    slen = int(0.08 * SR)
    st = np.linspace(0.0, 0.08, slen, endpoint=False, dtype=np.float32)
    click = np.sin(2.0 * np.pi * 920.0 * st) * np.exp(-st * 95.0) * 0.5 + np.sin(2.0 * np.pi * 240.0 * st) * np.exp(-st * 70.0) * 0.4
    write_wav(TMP_DIR / "click.wav", click)
    encode_ogg_or_wav(ff, TMP_DIR / "click.wav", SFX_DIR / "switch_latch_click.wav", "-18")

    # Paper / Ledger rustle
    plen = int(0.28 * SR)
    pt = np.linspace(0.0, 0.28, plen, endpoint=False, dtype=np.float32)
    paper = rng.standard_normal(plen).astype(np.float32) * np.hanning(plen).astype(np.float32) * 0.25
    write_wav(TMP_DIR / "paper.wav", paper)
    encode_ogg_or_wav(ff, TMP_DIR / "paper.wav", SFX_DIR / "paper_rustle.wav", "-20")


def main() -> None:
    TMP_DIR.mkdir(parents=True, exist_ok=True)
    ff = find_ffmpeg()
    rng = np.random.default_rng(2003)
    build_ambience(ff, rng)
    build_sfx(ff, rng)
    shutil.rmtree(TMP_DIR, ignore_errors=True)
    print("[AudioPipeline] Generated Kumaon household ambience (.ogg) and foley SFX (.wav).")


if __name__ == "__main__":
    main()
