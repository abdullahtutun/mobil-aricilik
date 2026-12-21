// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_inspection_handoff.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sesli asistandan muayene formuna geçen söylenenler, kovana göre. Asistan
/// formu açmadan önce yazar; form açılırken alır ve taslağa işler, kayıt
/// yazılmaz.

@ProviderFor(VoiceInspectionHandoff)
final voiceInspectionHandoffProvider = VoiceInspectionHandoffProvider._();

/// Sesli asistandan muayene formuna geçen söylenenler, kovana göre. Asistan
/// formu açmadan önce yazar; form açılırken alır ve taslağa işler, kayıt
/// yazılmaz.
final class VoiceInspectionHandoffProvider
    extends
        $NotifierProvider<
          VoiceInspectionHandoff,
          Map<String, VoiceInspection>
        > {
  /// Sesli asistandan muayene formuna geçen söylenenler, kovana göre. Asistan
  /// formu açmadan önce yazar; form açılırken alır ve taslağa işler, kayıt
  /// yazılmaz.
  VoiceInspectionHandoffProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceInspectionHandoffProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceInspectionHandoffHash();

  @$internal
  @override
  VoiceInspectionHandoff create() => VoiceInspectionHandoff();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, VoiceInspection> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, VoiceInspection>>(value),
    );
  }
}

String _$voiceInspectionHandoffHash() =>
    r'de5f6fdef4bf73209c097e8c54444a5067c42629';

/// Sesli asistandan muayene formuna geçen söylenenler, kovana göre. Asistan
/// formu açmadan önce yazar; form açılırken alır ve taslağa işler, kayıt
/// yazılmaz.

abstract class _$VoiceInspectionHandoff
    extends $Notifier<Map<String, VoiceInspection>> {
  Map<String, VoiceInspection> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<Map<String, VoiceInspection>, Map<String, VoiceInspection>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<String, VoiceInspection>,
                Map<String, VoiceInspection>
              >,
              Map<String, VoiceInspection>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
