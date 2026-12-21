import 'package:drift/drift.dart';
import 'package:mobil_arici/core/db/app_database.dart';
import 'package:mobil_arici/core/db/base_repository.dart';
import 'package:mobil_arici/core/utils/uuid.dart';
import 'package:mobil_arici/features/hives/data/hive_location_repository.dart';
import 'package:mobil_arici/features/hives/data/hive_status_event_repository.dart';
import 'package:mobil_arici/features/hives/domain/hive.dart';
import 'package:mobil_arici/features/hives/domain/hive_location_entry.dart';
import 'package:mobil_arici/features/hives/domain/hive_status_conflict.dart';
import 'package:mobil_arici/features/hives/domain/hive_status_event.dart';
import 'package:mobil_arici/features/tasks/data/task_repository.dart';

/// Bir taşıma: kovanın yeni hâli, geldiği arılık ve yazılan geçmiş kaydı.
/// Geri almak için [HiveRepository.undoMove]'a verilir.
typedef HiveMove = ({Hive hive, String fromApiaryId, HiveLocationEntry entry});

/// Kovanlar; durum kaydı, son yazan kazanır. Oluşturma ve taşıma arılık
/// geçmişini ([HiveLocationRepository]), durum değişikliği yaşam döngüsü
/// olayını ([HiveStatusEventRepository]) aynı transaction'da yazar.
///
/// [aksReminders] açıksa (TR, `RegionFeatures.aks`) aktif kovan sayısını
/// ya da kovanın arılığını değiştiren her yazma "AKS'de güncellemeyi
/// unutma" görevini ([TaskRepository.remindAksUpdate]) aynı transaction'da
/// açar.
class HiveRepository extends BaseRepository<$HivesTable, Hive> {
  new(super.db, {super.clock, this.aksReminders = false});

  final bool aksReminders;

  late final _locations = HiveLocationRepository(db, clock: clock);
  late final _tasks = TaskRepository(db, clock: clock);
  late final _statusEvents = HiveStatusEventRepository(db, clock: clock);

  @override
  $HivesTable get table => db.hives;

  @override
  Insertable<Hive> toInsertable(Hive record) => record.toInsertable();

  /// İşletmenin kovanları, numaraya göre (metin sırası).
  Stream<List<Hive>> watchAll(String orgId) => watchWhere(
    (t) => t.orgId.equals(orgId),
    orderBy: [(t) => OrderingTerm.asc(t.number)],
  );

  /// Arılıktaki kovanlar, numaraya göre (metin sırası).
  Stream<List<Hive>> watchByApiary(String apiaryId) => watchWhere(
    (t) => t.apiaryId.equals(apiaryId),
    orderBy: [(t) => OrderingTerm.asc(t.number)],
  );

