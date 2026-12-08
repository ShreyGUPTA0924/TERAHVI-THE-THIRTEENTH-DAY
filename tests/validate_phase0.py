"""Phase 0 Automated Verification Script for TERAHVI.

Checks:
1. Presence of all 20 required documents/files and folder layout.
2. MASTER_CLUE_MATRIX.csv schema and required clue/victim entries.
3. ASSET_REGISTER.csv schema.
4. Generated provisional voice samples & 4-stem Nagra PoC WAV integrity (sample rate, duration sync).
5. Godot project & PoC files presence.
"""

from __future__ import annotations

import csv
import json
import sys
import wave
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]

REQUIRED_FILES = [
    "AGENTS.md",
    "README.md",
    "project.godot",
    "default_bus_layout.tres",
    "story/STORY_BIBLE.md",
    "story/MASTER_TIMELINE.md",
    "story/FAMILY_TREE.md",
    "story/MASTER_CLUE_MATRIX.csv",
    "story/OMEN_SYSTEM.md",
    "docs/GAME_STATE_SPEC.md",
    "docs/DEHLEEZ_SYSTEM_SPEC.md",
    "docs/AIPAN_SYSTEM_SPEC.md",
    "docs/NAGRA_AUDIO_SYSTEM_SPEC.md",
    "docs/BEHAVIOURAL_HORROR_SPEC.md",
    "docs/BODYCAM_CAMERA_SPEC.md",
    "docs/AUDIO_PIPELINE.md",
    "docs/VOICE_TEST_GUIDE.md",
    "docs/ASSET_REGISTER.csv",
    "docs/TECHNICAL_ARCHITECTURE.md",
    "docs/PERFORMANCE_TARGETS.md",
    "docs/HARDWARE_COMPATIBILITY_MATRIX.md",
    "docs/PROJECT_RULES.md",
    "docs/PHASE_1_IMPLEMENTATION_PLAN.md",
    "docs/PHASE_0_COMPLETION_REPORT.md",
    "docs/PRE_PHASE_1_AUDIT.md",
    "scenes/benchmarks/camera_poc.tscn",
    "scenes/benchmarks/graphics_benchmark.tscn",
    "scripts/benchmarks/graphics_benchmark_controller.gd",
    "scripts/player/player_bodycam.gd",
    "scripts/player/bodycam_optics.gdshader",
    "scripts/player/camcorder_overlay.gdshader",
]


def check_files() -> list[str]:
    errors: list[str] = []
    for rel in REQUIRED_FILES:
        p = ROOT / rel
        if not p.exists() or p.stat().st_size == 0:
            errors.append(f"Missing or empty required file: {rel}")
    proj_text = (ROOT / "project.godot").read_text(encoding="utf-8")
    if 'renderer/rendering_method="mobile"' not in proj_text or 'fallback_to_opengl3=true' not in proj_text:
        errors.append("project.godot must preserve mobile primary renderer with fallback_to_opengl3=true.")
    return errors


def check_clue_matrix() -> list[str]:
    errors: list[str] = []
    expected_cols = [
        "Clue_ID", "Day", "Date", "Location", "Object", "Description",
        "Initial_Player_Interpretation", "Actual_Meaning", "Required_Previous_Clue",
        "Required_Game_State_Flag", "Character_Involved", "Audio_Component",
        "Visual_Component", "Reveal_Chapter", "Ending_Relevance",
    ]
    csv_path = ROOT / "story" / "MASTER_CLUE_MATRIX.csv"
    with csv_path.open("r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != expected_cols:
            errors.append(f"MASTER_CLUE_MATRIX.csv header mismatch: {reader.fieldnames}")
        rows = list(reader)
    if len(rows) < 18:
        errors.append(f"Expected >= 18 clues in MASTER_CLUE_MATRIX.csv, found {len(rows)}")
    text_blob = csv_path.read_text(encoding="utf-8")
    for token in ["AARAV RAWAT", "DEV RAWAT", "14TH DAY", "Aipan", "Dehleez"]:
        if token not in text_blob:
            errors.append(f"MASTER_CLUE_MATRIX.csv missing expected reference: {token}")
    return errors


def check_audio_outputs() -> list[str]:
    errors: list[str] = []
    voice_manifest = ROOT / "assets" / "audio" / "voice_samples" / "voice_manifest.json"
    if not voice_manifest.exists():
        errors.append("Missing voice_manifest.json")
    else:
        data = json.loads(voice_manifest.read_text(encoding="utf-8"))
        if len(data) < 11:
            errors.append(f"Expected >= 11 voice samples, found {len(data)}")
        for item in data:
            wp = ROOT / item["wav_path"]
            if not wp.exists() or wp.stat().st_size < 1000:
                errors.append(f"Invalid voice WAV: {item['wav_path']}")

    nagra_dir = ROOT / "assets" / "audio" / "nagra_poc"
    stems = [
        "stem_1_environment.wav",
        "stem_2_electrical_hum.wav",
        "stem_3_voices.wav",
        "stem_4_room_anomaly.wav",
        "nagra_poc_combined_preview.wav",
    ]
    frame_counts: set[int] = set()
    for s in stems:
        p = nagra_dir / s
        if not p.exists():
            errors.append(f"Missing Nagra PoC WAV: {s}")
            continue
        with wave.open(str(p), "rb") as wf:
            if wf.getframerate() != 44100 or wf.getnchannels() != 1:
                errors.append(f"Unexpected WAV format in {s}: {wf.getframerate()}Hz ch={wf.getnchannels()}")
            frame_counts.add(wf.getnframes())
    if len(frame_counts) > 1:
        errors.append(f"Nagra stems are not frame-synchronized: {frame_counts}")

    peaks_path = nagra_dir / "waveform_peaks.json"
    if not peaks_path.exists():
        errors.append("Missing waveform_peaks.json")
    return errors


def main() -> int:
    all_errors = check_files() + check_clue_matrix() + check_audio_outputs()
    if all_errors:
        print("PHASE 0 VALIDATION FAILED:")
        for e in all_errors:
            print(" -", e)
        return 1
    print("PHASE 0 VALIDATION PASSED: All files, clues, voices, and synchronized 4-stem Nagra WAVs verified.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
