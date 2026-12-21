import 'dart:async';

import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobil_arici/core/analytics/analytics_providers.dart';
import 'package:mobil_arici/core/analytics/analytics_rules.dart';
import 'package:mobil_arici/core/services/media_services_provider.dart';
import 'package:mobil_arici/features/health/domain/withdrawal.dart';
import 'package:mobil_arici/features/health/presentation/treatment_providers.dart';
import 'package:mobil_arici/features/hives/domain/hive.dart';
import 'package:mobil_arici/features/hives/presentation/hive_providers.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_rules.dart';
import 'package:mobil_arici/features/inspections/presentation/inspection_providers.dart';
import 'package:mobil_arici/features/media/domain/media_item.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';
import 'package:mobil_arici/features/voice/presentation/voice_inspection_handoff.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'inspection_form_controller.freezed.dart';
part 'inspection_form_controller.g.dart';

@freezed
abstract class InspectionFormState with _$InspectionFormState {
  const factory({
    required Hive hive,
    required InspectionDraft draft,

    /// Kovanın önceki muayenesi; soluk değerler buradan gelir.
    Inspection? previous,

    /// Son sesle doldurmada yazılanlar; formun üstünde gösterilir.
    VoiceFill? voiceFill,
    @Default(false) bool saving,
  }) = _InspectionFormState;
}

extension InspectionFormProgress on InspectionFormState {
  /// Form önceki muayenenin bıraktığı hâlden farklı; taslak saklanıyor ve
  /// baştan başlanabilir.
  bool get hasChanges => draft != prefilledDraft(previous);

  bool get hasSuggestions => draft.suggested.isNotEmpty;
}

/// Kovanın hızlı muayene formu (teknik.md §9). Taslak varsa ondan, yoksa
/// önceki muayenenin değerleriyle (öneri olarak) açılır. Her değişiklik
/// hemen taslak olarak yerel DB'ye yazılır; uygulama kapansa da form
/// kaldığı yerden açılır. Sayfa açık kaldığı sürece yaşar. Kovan yoksa ya
/// da silindiyse durum null.
///
/// Sesli asistan bu kovan için söylenenleri bıraktıysa
/// ([VoiceInspectionHandoff]) form açılırken taslağa yazılır; kayıt
/// yazılmaz, arıcı formda bakıp kaydeder.
@riverpod
class InspectionFormController extends _$InspectionFormController {
  /// Kaydedildikten sonra gelen değişiklik taslağı yeniden yazmasın.
  var _saved = false;

  /// Formun bu açılışı; muayene süresi (analitik) buradan ölçülür.
  late DateTime _openedAt;

  @override
  Future<InspectionFormState?> build(String hiveId) async {
    _openedAt = clock.now();
    final hive = await ref.read(hiveRepositoryProvider).findById(hiveId);
    if (hive == null) return null;
    final previous = await ref
        .read(inspectionRepositoryProvider)
        .latestByHive(hiveId);
    final draft = await ref
        .read(inspectionDraftRepositoryProvider)
        .find(hiveId);
    final form = InspectionFormState(
      hive: hive,
      previous: previous,
      draft: draft ?? prefilledDraft(previous),
    );
    final voice = ref
        .read(voiceInspectionHandoffProvider.notifier)
        .take(hiveId);
    if (voice == null) return form;
    final filled = applyVoiceInspection(
      form.draft,
      voice,
      withdrawalLocked: await _withdrawalLocked(voice),
    );
    unawaited(
      ref
          .read(inspectionDraftRepositoryProvider)
          .save(orgId: hive.orgId, hiveId: hiveId, draft: filled.draft),
    );
    return form.copyWith(draft: filled.draft, voiceFill: filled.fill);
  }

  /// Sesle söyleneni taslağa yazar ve ne yazıldığını döner. Bekleme
  /// süresindeki kovana bal katı yazılmaz (formda gerekçesiyle eklenir).
  /// Kaydedildiyse ya da kaydediliyorsa null.
  Future<VoiceFill?> applyVoice(VoiceInspection voice) async {
    if (state.value == null || _saved) return null;
    final locked = await _withdrawalLocked(voice);
    final form = state.value;
    if (!ref.mounted || form == null || form.saving || _saved) return null;
    final (:draft, :fill) = applyVoiceInspection(
      form.draft,
      voice,
      withdrawalLocked: locked,
    );
    _write(draft);
    _update((form) => form.copyWith(voiceFill: fill));
    return fill;
  }

  /// Söylenende bal katı var ve kovan ilacın bekleme süresinde.
  Future<bool> _withdrawalLocked(VoiceInspection voice) async {
    if (!voice.values.actions.contains(InspectionAction.superAdded)) {
      return false;
    }
    return await ref.read(treatmentActionsProvider.notifier).lockFor(hiveId) !=
        null;
  }

  void setQueenState(QueenState? value) => _change(
    InspectionField.queenState,
    (values) => values.copyWith(queenState: value),
  );

