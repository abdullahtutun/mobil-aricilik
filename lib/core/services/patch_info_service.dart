import 'package:shorebird_code_push/shorebird_code_push.dart';

/// Shorebird ile gelen kod yamasının numarası.
///
/// Yamalar arka planda kendiliğinden iner ve bir sonraki açılışta devreye
/// girer (`shorebird.yaml`'da `auto_update` açık); uygulama yalnız çalışan
/// yamanın numarasını okur.
abstract interface class PatchInfoService {
  /// Çalışan yamanın numarası; yama yoksa, Shorebird motoru olmayan
  /// derlemede (`flutter run`) ya da okunamazsa `null`.
  Future<int?> currentPatch();
}

class ShorebirdPatchInfoService implements PatchInfoService {
  new([ShorebirdUpdater? updater]) : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;
  Future<int?>? _patch;

  /// Çalışan yama uygulama açık kaldıkça değişmez; bir kez okunur.
  @override
  Future<int?> currentPatch() => _patch ??= _read();

  Future<int?> _read() async {
    if (!_updater.isAvailable) return null;
    try {
      return (await _updater.readCurrentPatch())?.number;
    } on Exception {
      return null;
    }
  }
}

/// Görüş ve kullanım olaylarına giden sürüm: `1.0.0+4`, yamalıysa `1.0.0+4 p3`.
String versionWithPatch(String version, int? patch) =>
    patch == null ? version : '$version p$patch';
