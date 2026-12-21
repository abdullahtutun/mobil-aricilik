// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_assistant_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sesli asistan: söyleneni anlar, gittiği kovanı ya da arılığı bulur ve
/// ilgili formu söylenenlerle açacak rotayı verir. Kayıt yazmaz; formu
/// arıcı onaylar. [apiaryId] ve [hiveId] asistanın açıldığı ekranınki:
/// numarası söylenmeyen komut oraya gider. Ekran açık kaldığı sürece yaşar.

@ProviderFor(VoiceAssistantController)
final voiceAssistantControllerProvider = VoiceAssistantControllerFamily._();

/// Sesli asistan: söyleneni anlar, gittiği kovanı ya da arılığı bulur ve
/// ilgili formu söylenenlerle açacak rotayı verir. Kayıt yazmaz; formu
/// arıcı onaylar. [apiaryId] ve [hiveId] asistanın açıldığı ekranınki:
/// numarası söylenmeyen komut oraya gider. Ekran açık kaldığı sürece yaşar.
final class VoiceAssistantControllerProvider
    extends $NotifierProvider<VoiceAssistantController, VoiceAssistantResult?> {
  /// Sesli asistan: söyleneni anlar, gittiği kovanı ya da arılığı bulur ve
  /// ilgili formu söylenenlerle açacak rotayı verir. Kayıt yazmaz; formu
  /// arıcı onaylar. [apiaryId] ve [hiveId] asistanın açıldığı ekranınki:
  /// numarası söylenmeyen komut oraya gider. Ekran açık kaldığı sürece yaşar.
  VoiceAssistantControllerProvider._({
    required VoiceAssistantControllerFamily super.from,
    required ({String? apiaryId, String? hiveId}) super.argument,
  }) : super(
         retry: null,
         name: r'voiceAssistantControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$voiceAssistantControllerHash();

  @override
  String toString() {
    return r'voiceAssistantControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  VoiceAssistantController create() => VoiceAssistantController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceAssistantResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceAssistantResult?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is VoiceAssistantControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$voiceAssistantControllerHash() =>
    r'960205b3f8123de825bb61f4adb28c781df7d89d';

/// Sesli asistan: söyleneni anlar, gittiği kovanı ya da arılığı bulur ve
/// ilgili formu söylenenlerle açacak rotayı verir. Kayıt yazmaz; formu
/// arıcı onaylar. [apiaryId] ve [hiveId] asistanın açıldığı ekranınki:
/// numarası söylenmeyen komut oraya gider. Ekran açık kaldığı sürece yaşar.

final class VoiceAssistantControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          VoiceAssistantController,
          VoiceAssistantResult?,
          VoiceAssistantResult?,
          VoiceAssistantResult?,
          ({String? apiaryId, String? hiveId})
        > {
  VoiceAssistantControllerFamily._()
    : super(
        retry: null,
        name: r'voiceAssistantControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Sesli asistan: söyleneni anlar, gittiği kovanı ya da arılığı bulur ve
  /// ilgili formu söylenenlerle açacak rotayı verir. Kayıt yazmaz; formu
  /// arıcı onaylar. [apiaryId] ve [hiveId] asistanın açıldığı ekranınki:
  /// numarası söylenmeyen komut oraya gider. Ekran açık kaldığı sürece yaşar.

  VoiceAssistantControllerProvider call({String? apiaryId, String? hiveId}) =>
      VoiceAssistantControllerProvider._(
        argument: (apiaryId: apiaryId, hiveId: hiveId),
        from: this,
      );

  @override
  String toString() => r'voiceAssistantControllerProvider';
}

/// Sesli asistan: söyleneni anlar, gittiği kovanı ya da arılığı bulur ve
/// ilgili formu söylenenlerle açacak rotayı verir. Kayıt yazmaz; formu
/// arıcı onaylar. [apiaryId] ve [hiveId] asistanın açıldığı ekranınki:
/// numarası söylenmeyen komut oraya gider. Ekran açık kaldığı sürece yaşar.

abstract class _$VoiceAssistantController
    extends $Notifier<VoiceAssistantResult?> {
  late final _$args = ref.$arg as ({String? apiaryId, String? hiveId});
  String? get apiaryId => _$args.apiaryId;
  String? get hiveId => _$args.hiveId;

  VoiceAssistantResult? build({String? apiaryId, String? hiveId});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VoiceAssistantResult?, VoiceAssistantResult?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VoiceAssistantResult?, VoiceAssistantResult?>,
              VoiceAssistantResult?,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(apiaryId: _$args.apiaryId, hiveId: _$args.hiveId),
    );
  }
}