  void setBeeFrames(int value) => _change(
    InspectionField.beeFrames,
    (values) => values.copyWith(beeFrames: value),
  );

  void setBroodFrames(int value) => _change(
    InspectionField.broodFrames,
    (values) => values.copyWith(broodFrames: value),
  );

  void setHoneyFrames(int value) => _change(
    InspectionField.honeyFrames,
    (values) => values.copyWith(honeyFrames: value),
  );

  void setTemperament(Temperament? value) => _change(
    InspectionField.temperament,
    (values) => values.copyWith(temperament: value),
  );

  void setSwarmSigns({required bool? seen}) => _change(
    InspectionField.swarmSigns,
    (values) => values.copyWith(swarmSigns: seen),
  );

  void setQueenCells(QueenCells? value) => _change(
    InspectionField.queenCells,
    (values) => values.copyWith(queenCells: value),
  );

  void setDiseaseSuspected({required bool? suspected}) => _change(
    InspectionField.diseaseSuspected,
    (values) => values.copyWith(diseaseSuspected: suspected),
  );

  /// Yapılan işlemleri yazar. Bekleme süresindeki kovana bal katı
  /// eklendiyse gerekçesi [withdrawalOverride]; bal katı işlemi kalkınca
  /// gerekçe de silinir.
  void setActions(
    Set<InspectionAction> actions, {
    WithdrawalOverride? withdrawalOverride,
  }) {
    final form = state.value;
    if (form == null || form.saving || _saved) return;
    final draft = form.draft.change(
      null,
      form.draft.values.copyWith(actions: actions),
    );
    _write(
      draft.copyWith(
        withdrawalOverride: actions.contains(InspectionAction.superAdded)
            ? withdrawalOverride ?? draft.withdrawalOverride
            : null,
      ),
    );
  }

  /// Muayene sırasında çekilen foto ya da sesli notu taslağa ekler;
  /// muayene kaydedilince ona bağlanır. Kaydedildiyse ya da kaydediliyorsa
  /// false döner; dosya çağıranın.
  bool addMedia(MediaCapture capture) {
    final form = state.value;
    if (form == null || form.saving || _saved) return false;
    _write(form.draft.copyWith(media: [...form.draft.media, capture]));
    return true;
  }

  /// Taslağı ve taslakta çekilen dosyaları siler; form önceki muayenenin
  /// değerleriyle yeniden başlar.
  void restart() {
    final form = state.value;
    if (form == null || form.saving || _saved) return;
    state = AsyncData(form.copyWith(draft: prefilledDraft(form.previous)));
    unawaited(ref.read(inspectionDraftRepositoryProvider).discard(hiveId));
    final files = ref.read(mediaFileStoreProvider);
    for (final capture in form.draft.media) {
      unawaited(files.delete(capture.fileName));
    }
  }

  /// Muayeneyi yerel DB'ye yazar (taslak silinir) ve döner. Kaydetme
  /// sürüyorsa null.
  Future<SavedInspection?> save() async {
    final form = state.value;
    if (form == null || form.saving || _saved) return null;
    _update((form) => form.copyWith(saving: true));

    // Yazma hata atsa da Kaydet yeniden açılsın.
    try {
      final inspection = await ref
          .read(inspectionRepositoryProvider)
          .add(
            orgId: form.hive.orgId,
            hiveId: hiveId,
            apiaryId: form.hive.apiaryId,
            values: form.draft.values,
            media: form.draft.media,
            withdrawalOverride: form.draft.withdrawalOverride,
          );
      _saved = true;
      unawaited(
        ref.read(analyticsRepositoryProvider).record(
          AnalyticsEvent.inspectionSaved,
          {
            'duration_s': durationSeconds(clock.now().difference(_openedAt)),
            'suggested_fields': form.draft.suggested.length,
            'actions': form.draft.values.actions.length,
            'media': form.draft.media.length,
          },
        ),
      );
      return (inspection: inspection, draft: form.draft);
    } finally {
      if (ref.mounted) _update((form) => form.copyWith(saving: false));
    }
  }

  /// [field]'ı (işlemlerde null) değiştirir ve formu taslak olarak yazar.
  /// Yazmalar verildiği sırayla çalışır.
  void _change(
    InspectionField? field,
    InspectionValues Function(InspectionValues values) change,
  ) {
    final form = state.value;
    if (form == null || form.saving || _saved) return;
    _write(form.draft.change(field, change(form.draft.values)));
  }

  /// Formu [draft]'a çeker ve taslak olarak yazar.
  void _write(InspectionDraft draft) {
    final form = state.value!;
    state = AsyncData(form.copyWith(draft: draft));
    unawaited(
      ref
          .read(inspectionDraftRepositoryProvider)
          .save(orgId: form.hive.orgId, hiveId: hiveId, draft: draft),
    );
  }

  void _update(InspectionFormState Function(InspectionFormState form) change) {
    if (state.value case final form?) state = AsyncData(change(form));
  }
}
