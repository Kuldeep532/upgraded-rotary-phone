package com.kuldeep.kittentts

import android.app.AlertDialog
import android.content.Context
import android.content.pm.PackageManager
import android.location.Geocoder
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.accessibility.AccessibilityManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.text.InputType
import android.widget.CheckBox
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.LongBuffer
import java.util.Locale
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger
import java.util.zip.ZipInputStream
import org.json.JSONObject
import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot

/**
 * Offline Kitten TTS 2 Nano Android runtime.
 * Uses the model, voice pack, vocab and CMU/Misaki pronunciation dictionary
 * already bundled with the Godot project. No network access or model download.
 */
class KittenTTSAndroid(godot: Godot) : GodotPlugin(godot) {
    companion object {
        private const val PLUGIN_NAME = "KittenTTSAndroid"
        private const val MODEL_ID = "nano"
        private const val SAMPLE_RATE = 24000
        private const val END_TOKEN = 10L
        private val MODEL_READY = SignalInfo("model_ready", String::class.java)
        private val MODEL_FAILED = SignalInfo("model_failed", String::class.java)
        private val SPEECH_STARTED = SignalInfo("speech_started")
        private val SPEECH_FINISHED = SignalInfo("speech_finished")
        private val SPEECH_FAILED = SignalInfo("speech_failed", String::class.java)
        private val ACCESSIBILITY_SETUP_COMPLETED = SignalInfo("accessibility_setup_completed", String::class.java, String::class.java, Boolean::class.javaPrimitiveType!!)
        private val LOCATION_PERMISSION_RESULT = SignalInfo("location_permission_result", Boolean::class.javaPrimitiveType!!)
        private val LOCATION_UPDATED = SignalInfo("location_updated", String::class.java)
        private const val LOCATION_PERMISSION_REQUEST = 8042
    }

    private val worker = Executors.newSingleThreadExecutor()
    @Volatile private var locationManager: LocationManager? = null
    private val locationHandler = Handler(Looper.getMainLooper())
    private var locationTimeout: Runnable? = null
    private val locationListener = object : LocationListener {
        override fun onLocationChanged(location: Location) {
            locationTimeout?.let { locationHandler.removeCallbacks(it) }
            locationTimeout = null
            stopLocationUpdates()
            val activity = getActivity()
            worker.execute {
                var addressText = ""
                try {
                    if (activity != null && Geocoder.isPresent()) {
                        @Suppress("DEPRECATION")
                        val addresses = Geocoder(activity, Locale.getDefault()).getFromLocation(location.latitude, location.longitude, 1)
                        val address = addresses?.firstOrNull()
                        if (address != null) {
                            addressText = listOf(address.subLocality, address.locality, address.subAdminArea, address.adminArea, address.countryName)
                                .filterNot { it.isNullOrBlank() }.map { it!!.trim() }.distinct().joinToString(", ")
                        }
                    }
                } catch (_: Exception) { addressText = "" }
                val payload = JSONObject().put("latitude", location.latitude).put("longitude", location.longitude)
                    .put("accuracy", location.accuracy.toDouble()).put("timestamp", location.time)
                    .put("provider", location.provider ?: "device").put("address", addressText).toString()
                locationHandler.post { emitSignal(LOCATION_UPDATED.name, payload) }
            }
        }
        override fun onProviderEnabled(provider: String) {}
        override fun onProviderDisabled(provider: String) {
            emitSignal(LOCATION_UPDATED.name, JSONObject().put("error", "LOCATION_UNAVAILABLE").toString())
        }
        @Suppress("DEPRECATION")
        override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
    }
    private val ortEnvironment: OrtEnvironment by lazy { OrtEnvironment.getEnvironment() }
    private val generation = AtomicInteger(0)
    @Volatile private var nanoSession: OrtSession? = null
    @Volatile private var modelDescription = ""
    @Volatile private var loadInProgress = false
    @Volatile private var vocab: Map<String, Long> = emptyMap()
    @Volatile private var pronunciations: Map<String, String> = emptyMap()
    @Volatile private var voicePacks: Map<String, FloatArray> = emptyMap()
    @Volatile private var audioTrack: AudioTrack? = null

