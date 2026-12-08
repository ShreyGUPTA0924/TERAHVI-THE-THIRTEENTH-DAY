"""Provisional Phase 0 AI Voice Sample Generator using edge-tts and FFmpeg.

Generates normalized 44.1kHz 16-bit WAV samples for all TERAHVI characters,
including Hindi, Hinglish code-switching, whispering, crying delivery,
telephone bandpass filtering, and Nagra reel distortion.
"""

from __future__ import annotations

import asyncio
import json
import os
import shutil
import subprocess
from dataclasses import asdict, dataclass
from pathlib import Path
import edge_tts


ROOT_DIR = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT_DIR / "assets" / "audio" / "voice_samples"
TEMP_DIR = ROOT_DIR / "tools" / "voice_pipeline" / "_tmp"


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


@dataclass
class VoiceSampleSpec:
    sample_id: str
    character: str
    voice: str
    text: str
    rate: str
    pitch: str
    ffmpeg_filter: str
    notes: str


SAMPLES: list[VoiceSampleSpec] = [
    VoiceSampleSpec(
        sample_id="01_aarav_code_switch",
        character="Aarav / Dev (27)",
        voice="en-IN-PrabhatNeural",
        text="Dadi, I was eighteen when I left. You don't need to keep every room locked like 1986.",
        rate="-4%",
        pitch="-2Hz",
        ffmpeg_filter="highpass=f=90,lowpass=f=12000,loudnorm=I=-16:TP=-1.5:LRA=9",
        notes="Hindi-English code-switching, analytical Delhi cadence.",
    ),
    VoiceSampleSpec(
        sample_id="02_dadi_dinner_warm",
        character="Savitri Devi / Dadi (76)",
        voice="hi-IN-SwaraNeural",
        text="बेटा, खाना ठंडा हो रहा है। आकर खा ले। तुम तो उस दिन भी अठारह के थे।",
        rate="-14%",
        pitch="-6Hz",
        ffmpeg_filter="highpass=f=110,equalizer=f=240:t=q:w=1.2:g=3,lowpass=f=8500,loudnorm=I=-16:TP=-1.5:LRA=8",
        notes="Natural Hindi, affectionate yet unsettlingly calm.",
    ),
    VoiceSampleSpec(
        sample_id="03_kaka_confession_day12",
        character="Mahendra / Kaka (51)",
        voice="hi-IN-MadhurNeural",
        text="देव... मुझे माफ़ कर दे। रोज़ कहा तुझे अपना बेटा, बस तुम्हारे सामने नहीं।",
        rate="-16%",
        pitch="-10Hz",
        ffmpeg_filter="highpass=f=85,equalizer=f=160:t=q:w=1.1:g=4,lowpass=f=9000,loudnorm=I=-16:TP=-1.5:LRA=9",
        notes="Low emotional paternal confession with pauses.",
    ),
    VoiceSampleSpec(
        sample_id="04_panditji_aipan_day11",
        character="Pandit Harish Joshi (64)",
        voice="hi-IN-MadhurNeural",
        text="ऐपन को दोष मत देना, बेटा। गलती उस आदमी की थी जिसने उसके नीचे अपनी रेखा जोड़ी।",
        rate="-14%",
        pitch="-6Hz",
        ffmpeg_filter="highpass=f=100,aecho=0.8:0.85:28:0.18,loudnorm=I=-16:TP=-1.5:LRA=8",
        notes="Measured priestly tone with subtle stone-room reverb.",
    ),
    VoiceSampleSpec(
        sample_id="05_meera_warning_day4",
        character="Meera Bisht (25)",
        voice="hi-IN-SwaraNeural",
        text="तुम्हारे घर में अब कोई रहता नहीं। मैंने कहा था न, उस घर में मत जाना।",
        rate="-4%",
        pitch="+2Hz",
        ffmpeg_filter="highpass=f=110,equalizer=f=3000:t=q:w=1.5:g=2,loudnorm=I=-16:TP=-1.5:LRA=8",
        notes="Grounded neighbour tone, quiet urgency.",
    ),
    VoiceSampleSpec(
        sample_id="06_chotu_milk_day9",
        character="Naresh / Chotu (16)",
        voice="hi-IN-MadhurNeural",
        text="भैया, अभी तो दस रुपये का फटा नोट देकर दूध लिया था आपने! पापा के साथ देखा था मैंने!",
        rate="+8%",
        pitch="+14Hz",
        ffmpeg_filter="highpass=f=120,loudnorm=I=-16:TP=-1.5:LRA=8",
        notes="Youthful fast village cadence turning panicked.",
    ),
    VoiceSampleSpec(
        sample_id="07_kamla_sunset_rule",
        character="Kamla (47)",
        voice="hi-IN-SwaraNeural",
        text="अँधेरा होने के बाद झाड़ू नहीं लगाते, बाबू। पुरानी आदत है।",
        rate="-10%",
        pitch="-3Hz",
        ffmpeg_filter="highpass=f=110,lowpass=f=7500,loudnorm=I=-16:TP=-1.5:LRA=8",
        notes="Restrained household caution.",
    ),
    VoiceSampleSpec(
        sample_id="08_devendra_nagra_tape",
        character="Devendra Rawat (Archival Nagra)",
        voice="hi-IN-MadhurNeural",
        text="मैंने उसका नाम ले लिया। मैंने उसकी ज़िंदगी ले ली। अगर वह कभी वापस आए... तो सच बता देना।",
        rate="-18%",
        pitch="-12Hz",
        ffmpeg_filter="highpass=f=240,lowpass=f=3600,acompressor=threshold=-20dB:ratio=3,vibrato=f=3.2:d=0.12,loudnorm=I=-16:TP=-1.5:LRA=7",
        notes="Vintage 1/4-inch Nagra tape coloration & flutter.",
    ),
    VoiceSampleSpec(
        sample_id="09_child_whisper_day3",
        character="1986 Child Whisper (Corridor)",
        voice="hi-IN-SwaraNeural",
        text="पीछे मत बंद करना... मैं अभी यहीं हूँ।",
        rate="-22%",
        pitch="+18Hz",
        ffmpeg_filter="highpass=f=450,lowpass=f=3200,aecho=0.8:0.7:18:0.22,volume=0.85,loudnorm=I=-18:TP=-2.0:LRA=6",
        notes="Whisper-like hollow corridor playback.",
    ),
    VoiceSampleSpec(
        sample_id="10_child_crying_1986_tape",
        character="Dev (Age 10, 1986 Tape)",
        voice="hi-IN-SwaraNeural",
        text="पापा... मैंने दरवाज़ा बंद कर दिया था। मुझे लगा वह मेरे पीछे आ रहा था।",
        rate="-20%",
        pitch="+20Hz",
        ffmpeg_filter="highpass=f=260,lowpass=f=3800,tremolo=f=6.5:d=0.25,vibrato=f=2.8:d=0.08,loudnorm=I=-16:TP=-1.5:LRA=7",
        notes="1986 child confession with trembling cassette wobble.",
    ),
    VoiceSampleSpec(
        sample_id="11_rotary_phone_day13",
        character="Child Voice on Rotary Phone (Aarav, 10)",
        voice="hi-IN-MadhurNeural",
        text="देव?... अब तो खोल दे।",
        rate="-24%",
        pitch="+24Hz",
        ffmpeg_filter="highpass=f=340,lowpass=f=2900,acrusher=bits=11:mode=log:mix=0.25,aecho=0.8:0.75:22:0.15,loudnorm=I=-16:TP=-1.5:LRA=6",
        notes="1980s/2003 landline telephone bandpass filter.",
    ),
]


