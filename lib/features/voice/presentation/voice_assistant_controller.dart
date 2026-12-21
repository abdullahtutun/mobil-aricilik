import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/utils/natural_order.dart';
import 'package:mobil_arici/features/apiaries/domain/apiary.dart';
import 'package:mobil_arici/features/apiaries/presentation/apiary_providers.dart';
import 'package:mobil_arici/features/hives/domain/hive.dart';
import 'package:mobil_arici/features/hives/presentation/hive_providers.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_rules.dart';
import 'package:mobil_arici/features/organization/presentation/organization_providers.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';
import 'package:mobil_arici/features/voice/presentation/voice_inspection_handoff.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'voice_assistant_controller.freezed.dart';
part 'voice_assistant_controller.g.dart';

/// Söylenenin anlaşılan hâli: komut ve gittiği kovan ya da arılık.
@freezed
abstract class VoiceAssistantResult with _$VoiceAssistantResult {
  const factory({
    required String transcript,
    required VoiceCommand command,

    /// Komutun kovanı; seçilene kadar null.
    Hive? hive,

    /// Kovan belli değilse seçenekler (aynı numara birden çok arılıkta ya
    /// da numara söylenmedi).
    @Default(<Hive>[]) List<Hive> hiveOptions,

    /// Söylenen numarada kovan yok.
    @Default(false) bool hiveMissing,

    /// Yeni kovanın ya da görevin arılığı.
    String? apiaryId,

    /// Yeni kovanın arılığı belli değilse seçenekler.
    @Default(<Apiary>[]) List<Apiary> apiaryOptions,
  }) = _VoiceAssistantResult;
}

extension VoiceAssistantReadiness on VoiceAssistantResult {
  /// Form açılabilir: komutun gereken kovanı ya da arılığı belli.
  bool get ready => switch (command) {
    InspectVoiceCommand() || FeedVoiceCommand() => this.hive != null,
    AddHiveVoiceCommand() => apiaryId != null,
    TaskVoiceCommand() => true,
    UnknownVoiceCommand() => false,
  };
}

/// Sesli asistan: söyleneni anlar, gittiği kovanı ya da arılığı bulur ve
/// ilgili formu söylenenlerle açacak rotayı verir. Kayıt yazmaz; formu
/// arıcı onaylar. [apiaryId] ve [hiveId] asistanın açıldığı ekranınki:
/// numarası söylenmeyen komut oraya gider. Ekran açık kaldığı sürece yaşar.
@riverpod
class VoiceAssistantController extends _$VoiceAssistantController {
  @override
  VoiceAssistantResult? build({String? apiaryId, String? hiveId}) => null;

  /// [transcript]'i anlar; sonuç [state].
  Future<VoiceAssistantResult> interpret(
    String transcript,
    VoiceGrammar grammar,
  ) async {
    final now = clock.now();
    final command = parseVoiceCommand(
      transcript,
      grammar,
      today: DateTime(now.year, now.month, now.day),
    );
    final orgId = ref.read(currentOrgIdProvider);
    final hives = orgId == null
        ? const <Hive>[]
        : await ref.read(hiveRepositoryProvider).findAll(orgId);
    final apiaries = orgId == null
        ? const <Apiary>[]
        : await ref.read(apiaryRepositoryProvider).findAll(orgId);
    final result = _resolve(
      transcript,
      command,
      grammar,
      hives: [...hives]..sort((a, b) => compareNatural(a.number, b.number)),
      apiaries: [...apiaries]..sort((a, b) => compareNatural(a.name, b.name)),
    );
    if (ref.mounted) state = result;
    return result;
  }

  VoiceAssistantResult _resolve(
    String transcript,
    VoiceCommand command,
    VoiceGrammar grammar, {
    required List<Hive> hives,
    required List<Apiary> apiaries,
  }) {
    final contextHive = hives.where((h) => h.id == hiveId).firstOrNull;
    final contextApiaryId = apiaryId ?? contextHive?.apiaryId;
    final named = apiariesNamedIn(transcript, apiaries, grammar);
    final preferApiaryId = named.length == 1
        ? named.single.id
        : contextApiaryId;
    final result = VoiceAssistantResult(
      transcript: transcript,
      command: command,
    );

    switch (command) {
      case InspectVoiceCommand() || FeedVoiceCommand():
        final number = command.hiveNumber;
        if (number != null) {
          final options = hivesForNumber(
            number,
            hives,
            preferApiaryId: preferApiaryId,
          );
          return result.copyWith(
            hive: options.length == 1 ? options.single : null,
            hiveOptions: options.length > 1 ? options : const [],
            hiveMissing: options.isEmpty,
          );
        }
        if (contextHive != null && canInspect(contextHive)) {
          return result.copyWith(hive: contextHive);
        }
        return result.copyWith(
          hiveOptions: [
            for (final hive in hives)
              if (hive.apiaryId == preferApiaryId && canInspect(hive)) hive,
          ],
        );
      case AddHiveVoiceCommand():
        final apiaryId =
            preferApiaryId ??
            (apiaries.length == 1 ? apiaries.single.id : null);
        return result.copyWith(
          apiaryId: apiaryId,
          apiaryOptions: apiaryId == null ? apiaries : const [],
        );
      case TaskVoiceCommand(:final hiveNumber):
        final hive = hiveNumber == null
            ? null
            : hivesForNumber(
                hiveNumber,
                hives,
                preferApiaryId: preferApiaryId,
              ).singleOrNull;
        return result.copyWith(apiaryId: hive?.apiaryId ?? preferApiaryId);
      case UnknownVoiceCommand():
        return result;
    }
  }

  void chooseHive(Hive hive) {
    if (state case final result?) {
      state = result.copyWith(hive: hive, hiveOptions: const []);
    }
  }

  void chooseApiary(String apiaryId) {
    if (state case final result?) {
      state = result.copyWith(apiaryId: apiaryId, apiaryOptions: const []);
    }
  }

  /// Yeniden söylemek için başa döner.
  void clear() => state = null;

  /// Komutun formunu söylenenlerle açacak rota; muayenede söylenenler
  /// forma bırakılır. Hazır değilse null.
  String? confirm() {
    final result = state;
    if (result == null || !result.ready) return null;
    final hive = result.hive;
    if (result.command case InspectVoiceCommand(:final inspection)
        when hive != null && !inspection.isEmpty) {
      ref
          .read(voiceInspectionHandoffProvider.notifier)
          .put(hive.id, inspection);
    }
    return switch (result.command) {
      InspectVoiceCommand() when hive != null => AppRoutes.hiveInspect(
        hive.apiaryId,
        hive.id,
      ),
      FeedVoiceCommand(:final kind, :final amount, :final wholeApiary)
          when hive != null =>
        AppRoutes.hiveFeed(
          hive.apiaryId,
          hive.id,
          wholeApiary: wholeApiary,
          kind: kind,
          amount: amount == null ? null : voiceFeedingAmount(amount),
        ),
      AddHiveVoiceCommand(:final hiveNumber) => AppRoutes.hiveNew(
        result.apiaryId!,
        number: hiveNumber,
      ),
      TaskVoiceCommand(:final title, :final day) => AppRoutes.taskNewSuggested(
        day: day,
        apiaryId: result.apiaryId,
        title: title.isEmpty ? null : title,
      ),
      _ => null,
    };
  }
}
