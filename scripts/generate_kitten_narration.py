#!/usr/bin/env python3
"""Generate only authored character dialogue clips for offline story playback."""
from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

import soundfile as sf
from kittenml import KittenTTS

ROOT = Path(__file__).resolve().parents[1]
STORY_FILE = ROOT / "scripts" / "StoryData.gd"
MODEL_DIR = ROOT / "assets" / "tts" / "kitten_tts_2_nano" / "en"
OUTPUT_DIR = ROOT / "assets" / "tts" / "narration"
VOICE_MAP_FILE = MODEL_DIR / "kitten_voice_map.json"
SAMPLE_RATE = 24000

VOICE_MAP = {
    "female": "Serena",
    "male": "Vincent",
    "child": "Serena",
}
LINE_RE = re.compile(
    r'"(child_line|female_line|male_line)"\s*:\s*"((?:\\.|[^"\\])*)"',
    re.MULTILINE,
)
SCENE_RE = re.compile(
    r'\{"id":\s*"([^"]+)"\s*,\s*"text":\s*"((?:\\.|[^"\\])*)"',
    re.MULTILINE,
)


def decode_gd_string(value: str) -> str:
    return json.loads('"' + value + '"')


def main() -> None:
    required_files = [
        "config.json",
        "vocab.json",
        "kitten_tts_2_nano_en_int4.onnx",
        "voices_en.npz",
        "g2p/cmu_misaki_us.json",
        "g2p/g2p_bart_en_us/config.json",
        "g2p/g2p_bart_en_us/generation_config.json",
        "g2p/g2p_bart_en_us/model.safetensors",
    ]
    missing = [name for name in required_files if not (MODEL_DIR / name).is_file()]
    if not STORY_FILE.is_file() or not VOICE_MAP_FILE.is_file() or missing:
        raise SystemExit(
            "Story or required Kitten Nano files are missing: "
            + ", ".join(missing)
        )

    source = STORY_FILE.read_text(encoding="utf-8")
    scenes = list(SCENE_RE.finditer(source))
    if not scenes:
        raise SystemExit("No story scenes were found.")

    tasks: list[tuple[str, str, str, str]] = []
    for index, scene in enumerate(scenes):
        scene_id = scene.group(1)
        scene_end = scenes[index + 1].start() if index + 1 < len(scenes) else len(source)
        scene_block = source[scene.start():scene_end]
        for line in LINE_RE.finditer(scene_block):
            role = line.group(1).removesuffix("_line")
            spoken_text = decode_gd_string(line.group(2)).replace("{PLAYER}", "Ranger").strip()
            if spoken_text:
                tasks.append((scene_id, role, spoken_text, VOICE_MAP[role]))

    if not tasks:
        raise SystemExit("No authored character dialogue was found; no audio was generated.")

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    staging_dir = OUTPUT_DIR / ".staging"
    if staging_dir.exists():
        shutil.rmtree(staging_dir)
    staging_dir.mkdir(parents=True, exist_ok=True)

    print(f"Found {len(scenes)} story scenes and {len(tasks)} authored dialogue lines.")
    tts = KittenTTS(str(MODEL_DIR), weights="int4")
    manifest = {
        "model": "KittenML/kitten-tts-2-nano",
        "sample_rate_hz": SAMPLE_RATE,
        "purpose": "authored_character_dialogue_only",
        "screen_reader_content_included": False,
        "voices": VOICE_MAP,
        "child_voice_available": False,
        "player_name_spoken_as": "Ranger",
        "clips": [],
    }

    for scene_id, role, spoken_text, voice in tasks:
        filename = f"{scene_id}_{role}_line.wav"
        samples = tts.generate(spoken_text, voice=voice, speed=1.0)
        if samples is None or len(samples) == 0:
            raise RuntimeError(f"Speech generation returned no audio for {filename}.")
        staged_file = staging_dir / filename
        sf.write(staged_file, samples, SAMPLE_RATE, subtype="PCM_16")
        if not staged_file.is_file() or staged_file.stat().st_size <= 44:
            raise RuntimeError(f"Generated audio file is empty or invalid: {filename}.")
        manifest["clips"].append({
            "scene_id": scene_id,
            "kind": "dialogue",
            "role": role,
            "voice": voice,
            "file": filename,
        })
        print(f"Generated dialogue: {filename}")

    (staging_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    generated_files = list(staging_dir.glob("*.wav"))
    if len(generated_files) != len(tasks):
        raise RuntimeError(
            f"Expected {len(tasks)} WAV files but found {len(generated_files)}."
        )

    # Replace old clips only after every new clip has been generated and checked.
    for old_file in OUTPUT_DIR.glob("*.wav"):
        old_file.unlink()
    for staged_file in staging_dir.iterdir():
        staged_file.replace(OUTPUT_DIR / staged_file.name)
    staging_dir.rmdir()

    voice_map = json.loads(VOICE_MAP_FILE.read_text(encoding="utf-8"))
    voice_map["story_narration_enabled"] = True
    voice_map["story_narration_mode"] = "pre_generated_dialogue_audio_only"
    voice_map["integration_status"] = "dialogue_audio_assets_generated_runtime_playback_enabled"
    VOICE_MAP_FILE.write_text(
        json.dumps(voice_map, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"Successfully generated {len(manifest['clips'])} dialogue clips.")


if __name__ == "__main__":
    main()
