package com.tutunsoft.mobilarici

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.UUID

/**
 * Cihazın TTS motoruyla sesli okuma (internet gerekmez). `speak` okuma
 * bitince döner; motor ya da dil yoksa okumadan `false` döner. Dart tarafı:
 * lib/core/services/speech_synthesizer.dart.
 */
class SpeechSynthesizerChannel(context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "mobil_arici/speech_synthesizer")
    private val main = Handler(Looper.getMainLooper())
    private val pending = mutableMapOf<String, MethodChannel.Result>()
    private var ready: Boolean? = null
    private val waiting = mutableListOf<() -> Unit>()
    private val tts: TextToSpeech = TextToSpeech(context.applicationContext) { status ->
        main.post {
            ready = status == TextToSpeech.SUCCESS
            waiting.forEach { it() }
            waiting.clear()
        }
    }

    init {
        tts.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(utteranceId: String) {}

            override fun onDone(utteranceId: String) = finish(utteranceId, true)

            @Deprecated("Deprecated in Java")
            override fun onError(utteranceId: String) = finish(utteranceId, false)

            override fun onStop(utteranceId: String, interrupted: Boolean) =
                finish(utteranceId, false)
        })
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "speak" -> whenReady {
                    speak(
                        call.argument<String>("text") ?: "",
                        call.argument<String>("language") ?: "",
                        result,
                    )
                }
                "stop" -> {
                    tts.stop()
                    finishAll()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun whenReady(action: () -> Unit) {
        if (ready == null) waiting.add(action) else action()
    }

    private fun speak(text: String, language: String, result: MethodChannel.Result) {
        if (ready != true || text.isBlank()) {
            result.success(false)
            return
        }
        val available = tts.setLanguage(Locale.forLanguageTag(language))
        if (available == TextToSpeech.LANG_MISSING_DATA ||
            available == TextToSpeech.LANG_NOT_SUPPORTED
        ) {
            result.success(false)
            return
        }
        val id = UUID.randomUUID().toString()
        pending[id] = result
        if (tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, id) != TextToSpeech.SUCCESS) {
            finish(id, false)
        }
    }

    private fun finish(id: String, done: Boolean) {
        main.post { pending.remove(id)?.success(done) }
    }

    private fun finishAll() {
        val results = pending.values.toList()
        pending.clear()
        results.forEach { it.success(false) }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        finishAll()
        tts.stop()
        tts.shutdown()
    }
}
