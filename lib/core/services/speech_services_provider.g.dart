// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'speech_services_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Testler sahte tanımayla override eder.

@ProviderFor(speechRecognizer)
final speechRecognizerProvider = SpeechRecognizerProvider._();

/// Testler sahte tanımayla override eder.

final class SpeechRecognizerProvider
    extends
        $FunctionalProvider<
          SpeechRecognizer,
          SpeechRecognizer,
          SpeechRecognizer
        >
    with $Provider<SpeechRecognizer> {
  /// Testler sahte tanımayla override eder.
  SpeechRecognizerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speechRecognizerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speechRecognizerHash();

  @$internal
  @override
  $ProviderElement<SpeechRecognizer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SpeechRecognizer create(Ref ref) {
    return speechRecognizer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeechRecognizer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeechRecognizer>(value),
    );
  }
}

String _$speechRecognizerHash() => r'bd0f6f4ed9bf4b63677cdecd3f610ba6e5c5b94e';

/// Testler sahte okuyucuyla override eder.

@ProviderFor(speechSynthesizer)
final speechSynthesizerProvider = SpeechSynthesizerProvider._();

/// Testler sahte okuyucuyla override eder.

final class SpeechSynthesizerProvider
    extends
        $FunctionalProvider<
          SpeechSynthesizer,
          SpeechSynthesizer,
          SpeechSynthesizer
        >
    with $Provider<SpeechSynthesizer> {
  /// Testler sahte okuyucuyla override eder.
  SpeechSynthesizerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speechSynthesizerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speechSynthesizerHash();

  @$internal
  @override
  $ProviderElement<SpeechSynthesizer> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SpeechSynthesizer create(Ref ref) {
    return speechSynthesizer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeechSynthesizer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeechSynthesizer>(value),
    );
  }
}

String _$speechSynthesizerHash() => r'e26db1c9730a0b468e2bd39dd2a3943501c2873f';
