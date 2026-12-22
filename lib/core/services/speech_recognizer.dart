import 'dart:async';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Konuşmanın o ana kadar tanınan metni; `isFinal` ise dinleme bitti.
typedef SpeechTranscript = ({String text, bool isFinal});

/// Tanımanın neden sonuç vermediği.
enum SpeechFailure {
  /// Mikrofon ya da konuşma tanıma izni verilmedi.
  permissionDenied,

  /// Cihazda bu dil için tanıma yok (ör. Türkçe dil paketi inmemiş).
  unavailable,

  /// Konuşma duyulmadı ya da anlaşılmadı.
  noMatch,

  /// Tanıma internet istedi ve bağlantı yok.
  network,
  failed,
}

class SpeechException implements Exception {
  const new(this.failure);

  final SpeechFailure failure;

  @override
  String toString() => 'SpeechException(${failure.name})';
}

/// Konuşmayı metne çevirir. Önce cihazın kendi (internetsiz) tanımasını
/// ister; cihaz bu dilde internetsiz tanıyamıyorsa bir kez sistemin
/// varsayılan tanımasıyla dener.
abstract interface class SpeechRecognizer {
  /// [languageCode] dilinde dinler. Akış ara sonuçları ve son olarak
  /// `isFinal` sonucu verip kapanır; hata [SpeechException] olarak gelir.
  /// [phrases] tanımaya ipucu olan alan sözcükleri (iOS ve yeni Android).
  Stream<SpeechTranscript> listen({
    required String languageCode,
    List<String> phrases,
  });

  /// Dinlemeyi bitirir; o ana kadar tanınan metin son sonuç olur.
  Future<void> stop();

  /// Dinlemeyi bırakır; sonuç gelmez.
  Future<void> cancel();
}

/// speech_to_text ile cihazdaki tanıma servisi (Android'de Google, iOS'ta
/// SFSpeechRecognizer).
class DeviceSpeechRecognizer implements SpeechRecognizer {
  new([SpeechToText? speech]) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  /// Konuşmacı duraksadıktan sonra bu kadar sessizlikte dinleme biter.
  static const pauseFor = Duration(seconds: 3);

  /// Tek komutun en uzun süresi.
  static const listenFor = Duration(seconds: 30);

  StreamController<SpeechTranscript>? _current;
  var _lastText = '';
  var _onDevice = true;

  /// Bu oturumda tanıyıcı "dinliyorum" dedi mi. Önceki oturumun geç gelen
  /// "bitti" durumu ve zaman aşımı hatası yeni oturumu kapatmasın diye,
  /// dinleme başlamadan gelen bu sinyaller yok sayılır.
  var _active = false;

  /// Tanıyıcı hiç sonuç vermezse dinleme bu süre sonunda biter.
  Timer? _watchdog;

  @override
  Stream<SpeechTranscript> listen({
    required String languageCode,
    List<String> phrases = const [],
  }) {
    unawaited(_close());
    final controller = StreamController<SpeechTranscript>();
    _current = controller;
    _lastText = '';
    _onDevice = true;
    _active = false;
    _watchdog?.cancel();
    _watchdog = Timer(listenFor + pauseFor * 2, () {
      if (identical(_current, controller)) {
        _fail(controller, SpeechFailure.noMatch);
        unawaited(_speech.cancel());
      }
    });
    unawaited(_start(controller, languageCode, phrases));
    return controller.stream;
  }

  Future<void> _start(
    StreamController<SpeechTranscript> controller,
    String languageCode,
    List<String> phrases,
  ) async {
    try {
      final ready = await _speech.initialize(
        onError: _onError,
        onStatus: _onStatus,
      );
      if (!ready) {
        return _fail(
          controller,
          await _speech.hasPermission
              ? SpeechFailure.unavailable
              : SpeechFailure.permissionDenied,
        );
      }
      final locale = await _localeFor(languageCode);
      if (locale == null) {
        return _fail(controller, SpeechFailure.unavailable);
      }
      _restarts = 0;
      await _listen(controller, locale, phrases);
    } on Object {
      _fail(controller, SpeechFailure.failed);
    }
  }

  String? _localeId;
  List<String> _phrases = const [];

  /// Bu oturumun "dinliyorum" dediği an; hemen ardından gelen bitiş önceki
  /// oturumdan kalmadır.
  DateTime? _activeSince;

  /// Önceki oturumdan kalan sinyal ya da reddedilen başlatma yüzünden
  /// sessizce yeniden başlatma sayısı.
  var _restarts = 0;
  static const _maxRestarts = 2;

  /// Gerçek "hiç konuşulmadı" bundan önce gelmez ([pauseFor]); daha erken
  /// gelen bitiş önceki oturumdan kalmadır.
  static const _staleWindow = Duration(milliseconds: 1500);

  /// Önceki oturumun tanıyıcısı kapanıp geç sinyalleri düşsün diye
  /// yeni oturumdan önce beklenen.
  static const _settle = Duration(milliseconds: 300);

