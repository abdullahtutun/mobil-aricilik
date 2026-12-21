import 'package:mobil_arici/core/db/local_settings_provider.dart';
import 'package:mobil_arici/core/services/pocketbase_client_provider.dart';
import 'package:mobil_arici/features/voice/data/voice_interpreter_service.dart';
import 'package:mobil_arici/features/voice/data/voice_miss_repository.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'voice_session_providers.g.dart';

/// Ellerin serbest olduğu muayene: açıkken her kovanın formu açılınca
/// kendiliğinden dinler, "kaydet" ya da "sıradaki" deyince kaydedip turda
/// sonraki kovana geçer. Kovandan kovana sürer; "dur" deyince, tur bitince
/// ya da arıcı kapatınca kapanır. Uygulama açık kaldığı sürece yaşar.
@Riverpod(keepAlive: true)
class VoiceHandsFree extends _$VoiceHandsFree {
  @override
  bool build() => false;

  // Riverpod Notifier'da setter yerine yöntem: çağıran yer okunaklı kalsın.
  // ignore: use_setters_to_change_properties
  void setEnabled({required bool enabled}) => state = enabled;
}

/// Kulaklık ya da ses tuşuyla sesli komut istendi; her basışta artar.
/// Açık "Sesle doldur" çubuğu dinler, yoksa asistan açılır
/// (`VoiceHotkeyScope`).
@Riverpod(keepAlive: true)
class VoiceHotkeyPresses extends _$VoiceHotkeyPresses {
  @override
  int build() => 0;

  void press() => state++;
}

/// Ekranda açık "Sesle doldur" çubukları (kovan kimlikleri); tuşa
/// basılınca asistan yerine onlar dinler.
@Riverpod(keepAlive: true)
class VoiceFillTargets extends _$VoiceFillTargets {
  @override
  Set<String> build() => const {};

  void add(String hiveId) => state = {...state, hiveId};

  void remove(String hiveId) => state = {...state}..remove(hiveId);
}

/// "Tuşla sesli komut" ayarı (bu telefonun).
@Riverpod(keepAlive: true)
Stream<bool> voiceHotkeyEnabled(Ref ref) =>
    ref.watch(localSettingsRepositoryProvider).watchVoiceHotkey();

/// Sesli asistanın ilk açılış ipuçları görüldü (bu telefonda).
@Riverpod(keepAlive: true)
Stream<bool> voiceTipsSeen(Ref ref) =>
    ref.watch(localSettingsRepositoryProvider).watchVoiceTipsSeen();

@Riverpod(keepAlive: true)
VoiceMissRepository voiceMissRepository(Ref ref) =>
    VoiceMissRepository(ref.watch(localSettingsRepositoryProvider));

/// Asistanın anlayamadığı cümleler (bu telefonda, en yeni önce).
@riverpod
Stream<List<String>> voiceMisses(Ref ref) =>
    ref.watch(voiceMissRepositoryProvider).watch();

/// Bir cümlede söylenen komutlardan henüz açılmayanlar ("5'e şurup, bir de
/// yarın ilaç hatırlat"da görev). İlki açılınca burada bekler; asistan
/// yeniden açılınca sıradakiyle başlar. Uygulama açık kaldığı sürece yaşar.
@Riverpod(keepAlive: true)
class VoicePendingCommands extends _$VoicePendingCommands {
  @override
  List<VoiceUtterance> build() => const [];

  // Notifier'da setter yerine yöntem: çağıran yer okunaklı kalsın.
  // ignore: use_setters_to_change_properties
  void replace(List<VoiceUtterance> commands) => state = commands;

  /// Sıradakini verir ve listeden çıkarır; yoksa null.
  VoiceUtterance? take() {
    if (state.isEmpty) return null;
    final next = state.first;
    state = state.skip(1).toList();
    return next;
  }
}

/// İnternetle anlama (telefonun kuralları anlamayınca).
@Riverpod(keepAlive: true)
VoiceInterpreterService voiceInterpreterService(Ref ref) =>
    PocketBaseVoiceInterpreterService(ref.watch(pocketbaseClientProvider));
