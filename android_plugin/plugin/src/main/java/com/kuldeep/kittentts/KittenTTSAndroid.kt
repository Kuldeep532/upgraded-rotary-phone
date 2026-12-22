package com.kuldeep.kittentts

import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin

/**
 * Godot Android Plugin v2 entry point.
 *
 * The actual Nano inference pipeline is deliberately not exposed as ready yet:
 * model extraction, G2P and audio streaming must be completed before narration
 * methods are added to the public Godot API.
 */
class KittenTTSAndroid(godot: Godot) : GodotPlugin(godot) {
    override fun getPluginName(): String = "KittenTTSAndroid"
}
