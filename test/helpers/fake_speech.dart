import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:mobil_arici/core/services/speech_recognizer.dart';
import 'package:mobil_arici/core/services/speech_services_provider.dart';
import 'package:mobil_arici/core/services/speech_synthesizer.dart';
import 'package:mobil_arici/features/voice/data/voice_interpreter_service.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';

/// Sahte konuşma tanıma: [listen] açık kalır; test [say] ile duyulanı,
/// [fail] ile hatayı verir. [stop] o ana kadar duyulanı son sonuç yapar.
class FakeSpeechRecognizer implements SpeechRecognizer {
  StreamController<SpeechTranscript>? _current;
  var _heard = '';

  /// Dinlenen dil kodları, sırayla.
  final languages = <String>[];

  bool get listening => _current != null;

  @override
  Stream<SpeechTranscript> listen({
    required String languageCode,
    List<String> phrases = const [],
  }) {
    languages.add(languageCode);
    _heard = '';
    final controller = StreamController<SpeechTranscript>();
    _current = controller;
    return controller.stream;
  }

  /// [text] duyuldu; [isFinal] ise dinleme biter.
  void say(String text, {bool isFinal = true}) {
    final controller = _current;
    if (controller == null) throw StateError('dinlemiyor');
    _heard = text;
    controller.add((text: text, isFinal: isFinal));
    if (isFinal) _close();
  }

  void fail(SpeechFailure failure) {
    _current?.addError(SpeechException(failure));
    _close();
  }

  void _close() {
    unawaited(_current?.close());
    _current = null;
  }

  @override
  Future<void> stop() async {
    if (_current == null) return;
    say(_heard);
  }

  @override
  Future<void> cancel() async => _close();
}

/// Sahte sesli okuma: okunanlar [spoken]'da.
class FakeSpeechSynthesizer implements SpeechSynthesizer {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {required String languageCode}) async =>
      spoken.add(text);

  @override
  Future<void> stop() async {}
}

/// Sahte internetle anlama: [answer] döner (varsayılan null: anlamadı);
/// sorulan cümleler [asked]'da.
class FakeVoiceInterpreter implements VoiceInterpreterService {
  VoiceCommand? answer;
  final asked = <String>[];

  @override
  Future<VoiceCommand?> interpret({
    required String text,
    required String languageCode,
    required DateTime today,
  }) async {
    asked.add(text);
    return answer;
  }
}

class FakeSpeech {
  final recognizer = FakeSpeechRecognizer();
  final synthesizer = FakeSpeechSynthesizer();
  final interpreter = FakeVoiceInterpreter();

  List<Override> get overrides => [
    speechRecognizerProvider.overrideWithValue(recognizer),
    speechSynthesizerProvider.overrideWithValue(synthesizer),
    voiceInterpreterServiceProvider.overrideWithValue(interpreter),
  ];
}
