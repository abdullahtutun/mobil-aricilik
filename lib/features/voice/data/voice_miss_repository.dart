import 'package:mobil_arici/core/db/local_settings_repository.dart';
import 'package:mobil_arici/features/voice/domain/voice_misses.dart';

/// Asistanın anlayamadığı cümleler; yalnız bu telefonda (`local_settings`),
/// senkronlanmaz. Arıcı isterse Ayarlar'dan geri bildirimle gönderir; sözlük
/// sahadaki gerçek söyleyişlerle böyle büyür.
class VoiceMissRepository {
  const new(this.settings);

  final LocalSettingsRepository settings;

  static const String _key = LocalSettingsRepository.voiceMissesKey;

  Stream<List<String>> watch() =>
      settings.watchJson(_key, _decode).map((list) => list ?? const []);

  Future<List<String>> read() async =>
      await settings.readJson(_key, _decode) ?? const [];

  Future<void> add(String text) async =>
      await _write(addVoiceMiss(await read(), text));

  Future<void> clear() => settings.removeValue(_key);

  Future<void> _write(List<String> misses) =>
      settings.writeJson(_key, {'items': misses});

  static List<String> _decode(Map<String, Object?> json) => [
    for (final item in json['items']! as List<Object?>) item! as String,
  ];
}
