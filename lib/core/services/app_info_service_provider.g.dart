// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_info_service_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Testler sahte yamayla override eder.

@ProviderFor(patchInfoService)
final patchInfoServiceProvider = PatchInfoServiceProvider._();

/// Testler sahte yamayla override eder.

final class PatchInfoServiceProvider
    extends
        $FunctionalProvider<
          PatchInfoService,
          PatchInfoService,
          PatchInfoService
        >
    with $Provider<PatchInfoService> {
  /// Testler sahte yamayla override eder.
  PatchInfoServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'patchInfoServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$patchInfoServiceHash();

  @$internal
  @override
  $ProviderElement<PatchInfoService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PatchInfoService create(Ref ref) {
    return patchInfoService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PatchInfoService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PatchInfoService>(value),
    );
  }
}

String _$patchInfoServiceHash() => r'8e64f18a40bb4ddc1de60ef60f39979e2cea1119';

/// Testler sabit bilgi veren sahteyle override eder.

@ProviderFor(appInfoService)
final appInfoServiceProvider = AppInfoServiceProvider._();

/// Testler sabit bilgi veren sahteyle override eder.

final class AppInfoServiceProvider
    extends $FunctionalProvider<AppInfoService, AppInfoService, AppInfoService>
    with $Provider<AppInfoService> {
  /// Testler sabit bilgi veren sahteyle override eder.
  AppInfoServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appInfoServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appInfoServiceHash();

  @$internal
  @override
  $ProviderElement<AppInfoService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppInfoService create(Ref ref) {
    return appInfoService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppInfoService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppInfoService>(value),
    );
  }
}

String _$appInfoServiceHash() => r'ada78a665e8a1967eee68269b9c6d0996c88f517';

/// Ayarların altında gösterilen sürüm (`1.0.0`) ve çalışan Shorebird
/// yamasının numarası; derleme numarası (`+1`) kullanıcıya gösterilmez.
/// Görüş ve kullanım olayları tam sürümü [AppInfoService]'ten okumaya devam
/// eder.

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

/// Ayarların altında gösterilen sürüm (`1.0.0`) ve çalışan Shorebird
/// yamasının numarası; derleme numarası (`+1`) kullanıcıya gösterilmez.
/// Görüş ve kullanım olayları tam sürümü [AppInfoService]'ten okumaya devam
/// eder.

final class AppVersionProvider
    extends
        $FunctionalProvider<
          AsyncValue<({int? patch, String version})>,
          ({int? patch, String version}),
          FutureOr<({int? patch, String version})>
        >
    with
        $FutureModifier<({int? patch, String version})>,
        $FutureProvider<({int? patch, String version})> {
  /// Ayarların altında gösterilen sürüm (`1.0.0`) ve çalışan Shorebird
  /// yamasının numarası; derleme numarası (`+1`) kullanıcıya gösterilmez.
  /// Görüş ve kullanım olayları tam sürümü [AppInfoService]'ten okumaya devam
  /// eder.
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $FutureProviderElement<({int? patch, String version})> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<({int? patch, String version})> create(Ref ref) {
    return appVersion(ref);
  }
}

String _$appVersionHash() => r'72ee0147eab3049ec29205955d63e40b9a6bc1d4';