async def synthesize_raw(spec: VoiceSampleSpec, raw_mp3: Path) -> None:
    communicate = edge_tts.Communicate(
        text=spec.text,
        voice=spec.voice,
        rate=spec.rate,
        pitch=spec.pitch,
    )
    await communicate.save(str(raw_mp3))


def process_with_ffmpeg(ffmpeg_bin: str, raw_mp3: Path, out_wav: Path, filt: str) -> None:
    cmd = [
        ffmpeg_bin,
        "-y",
        "-i",
        str(raw_mp3),
        "-af",
        filt,
        "-ar",
        "44100",
        "-ac",
        "1",
        "-sample_fmt",
        "s16",
        str(out_wav),
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)


async def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    TEMP_DIR.mkdir(parents=True, exist_ok=True)
    ffmpeg_bin = find_ffmpeg()

    manifest: list[dict] = []
    for spec in SAMPLES:
        raw_mp3 = TEMP_DIR / f"{spec.sample_id}.mp3"
        out_wav = OUT_DIR / f"{spec.sample_id}.wav"
        print(f"[VoicePipeline] Generating {spec.sample_id} ({spec.character})...")
        await synthesize_raw(spec, raw_mp3)
        process_with_ffmpeg(ffmpeg_bin, raw_mp3, out_wav, spec.ffmpeg_filter)
        size_kb = round(out_wav.stat().st_size / 1024.0, 1)
        entry = asdict(spec)
        entry["wav_path"] = str(out_wav.relative_to(ROOT_DIR)).replace("\\", "/")
        entry["size_kb"] = size_kb
        manifest.append(entry)

    manifest_path = OUT_DIR / "voice_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
    shutil.rmtree(TEMP_DIR, ignore_errors=True)
    print(f"[VoicePipeline] Completed {len(manifest)} samples -> {manifest_path}")


if __name__ == "__main__":
    asyncio.run(main())
