import 'package:mobil_arici/core/db/server_enum.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';

/// Sunucunun internetle anladığı komut (`POST /api/app/voice/interpret`,
/// `server/internal/voice` `Interpretation`) telefondaki komuta. Tanınmayan
/// değer atlanır; alan söylenmediyse null gelir.
VoiceCommand voiceCommandFromServer(Map<String, Object?> json) {
  String? text(String key) => switch (json[key]) {
    final String value when value.trim().isNotEmpty => value.trim(),
    _ => null,
  };
  int? integer(String key) => (json[key] as num?)?.toInt();
  bool? flag(String key) => json[key] as bool?;
  T? choice<T extends ServerEnum>(List<T> values, String key) {
    final value = json[key];
    for (final candidate in values) {
      if (candidate.value == value) return candidate;
    }
    return null;
  }

  final hiveNumber = text('hive_number');
  switch (json['kind']) {
    case 'inspect':
      final fields = <InspectionField>{};
      T? field<T>(InspectionField name, T? value) {
        if (value != null) fields.add(name);
        return value;
      }

      final values = InspectionValues(
        queenState: field(
          InspectionField.queenState,
          choice(QueenState.values, 'queen_state'),
        ),
        beeFrames: field(InspectionField.beeFrames, integer('bee_frames')),
        broodFrames: field(
          InspectionField.broodFrames,
          integer('brood_frames'),
        ),
        honeyFrames: field(
          InspectionField.honeyFrames,
          integer('honey_frames'),
        ),
        temperament: field(
          InspectionField.temperament,
          choice(Temperament.values, 'temperament'),
        ),
        swarmSigns: field(InspectionField.swarmSigns, flag('swarm_signs')),
        queenCells: field(
          InspectionField.queenCells,
          choice(QueenCells.values, 'queen_cells'),
        ),
        diseaseSuspected: field(
          InspectionField.diseaseSuspected,
          flag('disease_suspected'),
        ),
        actions: {
          for (final action in InspectionAction.values)
            if ((json['actions'] as List<Object?>? ?? const []).contains(
              action.value,
            ))
              action,
        },
      );
      return InspectVoiceCommand(
        hiveNumber: hiveNumber,
        inspection: VoiceInspection(
          values: values,
          fields: fields,
          save: flag('save') ?? false,
        ),
      );
    case 'feed':
      final amount = (json['amount'] as num?)?.toDouble();
      return FeedVoiceCommand(
        hiveNumber: hiveNumber,
        kind: choice(FeedingKind.values, 'feeding_kind'),
        amount: amount != null && amount > 0 ? amount : null,
        wholeApiary: flag('whole_apiary') ?? false,
      );
    case 'add_hive':
      return AddHiveVoiceCommand(hiveNumber: hiveNumber);
    case 'task':
      final day = DateTime.tryParse(text('task_day') ?? '');
      return TaskVoiceCommand(
        title: text('task_title') ?? '',
        day: day == null ? null : DateTime(day.year, day.month, day.day),
        hiveNumber: hiveNumber,
      );
    case 'treat':
      return RecordVoiceCommand(
        kind: VoiceRecordKind.treat,
        hiveNumber: hiveNumber,
        wholeApiary: flag('whole_apiary') ?? false,
      );
    case 'varroa':
      return RecordVoiceCommand(
        kind: VoiceRecordKind.varroa,
        hiveNumber: hiveNumber,
      );
    case 'queen':
      return RecordVoiceCommand(
        kind: VoiceRecordKind.queen,
        hiveNumber: hiveNumber,
      );
    case 'harvest':
      return const RecordVoiceCommand(kind: VoiceRecordKind.harvest);
    case 'last_inspection':
      return QueryVoiceCommand(
        kind: VoiceQueryKind.lastInspection,
        hiveNumber: hiveNumber,
      );
    case 'today':
      return const QueryVoiceCommand(kind: VoiceQueryKind.today);
    default:
      return const UnknownVoiceCommand();
  }
}
