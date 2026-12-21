import 'package:flutter/material.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/core/services/speech_recognizer.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/inspections/presentation/widgets/inspection_labels.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';

extension SpeechFailureMessage on SpeechFailure {
  String message(AppLocalizations l10n) => switch (this) {
    SpeechFailure.permissionDenied => l10n.voiceFailurePermission,
    SpeechFailure.unavailable => l10n.voiceFailureUnavailable,
    SpeechFailure.noMatch => l10n.voiceFailureNoMatch,
    SpeechFailure.network => l10n.voiceFailureNetwork,
    SpeechFailure.failed => l10n.voiceFailureGeneric,
  };
}

extension VoiceCommandLabel on VoiceCommand {
  /// Komutun adı: "Muayene", "Besleme"; anlaşılmadıysa "Anlayamadım".
  String title(AppLocalizations l10n) => switch (this) {
    InspectVoiceCommand() => l10n.voiceCommandInspect,
    FeedVoiceCommand() => l10n.voiceCommandFeed,
    AddHiveVoiceCommand() => l10n.voiceCommandAddHive,
    TaskVoiceCommand() => l10n.voiceCommandTask,
    RecordVoiceCommand(kind: VoiceRecordKind.treat) => l10n.voiceCommandTreat,
    RecordVoiceCommand(kind: VoiceRecordKind.varroa) => l10n.voiceCommandVarroa,
    RecordVoiceCommand(kind: VoiceRecordKind.queen) => l10n.voiceCommandQueen,
    RecordVoiceCommand(kind: VoiceRecordKind.harvest) =>
      l10n.voiceCommandHarvest,
    QueryVoiceCommand(kind: VoiceQueryKind.lastInspection) =>
      l10n.voiceCommandLastInspection,
    QueryVoiceCommand(kind: VoiceQueryKind.today) => l10n.voiceCommandToday,
    UnknownVoiceCommand() => l10n.voiceUnknownTitle,
  };

  IconData get icon => switch (this) {
    InspectVoiceCommand() => Icons.fact_check_outlined,
    FeedVoiceCommand() => Icons.water_drop_outlined,
    AddHiveVoiceCommand() => Icons.add_box_outlined,
    TaskVoiceCommand() => Icons.task_alt_rounded,
    RecordVoiceCommand(kind: VoiceRecordKind.treat) =>
      Icons.medication_outlined,
    RecordVoiceCommand(kind: VoiceRecordKind.varroa) =>
      Icons.bug_report_outlined,
    RecordVoiceCommand(kind: VoiceRecordKind.queen) =>
      Icons.star_outline_rounded,
    RecordVoiceCommand(kind: VoiceRecordKind.harvest) => Icons.hive_outlined,
    QueryVoiceCommand(kind: VoiceQueryKind.lastInspection) =>
      Icons.history_rounded,
    QueryVoiceCommand(kind: VoiceQueryKind.today) => Icons.today_rounded,
    UnknownVoiceCommand() => Icons.help_outline_rounded,
  };

  /// Formu açan düğmenin etiketi.
  String openLabel(AppLocalizations l10n) => switch (this) {
    InspectVoiceCommand() => l10n.voiceOpenInspection,
    FeedVoiceCommand() => l10n.voiceOpenFeeding,
    AddHiveVoiceCommand() => l10n.voiceOpenHiveForm,
    RecordVoiceCommand(kind: VoiceRecordKind.treat) => l10n.voiceOpenTreatment,
    RecordVoiceCommand(kind: VoiceRecordKind.varroa) => l10n.voiceOpenVarroa,
    RecordVoiceCommand(kind: VoiceRecordKind.queen) => l10n.voiceOpenQueen,
    RecordVoiceCommand(kind: VoiceRecordKind.harvest) => l10n.voiceOpenHarvest,
    QueryVoiceCommand() => l10n.voiceDone,
    TaskVoiceCommand() || UnknownVoiceCommand() => l10n.voiceOpenTask,
  };
}

/// Sesle doldurulan muayene alanlarının adları, formdaki sırayla; işlemler
/// sonda.
List<String> voiceFillNames(AppLocalizations l10n, VoiceFill fill) => [
  for (final field in InspectionField.values)
    if (fill.fields.contains(field)) field.label(l10n),
  for (final action in InspectionAction.values)
    if (fill.actions.contains(action)) action.label(l10n),
];

extension on InspectionField {
  String label(AppLocalizations l10n) => switch (this) {
    InspectionField.queenState => l10n.inspectionQueen,
    InspectionField.beeFrames => l10n.inspectionBeeFrames,
    InspectionField.broodFrames => l10n.inspectionBroodFrames,
    InspectionField.honeyFrames => l10n.inspectionHoneyFrames,
    InspectionField.temperament => l10n.inspectionTemperament,
    InspectionField.swarmSigns => l10n.inspectionSwarmSigns,
    InspectionField.queenCells => l10n.inspectionQueenCells,
    InspectionField.diseaseSuspected => l10n.inspectionDisease,
  };
}

/// Söylenen muayenenin satırları ("Ana arı: Görüldü"); yalnız söylenen
/// alanlar.
List<String> voiceInspectionSummary(
  AppLocalizations l10n,
  VoiceInspection inspection,
) => inspectionSummary(l10n, inspection.values);
