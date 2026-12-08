import 'package:mobil_arici/core/services/app_info_service.dart';
import 'package:mobil_arici/core/services/patch_info_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_info_service_provider.g.dart';

/// Testler sahte yamayla override eder.
@Riverpod(keepAlive: true)
PatchInfoService patchInfoService(Ref ref) => ShorebirdPatchInfoService();

/// Testler sabit bilgi veren sahteyle override eder.
@Riverpod(keepAlive: true)
AppInfoService appInfoService(Ref ref) =>
    DeviceAppInfoService(ref.watch(patchInfoServiceProvider));

/// Ayarların altında gösterilen sürüm (`1.0.0`) ve çalışan Shorebird
/// yamasının numarası; derleme numarası (`+1`) kullanıcıya gösterilmez.
/// Görüş ve kullanım olayları tam sürümü [AppInfoService]'ten okumaya devam
/// eder.
@riverpod
Future<({String version, int? patch})> appVersion(Ref ref) async {
  final info = await ref.watch(appInfoServiceProvider).read();
  return (
    version: info.appVersion.split('+').first,
    patch: await ref.watch(patchInfoServiceProvider).currentPatch(),
  );
}