  Future<void> _listen(
    StreamController<SpeechTranscript> controller,
    String localeId,
    List<String> phrases,
  ) async {
    _localeId = localeId;
    _phrases = phrases;
    _active = false;
    _activeSince = null;
    // Önceki oturum (ör. zaman aşımıyla biten) cihazda hâlâ açık olabilir;
    // açıkken yeni dinleme sessizce reddedilir. Kapat ve geç sinyalleri
    // bekle (kapatılmış oturumun hatalarını eklenti yutar).
    await _speech.cancel();
    await Future<void>.delayed(_settle);
    if (!identical(_current, controller)) return;
    await _speech.listen(
      onResult: _onResult,
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        onDevice: _onDevice,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
        pauseFor: pauseFor,
        listenFor: listenFor,
        contextualPhrases: phrases,
      ),
    );
    // Cihaz "dinliyorum" demediyse başlatmayı reddetti (önceki oturum
    // kapanmamış); yeniden dener.
    if (identical(_current, controller) && !_active) {
      _restartOrFail(controller, SpeechFailure.failed);
    }
  }

  /// Oturum başlar başlamaz bittiyse (önceki oturumun geç sinyali ya da
  /// reddedilen başlatma) sessizce yeniden dinler; değilse [failure].
  void _restartOrFail(
    StreamController<SpeechTranscript> controller,
    SpeechFailure failure,
  ) {
    final since = _activeSince;
    final early =
        since == null || DateTime.now().difference(since) < _staleWindow;
    final localeId = _localeId;
    if (early &&
        _lastText.trim().isEmpty &&
        _restarts < _maxRestarts &&
        localeId != null) {
      _restarts++;
      unawaited(
        _listen(controller, localeId, _phrases).catchError((Object _) {
          _fail(controller, SpeechFailure.failed);
        }),
      );
      return;
    }
    _fail(controller, failure);
  }

  /// Cihazın tanıdığı yerellerden [languageCode] dilinde olanı (`tr_TR`,
  /// `tr-TR`); yoksa null.
  Future<String?> _localeFor(String languageCode) async {
    final locales = await _speech.locales();
    for (final locale in locales) {
      final id = locale.localeId.toLowerCase().replaceAll('-', '_');
      if (id == languageCode || id.startsWith('${languageCode}_')) {
        return locale.localeId;
      }
    }
    return null;
  }

  void _onResult(SpeechRecognitionResult result) {
    final controller = _current;
    if (controller == null || controller.isClosed) return;
    _lastText = result.recognizedWords;
    controller.add((text: _lastText, isFinal: result.finalResult));
    if (result.finalResult) unawaited(_close());
  }

  void _onStatus(String status) {
    if (status == SpeechToText.listeningStatus) {
      if (_current != null && !_active) {
        _active = true;
        _activeSince = DateTime.now();
      }
      return;
    }
    // Bazı cihazlar son sonucu vermeden "done" der; o ana kadarki metin
    // son sonuç olur.
    if (status != SpeechToText.doneStatus || !_active) return;
    final controller = _current;
    if (controller == null || controller.isClosed) return;
    if (_lastText.trim().isEmpty) {
      _restartOrFail(controller, SpeechFailure.noMatch);
    } else {
      controller.add((text: _lastText, isFinal: true));
      unawaited(_close());
    }
  }

  void _onError(SpeechRecognitionError error) {
    final controller = _current;
    if (controller == null || controller.isClosed) return;
    final failure = speechFailureFor(error.errorMsg);
    // Oturum başlamadan gelen hata önceki oturumdan kalmadır.
    if (!_active) return;
    // İnternetsiz tanıma bu dilde yoksa bir kez sistemin tanımasıyla.
    final localeId = _localeId;
    if (_onDevice && failure == SpeechFailure.unavailable && localeId != null) {
      _onDevice = false;
      unawaited(
        _listen(controller, localeId, _phrases).catchError((Object _) {
          _fail(controller, SpeechFailure.failed);
        }),
      );
      return;
    }
    if (failure == SpeechFailure.noMatch && _lastText.trim().isNotEmpty) {
      controller.add((text: _lastText, isFinal: true));
      unawaited(_close());
      return;
    }
    if (failure == SpeechFailure.noMatch || failure == SpeechFailure.failed) {
      return _restartOrFail(controller, failure);
    }
    _fail(controller, failure);
  }

  void _fail(
    StreamController<SpeechTranscript> controller,
    SpeechFailure failure,
  ) {
    if (controller.isClosed) return;
    controller.addError(SpeechException(failure));
    unawaited(_close());
  }

  Future<void> _close() async {
    final controller = _current;
    _current = null;
    _active = false;
    _watchdog?.cancel();
    _watchdog = null;
    if (controller != null && !controller.isClosed) await controller.close();
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() async {
    await _close();
    await _speech.cancel();
  }
}

/// speech_to_text'in platform hata kodunu [SpeechFailure]'a çevirir.
SpeechFailure speechFailureFor(String errorMsg) => switch (errorMsg) {
  'error_no_match' || 'error_speech_timeout' => SpeechFailure.noMatch,
  'error_network' ||
  'error_network_timeout' ||
  'error_server' ||
  'error_server_disconnected' => SpeechFailure.network,
  'error_permission' ||
  'error_insufficient_permissions' => SpeechFailure.permissionDenied,
  'error_language_not_supported' ||
  'error_language_unavailable' ||
  'error_on_device_not_supported' => SpeechFailure.unavailable,
  _ => SpeechFailure.failed,
};
