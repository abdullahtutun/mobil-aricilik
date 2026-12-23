import 'dart:async';

import 'package:mobil_arici/core/services/speech_recognizer.dart';
import 'package:mobil_arici/core/services/speech_services_provider.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'voice_listen_controller.g.dart';

/// Dinlemenin hâli.
sealed class VoiceListenState {
  const new();
}

/// Dinlemiyor.
final class VoiceIdle extends VoiceListenState {
  const new();
}

/// Dinliyor; [text] o ana kadar duyulan.
final class VoiceListening extends VoiceListenState {
  const new([this.text = '']);

  final String text;
}

/// Dinleme bitti; [text] söylenen.
final class VoiceHeard extends VoiceListenState {
  const new(this.text);

  final String text;
}

/// Dinleme sonuç vermedi.
final class VoiceFailed extends VoiceListenState {
  const new(this.failure);

  final SpeechFailure failure;
}

/// Bir ekranın ([target]) dinlemesi: mikrofona basınca başlar, konuşmacı
/// susunca ya da [stop] ile biter, söylenen [VoiceHeard] olur. Ekran
/// kapanınca süren dinleme bırakılır. Sesli okuma da buradan: dinleme
/// başlarken süren okuma susar.
@riverpod
class VoiceListenController extends _$VoiceListenController {
  StreamSubscription<SpeechTranscript>? _listening;

  @override
  VoiceListenState build(String target) {
    final recognizer = ref.read(speechRecognizerProvider);
    final synthesizer = ref.read(speechSynthesizerProvider);
    ref.onDispose(() {
      final listening = _listening;
      _listening = null;
      if (listening != null) {
        unawaited(listening.cancel());
        unawaited(recognizer.cancel());
      }
      unawaited(synthesizer.stop());
    });
    return const VoiceIdle();
  }

  /// [grammar] dilinde dinlemeye başlar.
  Future<void> start(VoiceGrammar grammar) async {
    await ref.read(speechSynthesizerProvider).stop();
    await _listening?.cancel();
    if (!ref.mounted) return;
    state = const VoiceListening();
    _listening = ref
        .read(speechRecognizerProvider)
        .listen(languageCode: grammar.languageCode, phrases: grammar.hints)
        .listen(
          (transcript) {
            if (!ref.mounted) return;
            final text = transcript.text.trim();
            if (!transcript.isFinal) {
              state = VoiceListening(text);
            } else {
              _listening = null;
              state = text.isEmpty
                  ? const VoiceFailed(SpeechFailure.noMatch)
                  : VoiceHeard(text);
            }
          },
          onError: (Object error) {
            _listening = null;
            if (!ref.mounted) return;
            state = VoiceFailed(
              error is SpeechException ? error.failure : SpeechFailure.failed,
            );
          },
        );
  }

  /// Dinlemeyi bitirir; o ana kadar duyulan söylenen olur.
  Future<void> stop() => ref.read(speechRecognizerProvider).stop();

  /// Dinlemeyi bırakır ve başa döner. Tanıma, aboneliğin bırakılmasını
  /// beklemeden durur; mikrofon açık kalmasın.
  Future<void> cancel() async {
    final listening = _listening;
    final recognizer = ref.read(speechRecognizerProvider);
    _listening = null;
    state = const VoiceIdle();
    if (listening != null) unawaited(listening.cancel());
    await recognizer.cancel();
  }

  /// Sonucu ekran işledi; başa döner.
  void reset() => state = const VoiceIdle();

  /// [text]'i sesli okur.
  Future<void> speak(String text, VoiceGrammar grammar) => ref
      .read(speechSynthesizerProvider)
      .speak(text, languageCode: grammar.languageCode);
}
