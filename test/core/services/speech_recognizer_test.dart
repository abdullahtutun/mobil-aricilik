import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/core/services/speech_recognizer.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Android'deki eklenti gibi: tanıyıcı ilk dinlemeden sonra yeniden
/// kullanılır ve yereller yeniden sorulursa servisi kapanır, sonraki
/// dinleme cihaza ulaşmaz.
class _FakeSpeech extends Fake implements SpeechToText {
  SpeechStatusListener? _onStatus;
  var _created = false;
  var _dead = false;
  int localesCalls = 0;
  int started = 0;
  final localeIds = <String?>[];
  final onDevice = <bool>[];

  @override
  bool get isListening => false;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = Duration.zero,
    List<SpeechConfigOption>? options,
  }) async {
    _onStatus = onStatus;
    return true;
  }

  @override
  Future<List<LocaleName>> locales() async {
    localesCalls++;
    if (_created) _dead = true;
    return [LocaleName('tr_TR', 'Türkçe'), LocaleName('en_US', 'English')];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #listen) {
      return super.noSuchMethod(invocation);
    }
    _created = true;
    final options =
        invocation.namedArguments[#listenOptions] as SpeechListenOptions?;
    localeIds.add(options?.localeId);
    onDevice.add(options?.onDevice == true);
    if (!_dead) started++;
    _onStatus!(SpeechToText.listeningStatus);
    return Future<void>.value();
  }

  void silence() => _onStatus!(SpeechToText.doneStatus);
}

void main() {
  test('sessiz biten dinlemeden sonra yeniden dinler', () async {
    final speech = _FakeSpeech();
    final recognizer = DeviceSpeechRecognizer(speech);

    for (final language in ['tr', 'tr', 'en']) {
      final heard = expectLater(
        recognizer.listen(languageCode: language),
        emitsError(
          isA<SpeechException>().having(
            (e) => e.failure,
            'failure',
            SpeechFailure.noMatch,
          ),
        ),
      );
      await pumpEventQueue();
      speech.silence();
      await heard;
    }

    expect(speech.started, 3);
    expect(speech.localesCalls, 1);
    expect(speech.localeIds, ['tr_TR', 'tr_TR', 'en_US']);
  });

  test(
    'internetsiz paketi olmayan dil: internetli tanıma, liste bir kez',
    () async {
      final speech = _FakeSpeech();
      final recognizer = DeviceSpeechRecognizer(speech);

      for (final language in ['fa', 'fa', 'tr']) {
        final heard = expectLater(
          recognizer.listen(languageCode: language),
          emitsError(isA<SpeechException>()),
        );
        await pumpEventQueue();
        speech.silence();
        await heard;
      }

      expect(speech.started, 3);
      expect(speech.localesCalls, 1);
      expect(speech.localeIds, ['fa-IR', 'fa-IR', 'tr_TR']);
      expect(speech.onDevice, [false, false, true]);
    },
  );
}
