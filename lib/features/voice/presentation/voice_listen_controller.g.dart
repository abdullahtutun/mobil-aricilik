// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_listen_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bir ekranın ([target]) dinlemesi: mikrofona basınca başlar, konuşmacı
/// susunca ya da [stop] ile biter, söylenen [VoiceHeard] olur. Ekran
/// kapanınca süren dinleme bırakılır. Sesli okuma da buradan: dinleme
/// başlarken süren okuma susar.

@ProviderFor(VoiceListenController)
final voiceListenControllerProvider = VoiceListenControllerFamily._();

/// Bir ekranın ([target]) dinlemesi: mikrofona basınca başlar, konuşmacı
/// susunca ya da [stop] ile biter, söylenen [VoiceHeard] olur. Ekran
/// kapanınca süren dinleme bırakılır. Sesli okuma da buradan: dinleme
/// başlarken süren okuma susar.
final class VoiceListenControllerProvider
    extends $NotifierProvider<VoiceListenController, VoiceListenState> {
  /// Bir ekranın ([target]) dinlemesi: mikrofona basınca başlar, konuşmacı
  /// susunca ya da [stop] ile biter, söylenen [VoiceHeard] olur. Ekran
  /// kapanınca süren dinleme bırakılır. Sesli okuma da buradan: dinleme
  /// başlarken süren okuma susar.
  VoiceListenControllerProvider._({
    required VoiceListenControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'voiceListenControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$voiceListenControllerHash();

  @override
  String toString() {
    return r'voiceListenControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  VoiceListenController create() => VoiceListenController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceListenState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceListenState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is VoiceListenControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$voiceListenControllerHash() =>
    r'4fd529e1dfa1fb4e60f2f56f90b2aba09b5e84fa';

/// Bir ekranın ([target]) dinlemesi: mikrofona basınca başlar, konuşmacı
/// susunca ya da [stop] ile biter, söylenen [VoiceHeard] olur. Ekran
/// kapanınca süren dinleme bırakılır. Sesli okuma da buradan: dinleme
/// başlarken süren okuma susar.

final class VoiceListenControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          VoiceListenController,
          VoiceListenState,
          VoiceListenState,
          VoiceListenState,
          String
        > {
  VoiceListenControllerFamily._()
    : super(
        retry: null,
        name: r'voiceListenControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Bir ekranın ([target]) dinlemesi: mikrofona basınca başlar, konuşmacı
  /// susunca ya da [stop] ile biter, söylenen [VoiceHeard] olur. Ekran
  /// kapanınca süren dinleme bırakılır. Sesli okuma da buradan: dinleme
  /// başlarken süren okuma susar.

  VoiceListenControllerProvider call(String target) =>
      VoiceListenControllerProvider._(argument: target, from: this);

  @override
  String toString() => r'voiceListenControllerProvider';
}

/// Bir ekranın ([target]) dinlemesi: mikrofona basınca başlar, konuşmacı
/// susunca ya da [stop] ile biter, söylenen [VoiceHeard] olur. Ekran
/// kapanınca süren dinleme bırakılır. Sesli okuma da buradan: dinleme
/// başlarken süren okuma susar.

abstract class _$VoiceListenController extends $Notifier<VoiceListenState> {
  late final _$args = ref.$arg as String;
  String get target => _$args;

  VoiceListenState build(String target);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VoiceListenState, VoiceListenState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VoiceListenState, VoiceListenState>,
              VoiceListenState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
