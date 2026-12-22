class_name TTSConfig
extends RefCounted
## Change this one path when replacing the speech engine.
## The game and story scripts depend only on TTSBackend.
const ACTIVE_BACKEND_SCRIPT := "res://scripts/KittenTTSRuntime.gd"
const ACTIVE_BACKEND_NAME := "kitten_nano_android"
const STORY_SAMPLE_RATE := 24000
const ALLOW_SYSTEM_TTS_FOR_STORY := false
