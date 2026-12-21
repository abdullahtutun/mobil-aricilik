import 'dart:async';

import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/services/connectivity_service_provider.dart';
import 'package:mobil_arici/core/utils/natural_order.dart';
import 'package:mobil_arici/features/apiaries/domain/apiary.dart';
import 'package:mobil_arici/features/apiaries/presentation/apiary_providers.dart';
import 'package:mobil_arici/features/hives/domain/hive.dart';
import 'package:mobil_arici/features/hives/presentation/hive_providers.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_rules.dart';
import 'package:mobil_arici/features/inspections/presentation/inspection_providers.dart';
import 'package:mobil_arici/features/organization/presentation/organization_providers.dart';
import 'package:mobil_arici/features/tasks/domain/task.dart';
import 'package:mobil_arici/features/tasks/presentation/task_providers.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';
import 'package:mobil_arici/features/voice/presentation/voice_inspection_handoff.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'voice_assistant_controller.freezed.dart';
part 'voice_assistant_controller.g.dart';

/// Söylenenin anlaşılan hâli: komut ve gittiği kovan ya da arılık.
@freezed
abstract class VoiceAssistantResult with _$VoiceAssistantResult {
  const factory({
    required String transcript,
    required VoiceCommand command,

    /// Sonradan söylenen düzeltmeler ve cevaplar ("hayır, 8 çerçeve").
    @Default(<String>[]) List<String> corrections,

    /// Aynı cümlede söylenen sonraki komutlar; bu açılınca sırada bekler.
    @Default(<VoiceUtterance>[]) List<VoiceUtterance> pending,

    /// Telefon anlamadı, internetle anlaşıldı; arıcı daha dikkatli bakar.
    @Default(false) bool online,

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

/// Asistanın sesle sorduğu: komutu tamamlamak için eksik olan.
enum VoiceQuestion { hive, apiary }

/// Sesle sorulana yerel kayıtlardan cevap; ekranda yazılır, sesle okunur.
sealed class VoiceQueryAnswer {
  const new();
}

/// Kovanın son muayenesi; hiç muayene edilmediyse [at] null.
final class LastInspectionAnswer extends VoiceQueryAnswer {
  const new({required this.hive, this.at});

  final Hive hive;
  final DateTime? at;
}

/// Bugün ve gecikmiş açık görevler, son tarih sırasıyla.
final class TodayTasksAnswer extends VoiceQueryAnswer {
  const new(this.tasks);

  final List<TaskView> tasks;
}

extension VoiceAssistantReadiness on VoiceAssistantResult {
  /// Formu açmak için eksik olan; arıcıya sesle sorulur, cevabı dinlenir.
  VoiceQuestion? get question => needsHive && this.hive == null
      ? VoiceQuestion.hive
      : needsApiary && apiaryId == null
      ? VoiceQuestion.apiary
      : null;

  /// Komut bir kovana gider.
  bool get needsHive => switch (command) {
    InspectVoiceCommand() || FeedVoiceCommand() => true,
    RecordVoiceCommand(:final kind) => kind != VoiceRecordKind.harvest,
    QueryVoiceCommand(:final kind) => kind == VoiceQueryKind.lastInspection,
    _ => false,
  };

  /// Komut bir arılığa gider.
  bool get needsApiary => switch (command) {
    AddHiveVoiceCommand() => true,
    RecordVoiceCommand(:final kind) => kind == VoiceRecordKind.harvest,
    _ => false,
  };

  /// Form açılabilir ya da soru cevaplanabilir: gereken kovan ya da
  /// arılık belli.
  bool get ready => switch (command) {
    UnknownVoiceCommand() => false,
    _ when needsHive => this.hive != null,
    _ when needsApiary => apiaryId != null,
    _ => true,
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

  static DateTime get _today {
    final now = clock.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// [transcript]'i anlar; sonuç [state]. Cümlede birden çok komut varsa
  /// ilki sonuç olur, gerisi [VoiceAssistantResult.pending]'de.
  Future<VoiceAssistantResult> interpret(
    String transcript,
    VoiceGrammar grammar,
  ) async {
    var utterances = parseVoiceCommands(transcript, grammar, today: _today);
    var online = false;
    if (utterances.every((u) => u.command is UnknownVoiceCommand)) {
      unawaited(ref.read(voiceMissRepositoryProvider).add(transcript));
      if (await _understandOnline(transcript, grammar) case final command?) {
        utterances = [VoiceUtterance(text: transcript, command: command)];
        online = true;
      }
    }
    final known = [
      for (final u in utterances)
        if (u.command is! UnknownVoiceCommand) u,
    ];
    final first = known.firstOrNull ?? utterances.first;
    final shown = await _show(first, grammar, pending: known.skip(1).toList());
    final result = shown.copyWith(transcript: transcript, online: online);
    if (ref.mounted) state = result;
    return result;
  }

  /// Telefon anlamadıysa ve internet varsa sunucuya sorar; olmazsa null.
  Future<VoiceCommand?> _understandOnline(
    String transcript,
    VoiceGrammar grammar,
  ) async {
    if (!await ref.read(connectivityServiceProvider).isOnline()) return null;
    if (!ref.mounted) return null;
    return await ref
        .read(voiceInterpreterServiceProvider)
        .interpret(
          text: transcript,
          languageCode: grammar.languageCode,
          today: _today,
        );
  }

  /// Daha önce bir cümlede söylenip sırada bekleyen komutu gösterir.
  Future<VoiceAssistantResult> resume(
    VoiceUtterance next,
    List<VoiceUtterance> pending,
    VoiceGrammar grammar,
  ) => _show(next, grammar, pending: pending);

  Future<VoiceAssistantResult> _show(
    VoiceUtterance utterance,
    VoiceGrammar grammar, {
    required List<VoiceUtterance> pending,
  }) async {
    final (:hives, :apiaries) = await _records();
    final result = _resolve(
      utterance.text,
      utterance.command,
      grammar,
      hives: hives,
      apiaries: apiaries,
    ).copyWith(pending: pending);
    if (ref.mounted) state = result;
    return result;
  }

  /// Anlaşılan komuta düzeltme ya da cevap: "hayır, 8 çerçeve", "anayı
  /// sil", "12" (hangi kovan sorusuna), "Çamlık" (hangi arılık). Önceden
  /// seçilen kovan ve arılık, düzeltme başkasını söylemedikçe kalır.
  /// Anlaşılan komut yoksa [interpret].
  Future<VoiceAssistantResult> refine(String text, VoiceGrammar grammar) async {
    final previous = state;
    if (previous == null || previous.command is UnknownVoiceCommand) {
      return await interpret(text, grammar);
    }
    final command = refineVoiceCommand(
      previous.command,
      text,
      grammar,
      today: _today,
    );
    final (:hives, :apiaries) = await _records();
    var result =
        _resolve(
          text,
          command,
          grammar,
          hives: hives,
          apiaries: apiaries,
        ).copyWith(
          transcript: previous.transcript,
          corrections: [...previous.corrections, text],
        );
    final sameKind = command.runtimeType == previous.command.runtimeType;
    if (sameKind &&
        previous.hive != null &&
        command.hiveNumber == previous.command.hiveNumber) {
      result = result.copyWith(
        hive: previous.hive,
        hiveOptions: const [],
        hiveMissing: false,
      );
    }
    if (sameKind &&
        previous.apiaryId != null &&
        apiariesNamedIn(text, apiaries, grammar).isEmpty) {
      result = result.copyWith(
        apiaryId: previous.apiaryId,
        apiaryOptions: const [],
      );
    }
    if (ref.mounted) state = result;
    return result;
  }

  Future<({List<Hive> hives, List<Apiary> apiaries})> _records() async {
    final orgId = ref.read(currentOrgIdProvider);
    final hives = orgId == null
        ? const <Hive>[]
        : await ref.read(hiveRepositoryProvider).findAll(orgId);
    final apiaries = orgId == null
        ? const <Apiary>[]
        : await ref.read(apiaryRepositoryProvider).findAll(orgId);
    return (
      hives: [...hives]..sort((a, b) => compareNatural(a.number, b.number)),
      apiaries: [...apiaries]..sort((a, b) => compareNatural(a.name, b.name)),
    );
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

    if (result.needsHive) {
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
    }
    if (result.needsApiary) {
      final apiaryId =
          preferApiaryId ?? (apiaries.length == 1 ? apiaries.single.id : null);
      return result.copyWith(
        apiaryId: apiaryId,
        apiaryOptions: apiaryId == null ? apiaries : const [],
      );
    }
    switch (command) {
      case TaskVoiceCommand(:final hiveNumber):
        final hive = hiveNumber == null
            ? null
            : hivesForNumber(
                hiveNumber,
                hives,
                preferApiaryId: preferApiaryId,
              ).singleOrNull;
        return result.copyWith(apiaryId: hive?.apiaryId ?? preferApiaryId);
      default:
        return result;
    }
  }

  /// Sesle sorulanın cevabı; komut soru değilse ya da hazır değilse null.
  Future<VoiceQueryAnswer?> answer() async {
    final result = state;
    if (result == null || !result.ready) return null;
    switch (result.command) {
      case QueryVoiceCommand(kind: VoiceQueryKind.lastInspection):
        final hive = result.hive!;
        final latest = await ref
            .read(inspectionRepositoryProvider)
            .latestByHive(hive.id);
        return LastInspectionAnswer(hive: hive, at: latest?.inspectedAt);
      case QueryVoiceCommand(kind: VoiceQueryKind.today):
        final orgId = ref.read(currentOrgIdProvider);
        if (orgId == null) return const TodayTasksAnswer([]);
        final open = await ref.read(taskRepositoryProvider).findOpen(orgId);
        final tomorrow = _today.add(const Duration(days: 1));
        return TodayTasksAnswer([
          for (final view in open)
            if (view.task.dueAt.toLocal().isBefore(tomorrow)) view,
        ]);
      default:
        return null;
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
    ref.read(voicePendingCommandsProvider.notifier).replace(result.pending);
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
      RecordVoiceCommand(kind: VoiceRecordKind.treat, :final wholeApiary)
          when hive != null =>
        AppRoutes.hiveTreat(hive.apiaryId, hive.id, wholeApiary: wholeApiary),
      RecordVoiceCommand(kind: VoiceRecordKind.varroa) when hive != null =>
        AppRoutes.hiveVarroa(hive.apiaryId, hive.id),
      RecordVoiceCommand(kind: VoiceRecordKind.queen) when hive != null =>
        AppRoutes.hiveQueenNew(hive.apiaryId, hive.id),
      RecordVoiceCommand(kind: VoiceRecordKind.harvest) =>
        AppRoutes.apiaryHarvest(result.apiaryId!),
      TaskVoiceCommand(:final title, :final day) => AppRoutes.taskNewSuggested(
        day: day,
        apiaryId: result.apiaryId,
        title: title.isEmpty ? null : title,
      ),
      _ => null,
    };
  }
}
