// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_session_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Ellerin serbest olduğu muayene: açıkken her kovanın formu açılınca
/// kendiliğinden dinler, "kaydet" ya da "sıradaki" deyince kaydedip turda
/// sonraki kovana geçer. Kovandan kovana sürer; "dur" deyince, tur bitince
/// ya da arıcı kapatınca kapanır. Uygulama açık kaldığı sürece yaşar.

@ProviderFor(VoiceHandsFree)
final voiceHandsFreeProvider = VoiceHandsFreeProvider._();

/// Ellerin serbest olduğu muayene: açıkken her kovanın formu açılınca
/// kendiliğinden dinler, "kaydet" ya da "sıradaki" deyince kaydedip turda
/// sonraki kovana geçer. Kovandan kovana sürer; "dur" deyince, tur bitince
/// ya da arıcı kapatınca kapanır. Uygulama açık kaldığı sürece yaşar.
final class VoiceHandsFreeProvider
    extends $NotifierProvider<VoiceHandsFree, bool> {
  /// Ellerin serbest olduğu muayene: açıkken her kovanın formu açılınca
  /// kendiliğinden dinler, "kaydet" ya da "sıradaki" deyince kaydedip turda
  /// sonraki kovana geçer. Kovandan kovana sürer; "dur" deyince, tur bitince
  /// ya da arıcı kapatınca kapanır. Uygulama açık kaldığı sürece yaşar.
  VoiceHandsFreeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceHandsFreeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceHandsFreeHash();

  @$internal
  @override
  VoiceHandsFree create() => VoiceHandsFree();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$voiceHandsFreeHash() => r'7a2f9da86dbc01300f41c103454fd0c8c28e751d';

/// Ellerin serbest olduğu muayene: açıkken her kovanın formu açılınca
/// kendiliğinden dinler, "kaydet" ya da "sıradaki" deyince kaydedip turda
/// sonraki kovana geçer. Kovandan kovana sürer; "dur" deyince, tur bitince
/// ya da arıcı kapatınca kapanır. Uygulama açık kaldığı sürece yaşar.

abstract class _$VoiceHandsFree extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Kulaklık ya da ses tuşuyla sesli komut istendi; her basışta artar.
/// Açık "Sesle doldur" çubuğu dinler, yoksa asistan açılır
/// (`VoiceHotkeyScope`).

@ProviderFor(VoiceHotkeyPresses)
final voiceHotkeyPressesProvider = VoiceHotkeyPressesProvider._();

/// Kulaklık ya da ses tuşuyla sesli komut istendi; her basışta artar.
/// Açık "Sesle doldur" çubuğu dinler, yoksa asistan açılır
/// (`VoiceHotkeyScope`).
final class VoiceHotkeyPressesProvider
    extends $NotifierProvider<VoiceHotkeyPresses, int> {
  /// Kulaklık ya da ses tuşuyla sesli komut istendi; her basışta artar.
  /// Açık "Sesle doldur" çubuğu dinler, yoksa asistan açılır
  /// (`VoiceHotkeyScope`).
  VoiceHotkeyPressesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceHotkeyPressesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceHotkeyPressesHash();

  @$internal
  @override
  VoiceHotkeyPresses create() => VoiceHotkeyPresses();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$voiceHotkeyPressesHash() =>
    r'6198d8f5beabed3d4b63d74d44ab27bd108e9d25';

/// Kulaklık ya da ses tuşuyla sesli komut istendi; her basışta artar.
/// Açık "Sesle doldur" çubuğu dinler, yoksa asistan açılır
/// (`VoiceHotkeyScope`).

abstract class _$VoiceHotkeyPresses extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Ekranda açık "Sesle doldur" çubukları (kovan kimlikleri); tuşa
/// basılınca asistan yerine onlar dinler.

@ProviderFor(VoiceFillTargets)
final voiceFillTargetsProvider = VoiceFillTargetsProvider._();

/// Ekranda açık "Sesle doldur" çubukları (kovan kimlikleri); tuşa
/// basılınca asistan yerine onlar dinler.
final class VoiceFillTargetsProvider
    extends $NotifierProvider<VoiceFillTargets, Set<String>> {
  /// Ekranda açık "Sesle doldur" çubukları (kovan kimlikleri); tuşa
  /// basılınca asistan yerine onlar dinler.
  VoiceFillTargetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceFillTargetsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceFillTargetsHash();

  @$internal
  @override
  VoiceFillTargets create() => VoiceFillTargets();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$voiceFillTargetsHash() => r'f6beed8f1d731bd1a87cb32399c68a38939ad3d8';

/// Ekranda açık "Sesle doldur" çubukları (kovan kimlikleri); tuşa
/// basılınca asistan yerine onlar dinler.

abstract class _$VoiceFillTargets extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// "Tuşla sesli komut" ayarı (bu telefonun).

@ProviderFor(voiceHotkeyEnabled)
final voiceHotkeyEnabledProvider = VoiceHotkeyEnabledProvider._();

/// "Tuşla sesli komut" ayarı (bu telefonun).

final class VoiceHotkeyEnabledProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// "Tuşla sesli komut" ayarı (bu telefonun).
  VoiceHotkeyEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceHotkeyEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceHotkeyEnabledHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return voiceHotkeyEnabled(ref);
  }
}

String _$voiceHotkeyEnabledHash() =>
    r'83edb5ac2e2e3de85ae71ab3faf2aa1822907ae5';

/// Sesli asistanın ilk açılış ipuçları görüldü (bu telefonda).

@ProviderFor(voiceTipsSeen)
final voiceTipsSeenProvider = VoiceTipsSeenProvider._();

/// Sesli asistanın ilk açılış ipuçları görüldü (bu telefonda).

final class VoiceTipsSeenProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Sesli asistanın ilk açılış ipuçları görüldü (bu telefonda).
  VoiceTipsSeenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceTipsSeenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceTipsSeenHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return voiceTipsSeen(ref);
  }
}

String _$voiceTipsSeenHash() => r'6969c3e30e0a9b1546259627661f22f5f8a80b20';
