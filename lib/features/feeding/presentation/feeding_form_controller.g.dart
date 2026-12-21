// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feeding_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Besleme formu. Ekran açık kaldığı sürece yaşar. Kovan yoksa durum null.
/// Besleme yerel DB'ye yazılır; arılığın tümü seçiliyse arılıktaki aktif
/// kovanlara (şurupta bal katı olanlar hariç) tek transaction'da.
/// [wholeApiary] formu arılığın tümü seçili açar; [kind] ve [amount]
/// verilirse (sesli asistan) form onlarla açılır.

@ProviderFor(FeedingFormController)
final feedingFormControllerProvider = FeedingFormControllerFamily._();

/// Besleme formu. Ekran açık kaldığı sürece yaşar. Kovan yoksa durum null.
/// Besleme yerel DB'ye yazılır; arılığın tümü seçiliyse arılıktaki aktif
/// kovanlara (şurupta bal katı olanlar hariç) tek transaction'da.
/// [wholeApiary] formu arılığın tümü seçili açar; [kind] ve [amount]
/// verilirse (sesli asistan) form onlarla açılır.
final class FeedingFormControllerProvider
    extends $AsyncNotifierProvider<FeedingFormController, FeedingFormState?> {
  /// Besleme formu. Ekran açık kaldığı sürece yaşar. Kovan yoksa durum null.
  /// Besleme yerel DB'ye yazılır; arılığın tümü seçiliyse arılıktaki aktif
  /// kovanlara (şurupta bal katı olanlar hariç) tek transaction'da.
  /// [wholeApiary] formu arılığın tümü seçili açar; [kind] ve [amount]
  /// verilirse (sesli asistan) form onlarla açılır.
  FeedingFormControllerProvider._({
    required FeedingFormControllerFamily super.from,
    required (String, {bool wholeApiary, FeedingKind? kind, int? amount})
    super.argument,
  }) : super(
         retry: null,
         name: r'feedingFormControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$feedingFormControllerHash();

  @override
  String toString() {
    return r'feedingFormControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  FeedingFormController create() => FeedingFormController();

  @override
  bool operator ==(Object other) {
    return other is FeedingFormControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$feedingFormControllerHash() =>
    r'def50c003e7f46e1970f679a1d485794ef08a496';

/// Besleme formu. Ekran açık kaldığı sürece yaşar. Kovan yoksa durum null.
/// Besleme yerel DB'ye yazılır; arılığın tümü seçiliyse arılıktaki aktif
/// kovanlara (şurupta bal katı olanlar hariç) tek transaction'da.
/// [wholeApiary] formu arılığın tümü seçili açar; [kind] ve [amount]
/// verilirse (sesli asistan) form onlarla açılır.

final class FeedingFormControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          FeedingFormController,
          AsyncValue<FeedingFormState?>,
          FeedingFormState?,
          FutureOr<FeedingFormState?>,
          (String, {bool wholeApiary, FeedingKind? kind, int? amount})
        > {
  FeedingFormControllerFamily._()
    : super(
        retry: null,
        name: r'feedingFormControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Besleme formu. Ekran açık kaldığı sürece yaşar. Kovan yoksa durum null.
  /// Besleme yerel DB'ye yazılır; arılığın tümü seçiliyse arılıktaki aktif
  /// kovanlara (şurupta bal katı olanlar hariç) tek transaction'da.
  /// [wholeApiary] formu arılığın tümü seçili açar; [kind] ve [amount]
  /// verilirse (sesli asistan) form onlarla açılır.

  FeedingFormControllerProvider call(
    String hiveId, {
    bool wholeApiary = false,
    FeedingKind? kind,
    int? amount,
  }) => FeedingFormControllerProvider._(
    argument: (hiveId, wholeApiary: wholeApiary, kind: kind, amount: amount),
    from: this,
  );

  @override
  String toString() => r'feedingFormControllerProvider';
}

/// Besleme formu. Ekran açık kaldığı sürece yaşar. Kovan yoksa durum null.
/// Besleme yerel DB'ye yazılır; arılığın tümü seçiliyse arılıktaki aktif
/// kovanlara (şurupta bal katı olanlar hariç) tek transaction'da.
/// [wholeApiary] formu arılığın tümü seçili açar; [kind] ve [amount]
/// verilirse (sesli asistan) form onlarla açılır.

abstract class _$FeedingFormController
    extends $AsyncNotifier<FeedingFormState?> {
  late final _$args =
      ref.$arg as (String, {bool wholeApiary, FeedingKind? kind, int? amount});
  String get hiveId => _$args.$1;
  bool get wholeApiary => _$args.wholeApiary;
  FeedingKind? get kind => _$args.kind;
  int? get amount => _$args.amount;

  FutureOr<FeedingFormState?> build(
    String hiveId, {
    bool wholeApiary = false,
    FeedingKind? kind,
    int? amount,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<FeedingFormState?>, FeedingFormState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<FeedingFormState?>, FeedingFormState?>,
              AsyncValue<FeedingFormState?>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(
        _$args.$1,
        wholeApiary: _$args.wholeApiary,
        kind: _$args.kind,
        amount: _$args.amount,
      ),
    );
  }
}
