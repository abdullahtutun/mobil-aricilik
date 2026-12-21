import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';

void main() {
  final today = DateTime(2026, 12, 21);
  final tr = turkishVoiceGrammar;
  final en = englishVoiceGrammar;

  VoiceCommand parse(String text, [VoiceGrammar? grammar]) =>
      parseVoiceCommand(text, grammar ?? tr, today: today);

  VoiceCommand refine(VoiceCommand previous, String text, [VoiceGrammar? g]) =>
      refineVoiceCommand(previous, text, g ?? tr, today: today);

  group('silme', () {
    test('"anayı sil" ana alanını siler, diğerleri kalır', () {
      final voice = parseVoiceInspectionText('anayı sil, 7 arılı', tr);
      expect(voice.cleared, {InspectionField.queenState});
      expect(voice.fields, {InspectionField.beeFrames});
      expect(voice.isEmpty, isFalse);
    });

    test('sayısız çerçeve adı ve mizaç silinir', () {
      final voice = parseVoiceInspectionText(
        'ballı çerçeveyi kaldır ve mizacı sil',
        tr,
      );
      expect(voice.cleared, {
        InspectionField.honeyFrames,
        InspectionField.temperament,
      });
    });

    test('İngilizce "clear the queen"', () {
      final voice = parseVoiceInspectionText('clear the queen', en);
      expect(voice.cleared, {InspectionField.queenState});
    });

    test('forma uygulanınca alan boşalır ve öneri olmaktan çıkar', () {
      const before = InspectionDraft(
        values: InspectionValues(
          queenState: QueenState.seen,
          beeFrames: 6,
          actions: {InspectionAction.fed},
        ),
        suggested: {InspectionField.queenState},
      );
      final voice = parseVoiceInspectionText('anayı sil, 8 arılı', tr);
      final (:draft, :fill) = applyVoiceInspection(
        before,
        voice,
        withdrawalLocked: false,
      );
      expect(draft.values.queenState, isNull);
      expect(draft.values.beeFrames, 8);
      expect(draft.values.actions, {InspectionAction.fed});
      expect(draft.suggested, isEmpty);
      expect(fill.fields, contains(InspectionField.queenState));
    });
  });

  group('düzeltme', () {
    final inspection = parse('12 numaralı kovan ana var 7 arılı');

    test('"hayır, 8 çerçeve arılı" yalnız o alanı değiştirir', () {
      final fixed = refine(inspection, 'hayır, 8 arılı') as InspectVoiceCommand;
      expect(fixed.hiveNumber, '12');
      expect(fixed.inspection.values.beeFrames, 8);
      expect(fixed.inspection.values.queenState, QueenState.seen);
    });

    test('"anayı sil" önceki muayeneden alanı çıkarır', () {
      final fixed = refine(inspection, 'anayı sil') as InspectVoiceCommand;
      expect(fixed.inspection.fields, {InspectionField.beeFrames});
      expect(fixed.inspection.values.queenState, isNull);
    });

    test('yalnız sayı söylenince kovan numarası olur', () {
      final noHive = parse('ana var');
      final fixed = refine(noHive, 'on iki') as InspectVoiceCommand;
      expect(fixed.hiveNumber, '12');
      expect(fixed.inspection.values.queenState, QueenState.seen);
    });

    test('beslemede birimli sayı miktar, birimsiz sayı kovan', () {
      final feed = parse('5 numaraya şurup ver') as FeedVoiceCommand;
      final amount = refine(feed, 'hayır 3 litre') as FeedVoiceCommand;
      expect(amount.amount, 3);
      expect(amount.hiveNumber, '5');
      final hive = refine(feed, '7') as FeedVoiceCommand;
      expect(hive.hiveNumber, '7');
      final kind = refine(feed, 'kek') as FeedVoiceCommand;
      expect(kind.kind, FeedingKind.beeCake);
    });

    test('görevde gün düzeltilir, başlık kalır', () {
      final task = parse('yarın ilaç şeritlerini çıkarmayı hatırlat');
      final fixed = refine(task, 'hayır cuma') as TaskVoiceCommand;
      expect(fixed.day, DateTime(2026, 12, 25));
      expect(fixed.title, (task as TaskVoiceCommand).title);
    });

    test('yeni kovanın numarası', () {
      final add = parse('yeni kovan ekle');
      final fixed = refine(add, '15') as AddHiveVoiceCommand;
      expect(fixed.hiveNumber, '15');
    });

    test('başka türde tam komut öncekinin yerine geçer', () {
      final next = refine(inspection, '5 numaraya 2 litre şurup ver');
      expect(next, isA<FeedVoiceCommand>());
    });
  });

  test('"sıradaki" kaydetmek demek; "dur" dinlemeyi bitirir', () {
    expect(parseVoiceInspectionText('7 arılı sıradaki', tr).save, isTrue);
    expect(saysStopListening('dur', tr), isTrue);
    expect(saysStopListening('7 arılı', tr), isFalse);
  });
}
