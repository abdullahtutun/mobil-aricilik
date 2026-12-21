import 'dart:math' as math;

import 'package:mobil_arici/features/apiaries/domain/apiary.dart';
import 'package:mobil_arici/features/hives/domain/hive.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_rules.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';

/// Sesle doldurulan muayenede ne oldu: yazılan alanlar ve işlemler;
/// `superBlocked`: bal katı söylendi ama kovan ilacın bekleme süresinde,
/// bal katı yazılmadı (formda elle, gerekçesiyle eklenir).
typedef VoiceFill = ({
  Set<InspectionField> fields,
  Set<InspectionAction> actions,
  bool superBlocked,
});

/// [voice]'ta söylenen alanları [draft]'a yazar; söylenmeyenler olduğu
/// gibi kalır. Yazılan alan artık öneri değil. İşlemler eklenir, var olan
/// silinmez. [withdrawalLocked] ise bal katı yazılmaz.
({InspectionDraft draft, VoiceFill fill}) applyVoiceInspection(
  InspectionDraft draft,
  VoiceInspection voice, {
  required bool withdrawalLocked,
}) {
  final said = voice.values;
  // Söylenenler ve silinenler, taslağın üstüne.
  var values = mergeVoiceInspection(
    VoiceInspection(values: draft.values),
    voice.copyWith(values: said.copyWith(actions: const {})),
  ).values;
  final superBlocked =
      withdrawalLocked &&
      said.actions.contains(InspectionAction.superAdded) &&
      !draft.values.actions.contains(InspectionAction.superAdded);
  final actions = {
    for (final action in said.actions)
      if (!(superBlocked && action == InspectionAction.superAdded)) action,
  };
  values = values.copyWith(actions: {...values.actions, ...actions});
  return (
    draft: draft.copyWith(
      values: values,
      suggested: draft.suggested
          .difference(voice.fields)
          .difference(voice.cleared),
    ),
    fill: (
      fields: {...voice.fields, ...voice.cleared},
      actions: actions,
      superBlocked: superBlocked,
    ),
  );
}

/// Söylenen numaradaki, muayene edilebilen kovanlar (numara sırasıyla).
/// [preferApiaryId] arılığında o numara varsa yalnız oradakiler.
List<Hive> hivesForNumber(
  String number,
  List<Hive> hives, {
  String? preferApiaryId,
}) {
  final matches = [
    for (final hive in hives)
      if (canInspect(hive) && hive.number.trim() == number) hive,
  ];
  final preferred = [
    for (final hive in matches)
      if (hive.apiaryId == preferApiaryId) hive,
  ];
  return preferred.isNotEmpty ? preferred : matches;
}

/// Adı söylenen arılıklar: adının her sözcüğü söylenende geçiyor ("Çamlık"
/// "çamlığa"yı da tutar; sözcüğün son harfi ek alırken değişebilir).
List<Apiary> apiariesNamedIn(
  String transcript,
  List<Apiary> apiaries,
  VoiceGrammar grammar,
) {
  final said = grammar.tokenize(transcript).map((t) => t.word).toList();
  bool heard(String word) {
    final stem = word.length >= 4 ? word.substring(0, word.length - 1) : word;
    return said.any((w) => w == word || w.startsWith(stem));
  }

  return [
    for (final apiary in apiaries)
      if (grammar.tokenize(apiary.name).map((t) => t.word).toList()
          case final words when words.isNotEmpty && words.every(heard))
        apiary,
  ];
}

/// Sesle söylenen besleme miktarı formun tam sayı biriminde; en az 1.
int voiceFeedingAmount(double amount) => math.max(1, amount.round());
