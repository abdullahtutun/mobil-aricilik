import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_misses.dart';
import 'package:mobil_arici/features/voice/domain/voice_server_command.dart';

void main() {
  group('voiceCommandFromServer', () {
    test('yeni türler: ilaç, hasat, soru', () {
      final treat = voiceCommandFromServer({
        'kind': 'treat',
        'hive_number': '4',
        'whole_apiary': true,
      }) as RecordVoiceCommand;
      expect(treat.kind, VoiceRecordKind.treat);
      expect(treat.wholeApiary, isTrue);
      expect(
        (voiceCommandFromServer({
          'kind': 'harvest',
        }) as RecordVoiceCommand).kind,
        VoiceRecordKind.harvest,
      );
      final query = voiceCommandFromServer({
        'kind': 'last_inspection',
        'hive_number': '12',
      }) as QueryVoiceCommand;
      expect(query.hiveNumber, '12');
    });

    test('muayene: söylenen alanlar ve işlemler; tanınmayan atlanır', () {
      final command = voiceCommandFromServer({
        'kind': 'inspect',
        'hive_number': '12',
        'queen_state': 'seen',
        'bee_frames': 7,
        'brood_frames': null,
        'temperament': 'grumpy',
        'actions': ['super_added', 'painted'],
        'save': true,
      }) as InspectVoiceCommand;
      expect(command.hiveNumber, '12');
      expect(command.inspection.fields, {
        InspectionField.queenState,
        InspectionField.beeFrames,
      });
      expect(command.inspection.values.queenState, QueenState.seen);
      expect(command.inspection.values.actions, {InspectionAction.superAdded});
      expect(command.inspection.save, isTrue);
    });

    test('besleme, kovan, görev, bilinmeyen', () {
      final feed = voiceCommandFromServer({
        'kind': 'feed',
        'feeding_kind': 'syrup_2_1',
        'amount': 1.5,
        'whole_apiary': true,
      }) as FeedVoiceCommand;
      expect(feed.kind, FeedingKind.syrup2to1);
      expect(feed.amount, 1.5);
      expect(feed.wholeApiary, isTrue);

      expect(
        voiceCommandFromServer({'kind': 'add_hive', 'hive_number': '9'}),
        isA<AddHiveVoiceCommand>(),
      );
      final task = voiceCommandFromServer({
        'kind': 'task',
        'task_title': 'İlaç şeritlerini çıkar',
        'task_day': '2026-12-25',
      }) as TaskVoiceCommand;
      expect(task.day, DateTime(2026, 12, 25));
      expect(voiceCommandFromServer({'kind': 'x'}), isA<UnknownVoiceCommand>());
    });
  });

  group('anlaşılamayan cümleler', () {
    test('en yeni başta, tekrar yok, boş yok, sınırlı', () {
      var misses = addVoiceMiss(const [], 'bir');
      misses = addVoiceMiss(misses, 'iki');
      misses = addVoiceMiss(misses, 'BİR');
      misses = addVoiceMiss(misses, '  ');
      expect(misses, ['BİR', 'iki']);
      for (var i = 0; i < 50; i++) {
        misses = addVoiceMiss(misses, 'c$i');
      }
      expect(misses, hasLength(voiceMissesMax));
      expect(misses.first, 'c49');
    });

    test('geri bildirim metni başlık, dil ve satırlar', () {
      final message = voiceMissesMessage(
        ['kovanlara mama verdim'],
        header: 'Anlaşılmayan',
        languageCode: 'tr',
      );
      expect(message, 'Anlaşılmayan (tr)\n\n• kovanlara mama verdim');
    });
  });
}
