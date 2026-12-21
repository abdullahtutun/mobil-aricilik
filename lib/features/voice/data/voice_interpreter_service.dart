import 'package:mobil_arici/core/services/pocketbase_app_api.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_server_command.dart';
import 'package:pocketbase/pocketbase.dart';

/// Telefonun kurallarının anlamadığı cümleyi internetle anlar. Yalnız bir
/// yedek: internet yoksa, sunucuda kapalıysa ya da anlamazsa null döner ve
/// asistan "anlayamadım" der. Ağa giden çağrı; ekranlar provider üzerinden.
abstract interface class VoiceInterpreterService {
  Future<VoiceCommand?> interpret({
    required String text,
    required String languageCode,
    required DateTime today,
  });
}

/// `POST /api/app/voice/interpret` (`server/internal/voice`). Cümle
/// sunucuda saklanmaz. Her hata (503 kapalı, 429 sınır, 502, zaman aşımı)
/// null.
class PocketBaseVoiceInterpreterService implements VoiceInterpreterService {
  const new(this._client, {this.timeout = requestTimeout});

  final PocketBase _client;
  final Duration timeout;

  static const path = '/api/app/voice/interpret';

  /// Arıcı cevap bekliyor; uzun sürerse "anlayamadım" daha iyi.
  static const requestTimeout = Duration(seconds: 8);

  @override
  Future<VoiceCommand?> interpret({
    required String text,
    required String languageCode,
    required DateTime today,
  }) async {
    try {
      final response = await sendPocketBaseAppRequest(
        _client,
        path,
        body: {
          'text': text,
          'language': languageCode,
          'today':
              '${today.year.toString().padLeft(4, '0')}-'
              '${today.month.toString().padLeft(2, '0')}-'
              '${today.day.toString().padLeft(2, '0')}',
        },
        timeout: timeout,
      );
      final command = voiceCommandFromServer(response! as Map<String, Object?>);
      return command is UnknownVoiceCommand ? null : command;
    } on Object {
      return null;
    }
  }
}
