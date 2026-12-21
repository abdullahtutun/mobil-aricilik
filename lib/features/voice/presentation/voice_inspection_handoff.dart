import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'voice_inspection_handoff.g.dart';

/// Sesli asistandan muayene formuna geçen söylenenler, kovana göre. Asistan
/// formu açmadan önce yazar; form açılırken alır ve taslağa işler, kayıt
/// yazılmaz.
@Riverpod(keepAlive: true)
class VoiceInspectionHandoff extends _$VoiceInspectionHandoff {
  @override
  Map<String, VoiceInspection> build() => const {};

  void put(String hiveId, VoiceInspection inspection) =>
      state = {...state, hiveId: inspection};

  /// [hiveId] için bekleyeni verir ve siler; yoksa null.
  VoiceInspection? take(String hiveId) {
    final inspection = state[hiveId];
    if (inspection != null) state = {...state}..remove(hiveId);
    return inspection;
  }
}
