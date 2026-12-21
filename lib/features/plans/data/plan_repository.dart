import 'package:mobil_arici/core/db/app_database.dart';
import 'package:mobil_arici/core/db/local_settings_repository.dart';
import 'package:mobil_arici/features/plans/domain/plan_status.dart';

/// Sunucudan son alınan plan durumu, işletme başına; yalnız bu telefonda
/// (`local_settings`), outbox'a yazılmaz ve senkronlanmaz. Çevrimdışıyken
/// ekranlar bunu uygular.
class PlanRepository {
  new(AppDatabase db) : _settings = LocalSettingsRepository(db);

  final LocalSettingsRepository _settings;

  static String statusKey(String orgId) => 'plan_status:$orgId';

  /// Saklanan durum; yoksa ya da okunamıyorsa null.
  Stream<StoredPlanStatus?> watchStatus(String orgId) =>
      _settings.watchJson(statusKey(orgId), StoredPlanStatus.fromJson);

  Future<StoredPlanStatus?> readStatus(String orgId) =>
      _settings.readJson(statusKey(orgId), StoredPlanStatus.fromJson);

  /// Öncekinin yerine yazar.
  Future<void> saveStatus(String orgId, StoredPlanStatus status) =>
      _settings.writeJson(statusKey(orgId), status.toJson());
}
