package com.kuldeep.kittentts

import java.io.File
import java.util.concurrent.Executors
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot

/**
 * Godot Android Plugin v2 entry point and Nano ONNX model loader.
 * Speech generation remains disabled until official text normalization,
 * phonemization, voice embedding decoding and tensor feeding are connected.
 */
class KittenTTSAndroid(godot: Godot) : GodotPlugin(godot) {
    companion object {
        private const val PLUGIN_NAME = "KittenTTSAndroid"
        private const val MODEL_ID = "nano"
        private const val SAMPLE_RATE = 24000
        private val MODEL_READY = SignalInfo("model_ready", String::class.java)
        private val MODEL_FAILED = SignalInfo("model_failed", String::class.java)
        private val SPEECH_STARTED = SignalInfo("speech_started")
        private val SPEECH_FINISHED = SignalInfo("speech_finished")
        private val SPEECH_FAILED = SignalInfo("speech_failed", String::class.java)
    }

    private val worker = Executors.newSingleThreadExecutor()
    private val ortEnvironment: OrtEnvironment by lazy { OrtEnvironment.getEnvironment() }
    @Volatile private var nanoSession: OrtSession? = null
    @Volatile private var modelDescription = ""
    @Volatile private var loadInProgress = false

    override fun getPluginName(): String = PLUGIN_NAME

    override fun getPluginSignals(): MutableSet<SignalInfo> = mutableSetOf(
        MODEL_READY, MODEL_FAILED, SPEECH_STARTED, SPEECH_FINISHED, SPEECH_FAILED
    )

    /** Loads the already bundled Nano graph from an app-private local path. */
    @UsedByGodot
    fun loadModel(modelPath: String): Boolean {
        if (modelPath.isBlank() || loadInProgress || nanoSession != null) return false
        val modelFile = File(modelPath)
        if (!modelFile.isFile || !modelFile.canRead()) {
            emitSignal(MODEL_FAILED.name, "The bundled Nano model file could not be opened.")
            return false
        }
        loadInProgress = true
        worker.execute {
            try {
                val options = OrtSession.SessionOptions()
                options.setIntraOpNumThreads(2)
                options.setInterOpNumThreads(1)
                val loaded = ortEnvironment.createSession(modelFile.absolutePath, options)
                nanoSession = loaded
                modelDescription = describeSession(loaded)
                emitSignal(MODEL_READY.name, modelDescription)
            } catch (error: Exception) {
                emitSignal(MODEL_FAILED.name, "The Nano model could not be loaded: ${error.message ?: "unknown error"}")
            } finally {
                loadInProgress = false
            }
        }
        return true
    }

    @UsedByGodot
    fun isModelReady(): Boolean = nanoSession != null

    @UsedByGodot
    fun getModelDescription(): String = modelDescription

    @UsedByGodot
    fun getSampleRate(): Int = SAMPLE_RATE

    /** Never claims synthesis works until the matching official pipeline is connected. */
    @UsedByGodot
    fun synthesizeText(text: String, voiceName: String, speed: Double, modelId: String): Boolean {
        if (modelId != MODEL_ID) {
            emitSignal(SPEECH_FAILED.name, "Only the bundled Nano voice model is supported.")
            return false
        }
        if (text.isBlank() || nanoSession == null) {
            emitSignal(SPEECH_FAILED.name, "The Nano voice model is not ready.")
            return false
        }
        emitSignal(
            SPEECH_FAILED.name,
            "The Nano model is loaded, but English pronunciation and voice synthesis are not connected yet."
        )
        return false
    }

    @UsedByGodot
    fun stopSpeech() {
        // Cancellation is connected when synthesis and audio streaming are added.
    }

    private fun describeSession(session: OrtSession): String {
        val inputs = session.inputInfo.entries.joinToString("; ") { (name, value) -> "$name: ${value.info}" }
        val outputs = session.outputInfo.entries.joinToString("; ") { (name, value) -> "$name: ${value.info}" }
        return "model=nano; sample_rate=$SAMPLE_RATE; inputs=[$inputs]; outputs=[$outputs]"
    }

    override fun onMainDestroy() {
        worker.execute {
            try {
                nanoSession?.close()
                nanoSession = null
            } catch (_: Exception) {
                // Keep app shutdown safe if the runtime is already closing.
            }
        }
        worker.shutdown()
        super.onMainDestroy()
    }
}