  /// İşletmenin aktif (silinmemiş) kovan sayısı; kovanlar değişince
  /// yeniden yayar. Başvuru öncesi kontrol bunu AKS'deki beyanla
  /// karşılaştırır.
  Stream<int> watchActiveCount(String orgId) {
    final count = table.id.count();
    final query = db.selectOnly(table)
      ..addColumns([count])
      ..where(
        table.orgId.equals(orgId) &
            table.deletedAt.isNull() &
            table.status.equalsValue(HiveStatus.active),
      );
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  /// İşletmenin kovanları (her durumda); okuma anında.
  Future<List<Hive>> findAll(String orgId) =>
      selectWhere((t) => t.orgId.equals(orgId)).get();

  /// [apiaryId] arılığının kovanları; okuma anında.
  Future<List<Hive>> findByApiary(String apiaryId) =>
      selectWhere((t) => t.apiaryId.equals(apiaryId)).get();

  /// İşletmede [tagCode] etiketli kovan; yoksa ya da silinmişse null.
  Future<Hive?> findByTagCode({
    required String orgId,
    required String tagCode,
  }) => (selectWhere(
    (t) => t.orgId.equals(orgId) & t.tagCode.equals(tagCode),
  )..limit(1)).getSingleOrNull();

  /// Kovanı oluşturur ve [apiaryId] arılığına geldiğini geçmişe yazar;
  /// ikisi tek transaction'da.
  Future<Hive> create({
    required String orgId,
    required String number,
    required HiveType type,
    required String apiaryId,
    HiveStatus status = HiveStatus.active,
    String? tagCode,
    String? queenId,
    int boxCount = 1,
    int? frameCount,
    HiveSource? source,
    String? marking,
  }) => db.transaction(() async {
    final at = now();
    final hive = await insertRecord(
      Hive(
        id: generateId(),
        orgId: orgId,
        number: number,
        type: type,
        apiaryId: apiaryId,
        status: status,
        tagCode: tagCode,
        queenId: queenId,
        boxCount: boxCount,
        frameCount: frameCount,
        source: source,
        marking: marking,
        createdAt: at,
        updatedAt: at,
      ),
    );
    await _locations.add(
      orgId: orgId,
      hiveId: hive.id,
      apiaryId: apiaryId,
      movedAt: at,
    );
    if (status == HiveStatus.active) await _remindAks(orgId);
    return hive;
  });

  /// [numbers] sırasıyla aynı tip ve kaynakta aktif kovanlar; hepsi ya da
  /// hiçbiri yazılır.
  Future<List<Hive>> createMany({
    required String orgId,
    required String apiaryId,
    required List<String> numbers,
    required HiveType type,
    HiveSource? source,
  }) => db.transaction(
    () async => [
      for (final number in numbers)
        await create(
          orgId: orgId,
          number: number,
          type: type,
          apiaryId: apiaryId,
          source: source,
        ),
    ],
  );

  /// Kovanın alanlarını yazar; durum değiştiyse olayını da ([lossReason]
  /// yalnız söndü/kayboldu'da). Kovan yoksa ya da silinmişse [StateError].
  Future<Hive> update(Hive hive, {HiveLossReason? lossReason}) =>
      db.transaction(() async {
        final before = await requireById(hive.id);
        final updated = await updateRecord(hive);
        await _recordStatus(before, updated, lossReason);
        if (_changesAks(before, updated)) await _remindAks(hive.orgId);
        return updated;
      });

  /// Durumu kovanın en son hâlinin üzerine yazar ve değiştiyse olayını
  /// ([lossReason] yalnız söndü/kayboldu'da) yazar. Kovan yoksa ya da
  /// silinmişse [StateError].
  Future<Hive> setStatus(
    String hiveId,
    HiveStatus status, {
    HiveLossReason? lossReason,
  }) => db.transaction(() async {
    final hive = await requireById(hiveId);
    final updated = await updateRecord(hive.copyWith(status: status));
    await _recordStatus(hive, updated, lossReason);
    if (_changesAks(hive, updated)) await _remindAks(hive.orgId);
    return updated;
  });

  /// Durum değişikliğinin Geri al'ı: kovan [previous] durumuna döner ve
  /// değişikliğin olayı (kovanın [previous]'tan bugünkü durumuna son
  /// olayı) silinir; yeni olay yazılmaz. Kovan yoksa ya da silinmişse
  /// [StateError].
  Future<Hive> undoStatus(String hiveId, {required HiveStatus previous}) =>
      db.transaction(() async {
        final hive = await requireById(hiveId);
        if (hive.status == previous) return hive;
        final events = await _statusEvents.findByHive(hiveId);
        final last = events.lastOrNull;
        if (last != null &&
            last.fromStatus == previous &&
            last.toStatus == hive.status) {
          await _statusEvents.delete(last.id);
        }
        final restored = await updateRecord(hive.copyWith(status: previous));
        if (_changesAks(hive, restored)) await _remindAks(hive.orgId);
        return restored;
      });

  /// Durum çakışmasını ([findStatusConflicts]) çözer: [discardEventId]
  /// olayı silinir ve kovan, kalan olayların sonuncusunun vardığı duruma
  /// geçer (genelde kullanıcının tuttuğu olayın durumu). Silme ve yeni
  /// durum senkronla diğer cihazlara ulaşır; çakışma her yerde kapanır.
  /// Hepsi tek transaction'da. Kovan yoksa ya da silinmişse [StateError].
  Future<Hive> resolveStatusConflict(
    String hiveId, {
    required String discardEventId,
  }) => db.transaction(() async {
    final hive = await requireById(hiveId);
    await _statusEvents.delete(discardEventId);
    final remaining = await _statusEvents.findByHive(hiveId)
      ..sort(compareStatusEvents);
    final status = remaining.lastOrNull?.toStatus ?? hive.status;
    if (status == hive.status) return hive;
    final updated = await updateRecord(hive.copyWith(status: status));
    if (_changesAks(hive, updated)) await _remindAks(hive.orgId);
    return updated;
  });

  /// Kovanı [disease] şüphesiyle karantinaya alır; zaten karantinadaysa
  /// hastalık değişir, başlangıç zamanı kalır. Kovanın aktifliği
  /// değişmez. Kovan yoksa ya da silinmişse [StateError].
  Future<Hive> quarantine(String hiveId, {required String disease}) =>
      db.transaction(() async {
        final hive = await requireById(hiveId);
        return await updateRecord(
          hive.copyWith(
            quarantined: true,
            quarantinedAt: hive.quarantinedAt ?? now(),
            quarantineDisease: disease,
          ),
        );
      });

  /// Karantinayı [previous] kovanın karantina hâline döndürür: Geri al
  /// eski hastalığı ve zamanı, kaldırma boş hâli yazar. Kovan yoksa ya da
  /// silinmişse [StateError].
  Future<Hive> restoreQuarantine(String hiveId, {required Hive previous}) =>
      db.transaction(() async {
        final hive = await requireById(hiveId);
        return await updateRecord(
          hive.copyWith(
            quarantined: previous.quarantined,
            quarantinedAt: previous.quarantinedAt,
            quarantineDisease: previous.quarantineDisease,
          ),
        );
      });

  /// Kovanı karantinadan çıkarır. Kovan yoksa ya da silinmişse
  /// [StateError].
  Future<Hive> endQuarantine(String hiveId) => db.transaction(() async {
    final hive = await requireById(hiveId);
    return await updateRecord(
      hive.copyWith(
        quarantined: false,
        quarantinedAt: null,
        quarantineDisease: null,
      ),
    );
  });

  /// [tagCode] etiketini kovana atar; kovanın önceki etiketi düşer. Etiket
  /// işletmede başka bir kovandaysa ondan alınır, çünkü bir etiket tek
  /// kovanı açar (sunucuda da tekil). Hepsi tek transaction'da. Kovan
  /// yoksa ya da silinmişse [StateError].
  Future<Hive> assignTag(String hiveId, String tagCode) =>
      db.transaction(() async {
        final hive = await requireById(hiveId);
        final holders = await selectWhere(
          (t) =>
              t.orgId.equals(hive.orgId) &
              t.tagCode.equals(tagCode) &
              t.id.equals(hiveId).not(),
        ).get();
        for (final holder in holders) {
          await updateRecord(holder.copyWith(tagCode: null));
        }
        if (hive.tagCode == tagCode) return hive;
        return await updateRecord(hive.copyWith(tagCode: tagCode));
      });

  /// Kovanı [apiaryId] arılığına taşır ve geçmişe yazar; tek transaction.
  /// Geçmişteki taşıma anı [movedAt], boşsa şimdi. Kovan zaten oradaysa bir
  /// şey yazmaz, null döner. Kovan yoksa ya da silinmişse [StateError].
  Future<HiveMove?> move(
    String hiveId, {
    required String apiaryId,
    DateTime? movedAt,
  }) => db.transaction(() async {
    final hive = await requireById(hiveId);
    if (hive.apiaryId == apiaryId) return null;
    final moved = await updateRecord(hive.copyWith(apiaryId: apiaryId));
    final entry = await _locations.add(
      orgId: hive.orgId,
      hiveId: hiveId,
      apiaryId: apiaryId,
      movedAt: movedAt ?? moved.updatedAt,
    );
    if (_changesAks(hive, moved)) await _remindAks(hive.orgId);
    return (hive: moved, fromApiaryId: hive.apiaryId, entry: entry);
  });

  /// Taşımayı geri alır: kovan geldiği arılığa döner, taşımanın geçmiş
  /// kaydı yumuşak silinir; tek transaction. Kovan bu arada başka yere
  /// taşındıysa ya da silindiyse bir şey yazmaz ve false döner.
  Future<bool> undoMove(HiveMove move) => db.transaction(() async {
    final hive = await findById(move.hive.id);
    if (hive == null || hive.apiaryId != move.hive.apiaryId) return false;
    await updateRecord(hive.copyWith(apiaryId: move.fromApiaryId));
    await _locations.delete(move.entry.id);
    return true;
  });

  Future<void> _recordStatus(
    Hive before,
    Hive after,
    HiveLossReason? lossReason,
  ) async {
    if (before.status == after.status) return;
    await _statusEvents.add(
      before,
      to: after.status,
      changedAt: after.updatedAt,
      lossReason: lossReason,
    );
  }

  /// AKS'deki kayda dokunan değişiklik: kovan aktifliğe girdi ya da
  /// çıktı, ya da aktif kovan başka arılığa geçti.
  static bool _changesAks(Hive before, Hive after) {
    final wasActive = before.status == HiveStatus.active;
    final isActive = after.status == HiveStatus.active;
    return wasActive != isActive ||
        (isActive && before.apiaryId != after.apiaryId);
  }

  Future<void> _remindAks(String orgId) async {
    if (aksReminders) await _tasks.remindAksUpdate(orgId);
  }
}
