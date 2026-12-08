import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/core/services/patch_info_service.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class _FakeUpdater implements ShorebirdUpdater {
  new({this.isAvailable = true, this.patch, this.error});

  @override
  final bool isAvailable;
  final Patch? patch;
  final Exception? error;
  int reads = 0;

  @override
  Future<Patch?> readCurrentPatch() async {
    reads++;
    if (error case final error?) throw error;
    return patch;
  }

  @override
  Future<Patch?> readNextPatch() async => null;

  @override
  Future<UpdateStatus> checkForUpdate({UpdateTrack? track}) async =>
      UpdateStatus.upToDate;

  @override
  Future<void> update({UpdateTrack? track}) async {}
}

void main() {
  group('ShorebirdPatchInfoService', () {
    test('çalışan yamanın numarasını verir', () async {
      final service = ShorebirdPatchInfoService(
        _FakeUpdater(patch: const Patch(number: 3)),
      );
      expect(await service.currentPatch(), 3);
    });

    test('yama yoksa null', () async {
      expect(
        await ShorebirdPatchInfoService(_FakeUpdater()).currentPatch(),
        isNull,
      );
    });

    test('Shorebird motoru yoksa (flutter run) okumaz, null verir', () async {
      final updater = _FakeUpdater(
        isAvailable: false,
        patch: const Patch(number: 3),
      );
      expect(await ShorebirdPatchInfoService(updater).currentPatch(), isNull);
      expect(updater.reads, 0);
    });

    test('okuma hatasında null verir', () async {
      final service = ShorebirdPatchInfoService(
        _FakeUpdater(error: const ReadPatchException(message: 'x')),
      );
      expect(await service.currentPatch(), isNull);
    });

    test('bir kez okur', () async {
      final updater = _FakeUpdater(patch: const Patch(number: 1));
      final service = ShorebirdPatchInfoService(updater);
      await service.currentPatch();
      await service.currentPatch();
      expect(updater.reads, 1);
    });
  });

  group('versionWithPatch', () {
    test('yamasız sürüm aynen kalır', () {
      expect(versionWithPatch('1.0.0+4', null), '1.0.0+4');
    });

    test('yama numarası eklenir', () {
      expect(versionWithPatch('1.0.0+4', 3), '1.0.0+4 p3');
    });
  });
}