    @UsedByGodot
    fun showAccessibilitySetup(initialName: String, initialAvatar: String, readerEnabled: Boolean) {
        val activity = getActivity() ?: return
        activity.runOnUiThread {
            val content = LinearLayout(activity).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(48, 24, 48, 12)
            }
            val intro = TextView(activity).apply {
                text = "Use your phone screen reader to complete this profile. TalkBack reads each item. Double-tap to activate the focused item."
                textSize = 17f
            }
            content.addView(intro)
            val nameInput = EditText(activity).apply {
                hint = "Player name (optional)"
                inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_WORDS
                setText(initialName)
                contentDescription = "Player name, optional"
                minHeight = 56
            }
            content.addView(TextView(activity).apply { text = "Your player name"; textSize = 17f })
            content.addView(nameInput)
            val reader = CheckBox(activity).apply {
                text = "Enable Screen Reader Mode in the game"
                isChecked = readerEnabled
                contentDescription = "Enable spoken game guidance and labelled controls. This does not switch TalkBack on or off."
                minHeight = 64
            }
            content.addView(reader)
            val dialog = AlertDialog.Builder(activity)
                .setTitle("Jungle Survival profile setup")
                .setView(content)
                .setCancelable(false)
                .setPositiveButton("Continue", null)
                .create()
            dialog.setOnShowListener {
                dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
                    emitSignal(ACCESSIBILITY_SETUP_COMPLETED.name, nameInput.text.toString(), "male", reader.isChecked)
                    dialog.dismiss()
                }
            }
            dialog.show()
        }
    }

    /** Request one current device location. Nothing is uploaded or stored by this plugin. */
    @UsedByGodot
    fun requestCurrentLocation() {
        val activity = getActivity() ?: return
        val fineGranted = activity.checkSelfPermission(android.Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarseGranted = activity.checkSelfPermission(android.Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (fineGranted || coarseGranted) {
            emitSignal(LOCATION_PERMISSION_RESULT.name, true)
            requestSingleLocation()
        } else {
            activity.requestPermissions(arrayOf(android.Manifest.permission.ACCESS_FINE_LOCATION, android.Manifest.permission.ACCESS_COARSE_LOCATION), LOCATION_PERMISSION_REQUEST)
        }
    }

    private fun requestSingleLocation() {
        val activity = getActivity() ?: return
        try {
            val manager = activity.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
            if (manager == null) {
                emitSignal(LOCATION_UPDATED.name, JSONObject().put("error", "LOCATION_UNAVAILABLE").toString())
                return
            }
            locationManager = manager
            val provider = when {
                manager.isProviderEnabled(LocationManager.GPS_PROVIDER) -> LocationManager.GPS_PROVIDER
                manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER) -> LocationManager.NETWORK_PROVIDER
                else -> null
            }
            if (provider == null) {
                emitSignal(LOCATION_UPDATED.name, JSONObject().put("error", "LOCATION_UNAVAILABLE").toString())
                return
            }
            manager.requestSingleUpdate(provider, locationListener, Looper.getMainLooper())
            locationTimeout?.let { locationHandler.removeCallbacks(it) }
            locationTimeout = Runnable {
                stopLocationUpdates()
                emitSignal(LOCATION_UPDATED.name, JSONObject().put("error", "LOCATION_TIMEOUT").toString())
            }
            locationHandler.postDelayed(locationTimeout!!, 20000L)
        } catch (_: SecurityException) {
            emitSignal(LOCATION_UPDATED.name, JSONObject().put("error", "LOCATION_PERMISSION_REQUIRED").toString())
        } catch (_: Exception) {
            emitSignal(LOCATION_UPDATED.name, JSONObject().put("error", "LOCATION_UNAVAILABLE").toString())
        }
    }

    @UsedByGodot
    fun stopLocationUpdates() {
        locationTimeout?.let { locationHandler.removeCallbacks(it) }
        locationTimeout = null
        try { locationManager?.removeUpdates(locationListener) } catch (_: Exception) {}
    }

    override fun onMainRequestPermissionsResult(requestCode: Int, permissions: Array<out String>?, grantResults: IntArray?) {
        super.onMainRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == LOCATION_PERMISSION_REQUEST) {
            val granted = grantResults?.any { it == PackageManager.PERMISSION_GRANTED } == true
            emitSignal(LOCATION_PERMISSION_RESULT.name, granted)
            if (granted) requestSingleLocation()
        }
    }

    /** Detect Android TalkBack without changing or disabling the system service. */
    @UsedByGodot
    fun isTalkBackEnabled(): Boolean {
        val activity = getActivity() ?: return false
        val manager = activity.getSystemService(Context.ACCESSIBILITY_SERVICE) as? AccessibilityManager ?: return false
        return manager.isEnabled && manager.isTouchExplorationEnabled
    }

    override fun getPluginName(): String = PLUGIN_NAME
    override fun getPluginSignals(): MutableSet<SignalInfo> = mutableSetOf(
        MODEL_READY, MODEL_FAILED, SPEECH_STARTED, SPEECH_FINISHED, SPEECH_FAILED,
        ACCESSIBILITY_SETUP_COMPLETED,
        LOCATION_PERMISSION_RESULT,
        LOCATION_UPDATED
    )

    /** Load all local assets. Voice and lexicon data are read once and kept in memory. */
    @UsedByGodot
    fun loadModel(modelPath: String, voicesPath: String, vocabPath: String, lexiconPath: String): Boolean {
        if (loadInProgress || nanoSession != null) return false
        val modelFile = File(modelPath)
        val voicesFile = File(voicesPath)
        val vocabFile = File(vocabPath)
        val lexiconFile = File(lexiconPath)
        if (!modelFile.isFile || !voicesFile.isFile || !vocabFile.isFile || !lexiconFile.isFile) {
            emitSignal(MODEL_FAILED.name, "Some bundled Nano voice files are missing.")
            return false
        }
        loadInProgress = true
        worker.execute {
            try {
                val parsedVocab = readStringLongMap(vocabFile.readText(Charsets.UTF_8))
                val parsedLexicon = readStringStringMap(lexiconFile.readText(Charsets.UTF_8))
                val parsedVoices = readVoicePacks(voicesFile)
                require(parsedVocab.containsKey("ə") && parsedVocab.containsKey(",")) {
                    "The Nano pronunciation vocabulary is incomplete."
                }
                require(listOf("eleanor", "martha", "serena", "iris", "grace", "edith", "otis", "vincent", "max", "danny")
                    .all { parsedVoices.containsKey(it) }) { "The ten Nano voice embeddings are incomplete." }
                vocab = parsedVocab
                pronunciations = parsedLexicon
                voicePacks = parsedVoices
                val options = OrtSession.SessionOptions()
                options.setIntraOpNumThreads(2)
                options.setInterOpNumThreads(1)
                nanoSession = ortEnvironment.createSession(modelFile.absolutePath, options)
                modelDescription = describeSession(nanoSession!!)
                emitSignal(MODEL_READY.name, modelDescription)
            } catch (error: Exception) {
                emitSignal(MODEL_FAILED.name, "The Nano voice engine could not be prepared: ${error.message ?: "unknown error"}")
            } finally {
                loadInProgress = false
            }
        }
        return true
    }

    @UsedByGodot
    fun isModelReady(): Boolean = nanoSession != null && vocab.isNotEmpty() && voicePacks.isNotEmpty()

    @UsedByGodot
    fun getModelDescription(): String = modelDescription

    @UsedByGodot
    fun getSampleRate(): Int = SAMPLE_RATE

    /** Queues speech synthesis and playback. Returns immediately after accepting the request. */
    @UsedByGodot
    fun synthesizeText(text: String, voiceName: String, speed: Double, modelId: String): Boolean {
        if (modelId != MODEL_ID || text.isBlank() || !isModelReady()) {
            emitSignal(SPEECH_FAILED.name, "The Nano voice engine is not ready.")
            return false
        }
        val request = generation.incrementAndGet()
        worker.execute {
            try {
                val voiceKey = voiceName.trim().lowercase(Locale.ROOT)
                if (!voicePacks.containsKey(voiceKey)) {
                    emitSignal(SPEECH_FAILED.name, "The selected Nano voice is unavailable.")
                    return@execute
                }
                val chunks = splitSentences(text)
                if (chunks.isEmpty()) {
                    emitSignal(SPEECH_FAILED.name, "There is no readable text to speak.")
                    return@execute
                }
                emitSignal(SPEECH_STARTED.name)
                var first = true
                for (chunk in chunks) {
                    if (request != generation.get()) return@execute
                    val phonemes = phonemize(chunk)
                    if (phonemes.isBlank()) {
                        emitSignal(SPEECH_FAILED.name, "A word in this line has no pronunciation in the bundled English dictionary.")
                        return@execute
                    }
                    val waveform = synthesizeChunk(phonemes, voiceKey, speed.toFloat(), first)
                    first = false
                    if (request != generation.get()) return@execute
                    playWaveform(waveform, request)
                    if (request != generation.get()) return@execute
                    playSilence((SAMPLE_RATE * 0.15).toInt(), request)
                }
                if (request == generation.get()) emitSignal(SPEECH_FINISHED.name)
            } catch (error: Exception) {
                if (request == generation.get()) {
                    stopAudio()
                    emitSignal(SPEECH_FAILED.name, "The Nano voice could not finish speaking: ${error.message ?: "unknown error"}")
                }
            }
        }
        return true
    }

    @UsedByGodot
    fun stopSpeech() {
        generation.incrementAndGet()
        stopAudio()
    }

    private fun splitSentences(text: String): List<String> {
        val sentences = text.replace(Regex("\\s+"), " ").trim()
            .split(Regex("(?<=[.!?])\\s+"))
            .map { it.trim() }.filter { it.isNotEmpty() }
        val chunks = ArrayList<String>()
        for (sentence in sentences) {
            if (sentence.length <= 340) {
                chunks.add(sentence)
                continue
            }
            var current = StringBuilder()
            for (word in sentence.split(" ")) {
                if (current.isNotEmpty() && current.length + word.length + 1 > 340) {
                    chunks.add(current.toString())
                    current = StringBuilder()
                }
                if (current.isNotEmpty()) current.append(' ')
                current.append(word)
            }
            if (current.isNotEmpty()) chunks.add(current.toString())
        }
        return chunks
    }

    /**
     * Uses the bundled CMU/Misaki lexicon. Unknown words are reported rather than
     * guessed, so the model never receives fabricated phoneme IDs.
     */
    private fun phonemize(text: String): String {
        val spokenText = expandNumbers(text)
            .replace("&", " and ")
            .replace(Regex("[-–—]"), " ")
            .replace(Regex("[\\\"“”‘’()\\[\\]{}]"), " ")
        val words = Regex("[A-Za-z]+(?:'[A-Za-z]+)?|[,.!?;:]").findAll(spokenText).map { it.value }.toList()
        val out = StringBuilder()
        val letterNames = mapOf(
            'a' to "ay", 'b' to "bee", 'c' to "see", 'd' to "dee",
            'e' to "ee", 'f' to "ef", 'g' to "gee", 'h' to "aitch",
            'i' to "eye", 'j' to "jay", 'k' to "kay", 'l' to "el",
            'm' to "em", 'n' to "en", 'o' to "oh", 'p' to "pee",
            'q' to "cue", 'r' to "are", 's' to "ess", 't' to "tee",
            'u' to "you", 'v' to "vee", 'w' to "double you",
            'x' to "ex", 'y' to "why", 'z' to "zee"
        )
        for (word in words) {
            if (word.length == 1 && word[0] in ".,!?;:") {
                val punctuation = if (word == ":" || word == ";") "," else word
                if (vocab.containsKey(punctuation)) out.append(punctuation)
                continue
            }
            val key = word.lowercase(Locale.ROOT)
            val pronunciation = pronunciations[key]
            if (pronunciation != null) {
                for (symbol in pronunciation) {
                    if (vocab.containsKey(symbol.toString())) out.append(symbol)
                }
                out.append(' ')
            } else {
                // The BART fallback is not packaged as an Android ONNX model.
                // Spell an unknown name instead of silently dropping it.
                for (letter in key.filter { it.isLetter() }) {
                    val name = letterNames[letter] ?: continue
                    val letterPronunciation = pronunciations[name] ?: continue
                    for (symbol in letterPronunciation) {
                        if (vocab.containsKey(symbol.toString())) out.append(symbol)
                    }
                    out.append(' ')
                }
            }
        }
        return out.toString().trim()
    }

    private fun expandNumbers(text: String): String {
        val withPercent = Regex("\\b(\\d{1,6})\\s*%").replace(text) {
            numberToWords(it.groupValues[1].toInt()) + " percent"
        }
        return Regex("\\b\\d{1,6}\\b").replace(withPercent) {
            numberToWords(it.value.toInt())
        }
    }

    private fun numberToWords(value: Int): String {
        val small = listOf(
            "zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
            "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen",
            "seventeen", "eighteen", "nineteen"
        )
        val tens = listOf("", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety")
        if (value < 20) return small[value]
        if (value < 100) return tens[value / 10] + if (value % 10 == 0) "" else " " + small[value % 10]
        if (value < 1000) return small[value / 100] + " hundred" +
            if (value % 100 == 0) "" else " " + numberToWords(value % 100)
        if (value < 1_000_000) return numberToWords(value / 1000) + " thousand" +
            if (value % 1000 == 0) "" else " " + numberToWords(value % 1000)
        return value.toString()
    }

    private fun synthesizeChunk(phonemes: String, voice: String, speed: Float, keepStart: Boolean): FloatArray {
        val ids = ArrayList<Long>()
        ids.add(0L)
        for (symbol in phonemes) {
            val id = vocab[symbol.toString()] ?: continue
            ids.add(id)
        }
        ids.add(END_TOKEN)
        ids.add(0L)
        require(ids.size > 2) { "No supported phoneme tokens were found." }

        val pack = voicePacks[voice] ?: error("Voice embedding is missing.")
        val styleRow = minOf(ids.size - 1, 509)
        val style = FloatArray(256) { index -> pack[styleRow * 256 + index] }
        val input = OnnxTensor.createTensor(
            ortEnvironment,
            LongBuffer.wrap(ids.toLongArray()),
            longArrayOf(1, ids.size.toLong())
        )
        val styleTensor = OnnxTensor.createTensor(
            ortEnvironment,
            java.nio.FloatBuffer.wrap(style),
            longArrayOf(1, 256)
        )
        val speedTensor = OnnxTensor.createTensor(
            ortEnvironment,
            java.nio.FloatBuffer.wrap(floatArrayOf(speed.coerceIn(0.7f, 1.3f))),
            longArrayOf(1)
        )
        input.use { inputTensor ->
            styleTensor.use { voiceTensor ->
                speedTensor.use { speedValue ->
                    val result = nanoSession!!.run(
                        mapOf("input_ids" to inputTensor, "style" to voiceTensor, "speed" to speedValue)
                    )
                    result.use { output ->
                        val wav = flattenFloats(output[0].value)
                        val durations = flattenLongs(output[1].value)
                        val total = durations.sum().coerceAtLeast(1L).toInt()
                        val samplesPerFrame = maxOf(1, wav.size / total)
                        val lead = if (keepStart) 0 else maxOf(0, durations.firstOrNull()?.toInt()?.minus(1) ?: 0) * samplesPerFrame
                        val trail = maxOf(0, durations.lastOrNull()?.toInt()?.minus(1) ?: 0) * samplesPerFrame
                        val end = if (trail > 0) wav.size - trail else wav.size
                        val start = lead.coerceAtMost(end)
                        val clipped = wav.copyOfRange(start, end.coerceAtLeast(start)).map { it.coerceIn(-1f, 1f) }.toFloatArray()
                        val fade = minOf(120, clipped.size / 8)
                        for (i in 0 until fade) {
                            clipped[i] *= i.toFloat() / fade.toFloat()
                            clipped[clipped.lastIndex - i] *= i.toFloat() / fade.toFloat()
                        }
                        return clipped
                    }
                }
            }
        }
    }

    private fun playWaveform(samples: FloatArray, request: Int) {
        if (samples.isEmpty() || request != generation.get()) return
        val minBuffer = AudioTrack.getMinBufferSize(
            SAMPLE_RATE, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT
        )
        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build()
            )
            .setAudioFormat(
                AudioFormat.Builder().setSampleRate(SAMPLE_RATE)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT).build()
            )
            .setBufferSizeInBytes(maxOf(minBuffer, 4096))
            .setTransferMode(AudioTrack.MODE_STREAM)
            .build()
        audioTrack = track
        val pcm = ShortArray(samples.size) { i -> (samples[i] * 32767f).toInt().coerceIn(-32768, 32767).toShort() }
        track.play()
        var offset = 0
        while (offset < pcm.size && request == generation.get()) {
            val written = track.write(pcm, offset, minOf(2048, pcm.size - offset))
            if (written <= 0) error("Android audio playback stopped unexpectedly.")
            offset += written
        }
        if (request == generation.get()) {
            while (track.playState == AudioTrack.PLAYSTATE_PLAYING && track.playbackHeadPosition.toLong() < pcm.size.toLong()) {
                Thread.sleep(10)
            }
        }
        try { track.stop() } catch (_: Exception) {}
        track.release()
        if (audioTrack === track) audioTrack = null
    }

    private fun playSilence(sampleCount: Int, request: Int) {
        if (request != generation.get() || sampleCount <= 0) return
        val silence = FloatArray(sampleCount)
        playWaveform(silence, request)
    }

    private fun stopAudio() {
        try { audioTrack?.pause(); audioTrack?.flush(); audioTrack?.stop() } catch (_: Exception) {}
    }

    private fun readVoicePacks(file: File): Map<String, FloatArray> {
        val result = HashMap<String, FloatArray>()
        ZipInputStream(file.inputStream().buffered()).use { zip ->
            while (true) {
                val entry = zip.nextEntry ?: break
                if (!entry.isDirectory && entry.name.endsWith(".npy")) {
                    val name = entry.name.substringAfterLast('/').removeSuffix(".npy").lowercase(Locale.ROOT)
                    val bytes = zip.readBytes()
                    result[name] = parseNpyFloatArray(bytes)
                }
                zip.closeEntry()
            }
        }
        return result
    }

    private fun parseNpyFloatArray(bytes: ByteArray): FloatArray {
        require(bytes.size > 12 && bytes[0] == 0x93.toByte()) { "Invalid voice embedding file." }
        val major = bytes[6].toInt() and 0xff
        val headerLength = if (major <= 1) {
            (bytes[8].toInt() and 0xff) or ((bytes[9].toInt() and 0xff) shl 8)
        } else {
            ByteBuffer.wrap(bytes, 8, 4).order(ByteOrder.LITTLE_ENDIAN).int
        }
        val headerStart = if (major <= 1) 10 else 12
        val header = String(bytes, headerStart, headerLength, Charsets.US_ASCII)
        require(header.contains("'<f4'") || header.contains("\"<f4\"") || header.contains("'<f4'")) {
            "Unsupported voice embedding format."
        }
        val shapeMatch = Regex("'shape':\\s*\\((\\d+),\\s*(\\d+)\\)").find(header)
            ?: Regex("\"shape\":\\s*\\[(\\d+),\\s*(\\d+)\\]").find(header)
            ?: error("Voice embedding dimensions are invalid.")
        val rows = shapeMatch.groupValues[1].toInt()
        val columns = shapeMatch.groupValues[2].toInt()
        require(rows == 510 && columns == 256) { "Voice embedding dimensions do not match Nano." }
        val offset = headerStart + headerLength
        val count = rows * columns
        require(bytes.size >= offset + count * 4) { "Voice embedding data is incomplete." }
        val buffer = ByteBuffer.wrap(bytes, offset, count * 4).order(ByteOrder.LITTLE_ENDIAN)
        return FloatArray(count) { buffer.float }
    }

    private fun readStringLongMap(json: String): Map<String, Long> {
        val objectValue = JSONObject(json)
        val result = HashMap<String, Long>()
        val keys = objectValue.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            result[key] = objectValue.getLong(key)
        }
        return result
    }

    private fun readStringStringMap(json: String): Map<String, String> {
        val objectValue = JSONObject(json)
        val result = HashMap<String, String>()
        val keys = objectValue.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            result[key.lowercase(Locale.ROOT)] = objectValue.getString(key)
        }
        return result
    }

    private fun flattenFloats(value: Any?): FloatArray = when (value) {
        is FloatArray -> value
        is Array<*> -> value.flatMap { flattenFloats(it).asIterable() }.toFloatArray()
        else -> error("Nano returned an unsupported audio output.")
    }

    private fun flattenLongs(value: Any?): LongArray = when (value) {
        is LongArray -> value
        is Array<*> -> value.flatMap { flattenLongs(it).asIterable() }.toLongArray()
        else -> error("Nano returned unsupported duration data.")
    }

    private fun describeSession(session: OrtSession): String {
        val inputs = session.inputInfo.entries.joinToString("; ") { (name, value) -> "$name: ${value.info}" }
        val outputs = session.outputInfo.entries.joinToString("; ") { (name, value) -> "$name: ${value.info}" }
        return "model=nano; sample_rate=$SAMPLE_RATE; inputs=[$inputs]; outputs=[$outputs]"
    }

    override fun onMainDestroy() {
        stopLocationUpdates()
        stopSpeech()
        worker.execute {
            try { nanoSession?.close(); nanoSession = null } catch (_: Exception) {}
        }
        worker.shutdown()
        super.onMainDestroy()
    }
}
