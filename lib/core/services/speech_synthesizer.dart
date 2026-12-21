import 'package:flutter/services.dart';

/// Metni sesli okur (cihazın TTS motoru, internet gerekmez). Okuma
/// yapılamazsa sessizce geçer; sesli okuma yalnız bir kolaylık.
abstract interface class SpeechSynthesizer {
  /// [text]'i [languageCode] dilinde okur; okuma bitince döner.
  Future<void> speak(String text, {required String languageCode});

  Future<void> stop();
}

/// Platform kanalıyla Android `TextToSpeech` ve iOS `AVSpeechSynthesizer`
/// (android/.../SpeechSynthesizerChannel.kt, ios/Runner/AppDelegate.swift).
class DeviceSpeechSynthesizer implements SpeechSynthesizer {
  new([MethodChannel? channel])
    : _channel =
          channel ?? const MethodChannel('mobil_arici/speech_synthesizer');

  final MethodChannel _channel;

  @override
  Future<void> speak(String text, {required String languageCode}) async {
    try {
      await _channel.invokeMethod<bool>('speak', {
        'text': text,
        'language': languageCode,
      });
    } on Object {
      // Motor yoksa ya da dil kurulu değilse okumadan geçilir.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on Object {
      // Okuma zaten bitmiş.
    }
  }
}
