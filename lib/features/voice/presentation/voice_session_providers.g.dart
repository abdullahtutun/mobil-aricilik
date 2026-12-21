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

@ProviderFor(voiceMissRepository)
final voiceMissRepositoryProvider = VoiceMissRepositoryProvider._();

final class VoiceMissRepositoryProvider
    extends
        $FunctionalProvider<
          VoiceMissRepository,
          VoiceMissRepository,
          VoiceMissRepository
        >
    with $Provider<VoiceMissRepository> {
  VoiceMissRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceMissRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceMissRepositoryHash();

  @$internal
  @override
  $ProviderElement<VoiceMissRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  VoiceMissRepository create(Ref ref) {
    return voiceMissRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceMissRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceMissRepository>(value),
    );
  }
}

String _$voiceMissRepositoryHash() =>
    r'8186336f2b170640819f04a9170289bbf7ea0e0b';

/// Asistanın anlayamadığı cümleler (bu telefonda, en yeni önce).

@ProviderFor(voiceMisses)
final voiceMissesProvider = VoiceMissesProvider._();

/// Asistanın anlayamadığı cümleler (bu telefonda, en yeni önce).

final class VoiceMissesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  /// Asistanın anlayamadığı cümleler (bu telefonda, en yeni önce).
  VoiceMissesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceMissesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceMissesHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return voiceMisses(ref);
  }
}

String _$voiceMissesHash() => r'cedd1efa192937e3d866921e5aa6cf3c671667ad';

/// Bir cümlede söylenen komutlardan henüz açılmayanlar ("5'e şurup, bir de
/// yarın ilaç hatırlat"da görev). İlki açılınca burada bekler; asistan
/// yeniden açılınca sıradakiyle başlar. Uygulama açık kaldığı sürece yaşar.

@ProviderFor(VoicePendingCommands)
final voicePendingCommandsProvider = VoicePendingCommandsProvider._();

/// Bir cümlede söylenen komutlardan henüz açılmayanlar ("5'e şurup, bir de
/// yarın ilaç hatırlat"da görev). İlki açılınca burada bekler; asistan
/// yeniden açılınca sıradakiyle başlar. Uygulama açık kaldığı sürece yaşar.
final class VoicePendingCommandsProvider
    extends $NotifierProvider<VoicePendingCommands, List<VoiceUtterance>> {
  /// Bir cümlede söylenen komutlardan henüz açılmayanlar ("5'e şurup, bir de
  /// yarın ilaç hatırlat"da görev). İlki açılınca burada bekler; asistan
  /// yeniden açılınca sıradakiyle başlar. Uygulama açık kaldığı sürece yaşar.
  VoicePendingCommandsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voicePendingCommandsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voicePendingCommandsHash();

  @$internal
  @override
  VoicePendingCommands create() => VoicePendingCommands();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<VoiceUtterance> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<VoiceUtterance>>(value),
    );
  }
}

String _$voicePendingCommandsHash() =>
    r'4a70eef4cfe85414120428eea33d38dd5d91ccc8';

/// Bir cümlede söylenen komutlardan henüz açılmayanlar ("5'e şurup, bir de
/// yarın ilaç hatırlat"da görev). İlki açılınca burada bekler; asistan
/// yeniden açılınca sıradakiyle başlar. Uygulama açık kaldığı sürece yaşar.

abstract class _$VoicePendingCommands extends $Notifier<List<VoiceUtterance>> {
  List<VoiceUtterance> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<VoiceUtterance>, List<VoiceUtterance>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<VoiceUtterance>, List<VoiceUtterance>>,
              List<VoiceUtterance>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// İnternetle anlama (telefonun kuralları anlamayınca).

@ProviderFor(voiceInterpreterService)
final voiceInterpreterServiceProvider = VoiceInterpreterServiceProvider._();

/// İnternetle anlama (telefonun kuralları anlamayınca).

final class VoiceInterpreterServiceProvider
    extends
        $FunctionalProvider<
          VoiceInterpreterService,
          VoiceInterpreterService,
          VoiceInterpreterService
        >
    with $Provider<VoiceInterpreterService> {
  /// İnternetle anlama (telefonun kuralları anlamayınca).
  VoiceInterpreterServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceInterpreterServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceInterpreterServiceHash();

  @$internal
  @override
  $ProviderElement<VoiceInterpreterService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  VoiceInterpreterService create(Ref ref) {
    return voiceInterpreterService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceInterpreterService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceInterpreterService>(value),
    );
  }
}

String _$voiceInterpreterServiceHash() =>
    r'a606513c9714217896453bef16b6429852d31546';
