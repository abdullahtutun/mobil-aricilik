import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';

/// "Asistana nasıl söylenir" rehberindeki her örnek, kendi dilinin
/// sözlüğüyle anlatıldığı işi yapmalı; rehber asistanla çelişmesin.
void main() {
  // Pazartesi; cuma 25 Aralık.
  final today = DateTime(2026, 12, 21);
  final friday = DateTime(2026, 12, 25);

  for (final code in ['tr', 'en', 'de', 'es', 'pt', 'ru', 'uk', 'fa', 'hi']) {
    group('$code rehber örnekleri', () {
      final grammar = VoiceGrammar.forLanguage(code)!;
      final arb = jsonDecode(
        File('lib/core/l10n/app_$code.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      String example(String key) => arb[key] as String;

      VoiceCommand parse(String key) {
        final text = example(key);
        final commands = parseVoiceCommands(text, grammar, today: today);
        expect(commands, hasLength(1), reason: text);
        // Rehber koyu yazılan sözcüklerle öğretir; hiç koyu yoksa öğretmez.
        final words = voiceExampleWords(text, grammar, today: today);
        expect(words.any((w) => w.understood), isTrue, reason: text);
        return commands.single.command;
      }

      test('muayene: ana yok, sinirli', () {
        final text = example('voiceGuideInspectNone');
        final command = parse('voiceGuideInspectNone') as InspectVoiceCommand;
        final values = command.inspection.values;
        expect(command.hiveNumber, '7', reason: text);
        expect(values.queenState, QueenState.none, reason: text);
        expect(values.temperament, Temperament.nervous, reason: text);
      });

      test('muayene: oğul memesi ve bal katı', () {
        final text = example('voiceGuideInspectCells');
        final command = parse('voiceGuideInspectCells') as InspectVoiceCommand;
        final values = command.inspection.values;
        expect(command.hiveNumber, '3', reason: text);
        expect(values.queenCells, QueenCells.swarm, reason: text);
        expect(values.actions, contains(InspectionAction.superAdded));
      });

      test('bütün arılığa kek', () {
        final text = example('voiceGuideFeedAll');
        final command = parse('voiceGuideFeedAll') as FeedVoiceCommand;
        expect(command.wholeApiary, isTrue, reason: text);
        expect(command.kind, FeedingKind.beeCake, reason: text);
        expect(command.amount, isNotNull, reason: text);
      });

      test('varroa, ana arı, hasat', () {
        final varroa = parse('voiceGuideVarroa') as RecordVoiceCommand;
        expect(varroa.kind, VoiceRecordKind.varroa);
        expect(varroa.hiveNumber, '8', reason: example('voiceGuideVarroa'));
        final queen = parse('voiceGuideQueen') as RecordVoiceCommand;
        expect(queen.kind, VoiceRecordKind.queen);
        expect(queen.hiveNumber, '4', reason: example('voiceGuideQueen'));
        final harvest = parse('voiceGuideHarvest') as RecordVoiceCommand;
        expect(harvest.kind, VoiceRecordKind.harvest);
      });

      test('cuma günü görev', () {
        final text = example('voiceGuideTaskDay');
        final command = parse('voiceGuideTaskDay') as TaskVoiceCommand;
        expect(command.day, friday, reason: text);
        expect(command.title, isNotEmpty, reason: text);
      });

      test('bugünkü işler sorusu', () {
        final command = parse('voiceGuideToday') as QueryVoiceCommand;
        expect(command.kind, VoiceQueryKind.today);
      });

      test('birden çok iş', () {
        final text = example('voiceGuideMany');
        final commands = parseVoiceCommands(text, grammar, today: today);
        expect(commands, hasLength(2), reason: text);
        final feed = commands.first.command as FeedVoiceCommand;
        expect(feed.hiveNumber, '5', reason: text);
        final add = commands.last.command as AddHiveVoiceCommand;
        expect(add.hiveNumber, '15', reason: text);
      });

      test('düzeltmeler', () {
        final inspection = parseVoiceCommand(
          example('voiceExampleInspect'),
          grammar,
          today: today,
        ) as InspectVoiceCommand;
        InspectVoiceCommand refine(String key) =>
            refineVoiceCommand(inspection, example(key), grammar, today: today)
                as InspectVoiceCommand;

        final frames = refine('voiceGuideCorrectFrames');
        expect(
          frames.inspection.values.beeFrames,
          8,
          reason: example('voiceGuideCorrectFrames'),
        );
        expect(frames.inspection.values.queenState, QueenState.seen);
        final cleared = refine('voiceGuideCorrectClear');
        expect(
          cleared.inspection.values.queenState,
          isNull,
          reason: example('voiceGuideCorrectClear'),
        );
        expect(cleared.inspection.values.beeFrames, 7);
        final hive = refine('voiceGuideCorrectHive');
        expect(hive.hiveNumber, '9', reason: example('voiceGuideCorrectHive'));
        expect(hive.inspection.values.beeFrames, 7);
      });
    });
  }

  group('örnek sözcükleri', () {
    test('yazıldığı gibi kalır, dinlenenler işaretli', () {
      final words = voiceExampleWords(
        '“7 numara, ana yok, sinirli”',
        turkishVoiceGrammar,
        today: today,
      );
      expect(words.map((w) => w.word), [
        '“7',
        'numara,',
        'ana',
        'yok,',
        'sinirli”',
      ]);
      expect(words.every((w) => w.understood), isTrue);
    });

    test('anlamı olmayan sözcük düz kalır', () {
      final words = voiceExampleWords(
        'Cuma günü kovanlara bakmayı hatırlat',
        turkishVoiceGrammar,
        today: today,
      );
      final understood = {
        for (final w in words)
          if (w.understood) w.word,
      };
      expect(understood, containsAll(['Cuma', 'hatırlat']));
      expect(understood, isNot(contains('bakmayı')));
    });
  });
}
