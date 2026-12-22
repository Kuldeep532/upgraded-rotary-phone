#!/usr/bin/env python3
"""Generate offline Kitten TTS narration clips for the six authored story levels.

Run manually from the repository root after installing:
  pip install kittenml misaki transformers torch num2words soundfile

The story audio is generated from the exact scene text in StoryData.gd. The player's
name is spoken as "Ranger" so the clip remains reusable for every local profile.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

import soundfile as sf
from kittenml import KittenTTS

ROOT = Path(__file__).resolve().parents[1]
STORY_FILE = ROOT / "scripts" / "StoryData.gd"
MODEL_DIR = ROOT / "assets" / "tts" / "kitten_tts_2_nano" / "en"
OUTPUT_DIR = ROOT / "assets" / "tts" / "narration"
SAMPLE_RATE = 24000

VOICE_MAP = {
    "narrator": "Serena",
    "female": "Serena",
    "male": "Vincent",
    # The English Nano model has no dedicated child voice. This is a regular
    # supported female voice and is not represented as a child voice.
    "child": "Serena",
}

SCENE_RE = re.compile(
    r'\{"id":\s*"([^"]+)"\s*,\s*"text":\s*"((?:\\.|[^"\\])*)"',
    re.MULTILINE,
)
LINE_RE = re.compile(
    r'"(child_line|female_line|male_line)"\s*:\s*"((?:\\.|[^"\\])*)"',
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
    if not STORY_FILE.is_file() or missing:
        raise SystemExit("Required story or Kitten TTS files are missing: " + ", ".join(missing))
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    source = STORY_FILE.read_text(encoding="utf-8")
    matches = list(SCENE_RE.finditer(source))
    if not matches:
        raise SystemExit("No story scenes could be read from StoryData.gd.")

    tts = KittenTTS(str(MODEL_DIR), weights="int4")
    manifest = {
        "model": "KittenML/kitten-tts-2-nano",
        "sample_rate_hz": SAMPLE_RATE,
        "voices": VOICE_MAP,
        "child_voice_available": False,
        "player_name_spoken_as": "Ranger",
        "clips": [],
    }

    for index, match in enumerate(matches):
        scene_id = match.group(1)
        scene_text = decode_gd_string(match.group(2)).replace("{PLAYER}", "Ranger")
        scene_end = matches[index + 1].start() if index + 1 < len(matches) else len(source)
        scene_block = source[match.start():scene_end]

        tasks = [("narration", scene_text, VOICE_MAP["narrator"])]
        for line_match in LINE_RE.finditer(scene_block):
            key = line_match.group(1)
            text = decode_gd_string(line_match.group(2))
            role = key.removesuffix("_line")
            tasks.append((role, text, VOICE_MAP[role]))

        for suffix, text, voice in tasks:
            if not text.strip():
                continue
            filename = f"{scene_id}_{suffix}.wav"
            samples = tts.generate(text, voice=voice, speed=1.0)
            sf.write(OUTPUT_DIR / filename, samples, SAMPLE_RATE, subtype="PCM_16")
            manifest["clips"].append({
                "scene_id": scene_id,
                "kind": suffix,
                "voice": voice,
                "file": filename,
            })
            print(f"Generated {filename}")

    (OUTPUT_DIR / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    voice_map_path = MODEL_DIR / "kitten_voice_map.json"
    voice_map = json.loads(voice_map_path.read_text(encoding="utf-8"))
    voice_map["story_narration_enabled"] = True
    voice_map["story_narration_mode"] = "pre_generated_offline_audio"
    voice_map["integration_status"] = "offline_story_audio_generated_for_authored_levels"
    voice_map_path.write_text(
        json.dumps(voice_map, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"Generated {len(manifest['clips'])} narration clips.")


if __name__ == "__main__":
    main()
