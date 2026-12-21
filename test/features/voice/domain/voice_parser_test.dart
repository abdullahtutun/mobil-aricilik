import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';

void main() {
  // Pazartesi.
  final today = DateTime(2026, 12, 21);
  final tr = turkishVoiceGrammar;
  final en = englishVoiceGrammar;

  VoiceCommand parse(String text, [VoiceGrammar? grammar]) =>
      parseVoiceCommand(text, grammar ?? tr, today: today);

  InspectVoiceCommand inspect(String text, [VoiceGrammar? grammar]) =>
      parse(text, grammar) as InspectVoiceCommand;

  group('tokenize', () {
    test('Türkçe sayı sözcükleri rakama döner, ekli de olsa', () {
      final words = tr
          .tokenize('On iki numaralı kovan, beşe, dördüncü, iki yüz on')
          .map((t) => t.word);
      expect(words, ['12', 'numaralı', 'kovan', '5', '4', '210']);
    });

    test('ondalık, buçuk, yarım ve oran', () {
      expect(tr.tokenize('1,5 litre').first.number, 1.5);
      expect(tr.tokenize('bir buçuk litre').first.number, 1.5);
      expect(tr.tokenize('yarım kilo').first.number, 0.5);
      expect(tr.tokenize("1'e 1 şurup").first.word, '1x1');
      expect(tr.tokenize('2:1 şurup').first.word, '2x1');
      expect(tr.tokenize('ikiye bir şurup').first.word, '2x1');
    });

    test('Türkçe büyük harf: I ı, İ i', () {
      expect(tr.tokenize('IZGARA İLAÇ').map((t) => t.word), ['ızgara', 'ilaç']);
    });

    test('bağlaç ve noktalama cümle parçasını böler', () {
      final tokens = tr.tokenize('ana yok, ama yumurta var');
      expect(tokens.map((t) => t.clause), [0, 0, 2, 2]);
    });
  });

  group('muayene', () {
    test('tam bir Türkçe muayene', () {
      final command = inspect(
        '12 numaralı kovan ana var 7 çerçeve arılı yavrulu 4 '
        'ballı 3 sakin oğul belirtisi yok hastalık yok',
      );
      expect(command.hiveNumber, '12');
      final values = command.inspection.values;
      expect(values.queenState, QueenState.seen);
      expect(values.beeFrames, 7);
      expect(values.broodFrames, 4);
      expect(values.honeyFrames, 3);
      expect(values.temperament, Temperament.calm);
      expect(values.swarmSigns, isFalse);
      expect(values.diseaseSuspected, isFalse);
      expect(command.inspection.fields, {
        InspectionField.queenState,
        InspectionField.beeFrames,
        InspectionField.broodFrames,
        InspectionField.honeyFrames,
        InspectionField.temperament,
        InspectionField.swarmSigns,
        InspectionField.diseaseSuspected,
      });
      expect(command.inspection.save, isFalse);
    });

    test('ana görülmedi ama taze yumurta var: yumurta', () {
      final values = inspect('kovan 3 ana görmedim ama taze yumurta var')
          .inspection
          .values;
      expect(values.queenState, QueenState.eggs);
    });

    test('ana yok ve yumurta yok: yok; anasız: yok', () {
      expect(
        inspect('5 nolu ana yok yumurta yok').inspection.values.queenState,
        QueenState.none,
      );
      expect(
        inspect('kovan 5 anasız').inspection.values.queenState,
        QueenState.none,
      );
    });

    test('ana ızgarası ana arı sayılmaz, işlem olur', () {
      final inspection = inspect('ana ızgarası taktım').inspection;
      expect(inspection.values.queenState, isNull);
      expect(inspection.values.actions, {InspectionAction.excluderFitted});
    });

    test('memeler: oğul memesi, acil meme, meme yok', () {
      final swarm = inspect('kovan 1 oğul memesi var').inspection;
      expect(swarm.values.queenCells, QueenCells.swarm);
      // "oğul memesi" oğul belirtisi alanını doldurmaz.
      expect(swarm.fields, {InspectionField.queenCells});
      expect(
        inspect('kovan 1 acil meme').inspection.values.queenCells,
        QueenCells.emergency,
      );
      expect(
        inspect('kovan 1 meme yok').inspection.values.queenCells,
        QueenCells.none,
      );
    });

    test('bal katı ekledim ballı çerçeve sayılmaz', () {
      final inspection = inspect('kovan 4 bir bal katı ekledim 6 ballı')
          .inspection;
      expect(inspection.values.actions, {InspectionAction.superAdded});
      expect(inspection.values.honeyFrames, 6);
    });

    test('sayı alan sözcüğünün ardında da olabilir', () {
      final values = inspect('muayene arılı çerçeve 8 yavrulu 5')
          .inspection
          .values;
      expect(values.beeFrames, 8);
      expect(values.broodFrames, 5);
    });

    test('sinirli, "sakin değil" sinirli', () {
      expect(
        inspect('kovan 2 çok sinirli').inspection.values.temperament,
        Temperament.nervous,
      );
      expect(
        inspect('kovan 2 sakin değil').inspection.values.temperament,
        Temperament.nervous,
      );
    });

    test('"kaydet" kaydetmeyi ister', () {
      expect(inspect('kovan 2 ana var kaydet').inspection.save, isTrue);
    });

    test('kovan numarası çerçeve sayısı olmaz', () {
      final command = inspect('7 numaralı kovan 5 arılı');
      expect(command.hiveNumber, '7');
      expect(command.inspection.values.beeFrames, 5);
    });

    test('İngilizce muayene', () {
      final command = inspect(
        'hive 12 saw the queen 7 frames of bees 3 of brood calm '
        'no swarm signs added a super',
        en,
      );
      expect(command.hiveNumber, '12');
      final values = command.inspection.values;
      expect(values.queenState, QueenState.seen);
      expect(values.beeFrames, 7);
      expect(values.broodFrames, 3);
      expect(values.temperament, Temperament.calm);
      expect(values.swarmSigns, isFalse);
      expect(values.actions, {InspectionAction.superAdded});
    });

    test("İngilizce: didn't see the queen but eggs", () {
      expect(
        inspect(
          "hive 2 didn't see the queen but eggs",
          en,
        ).inspection.values.queenState,
        QueenState.eggs,
      );
    });

    test('açık formda: yalnız alanlar', () {
      final inspection = parseVoiceInspectionText(
        'ana var dokuz arılı kaydet',
        tr,
      );
      expect(inspection.values.queenState, QueenState.seen);
      expect(inspection.values.beeFrames, 9);
      expect(inspection.save, isTrue);
    });
  });

  group('besleme', () {
    test('kovana litre şurup', () {
      final command =
          parse('5 numaraya 2 litre 1e1 şurup ver') as FeedVoiceCommand;
      expect(command.hiveNumber, '5');
      expect(command.kind, FeedingKind.syrup1to1);
      expect(command.amount, 2);
      expect(command.wholeApiary, isFalse);
    });

    test('arılığın tümüne kek', () {
      final command = parse('hepsine yarım kilo kek') as FeedVoiceCommand;
      expect(command.kind, FeedingKind.beeCake);
      expect(command.amount, 0.5);
      expect(command.wholeApiary, isTrue);
    });

    test('oranı söylenmeyen şurup: tür formda seçilir', () {
      final command = parse('kovan 3 şurup verdim') as FeedVoiceCommand;
      expect(command.kind, isNull);
      expect(command.hiveNumber, '3');
    });

    test('kışlık şurup 2:1, polen tuzağı polen ikamesi değil', () {
      expect(
        (parse('kovan 1 kışlık şurup') as FeedVoiceCommand).kind,
        FeedingKind.syrup2to1,
      );
      expect(parse('kovan 1 polen tuzağı taktım'), isA<InspectVoiceCommand>());
    });

    test('İngilizce', () {
      final command =
          parse('feed hive 4 one liter of heavy syrup', en) as FeedVoiceCommand;
      expect(command.hiveNumber, '4');
      expect(command.kind, FeedingKind.syrup2to1);
      expect(command.amount, 1);
    });
  });

  group('kovan ekleme', () {
    test('numarasıyla', () {
      final command = parse('yeni kovan 14') as AddHiveVoiceCommand;
      expect(command.hiveNumber, '14');
      expect(
        (parse(
          'Çamlık arılığına 15 numaralı kovan ekle',
        ) as AddHiveVoiceCommand).hiveNumber,
        '15',
      );
      expect(
        (parse('add hive number 3', en) as AddHiveVoiceCommand).hiveNumber,
        '3',
      );
    });
  });

  group('görev', () {
    test('yarın', () {
      final command = parse(
        'yarın 3 numaralı kovanı beslemeyi hatırlat',
      ) as TaskVoiceCommand;
      expect(command.day, DateTime(2026, 12, 22));
      expect(command.hiveNumber, '3');
      expect(command.title, '3 numaralı kovanı beslemeyi');
    });

    test('gün sonra, hafta sonra, haftanın günü', () {
      expect(
        (parse('3 gün sonra ilaç şeritlerini çıkar') as TaskVoiceCommand).day,
        DateTime(2026, 12, 24),
      );
      expect(
        (parse('2 hafta sonra hasat görevi') as TaskVoiceCommand).day,
        DateTime(2027, 1, 4),
      );
      // Bugün pazartesi: "pazartesi" gelecek hafta.
      expect(
        (parse('pazartesi kat ver görevi') as TaskVoiceCommand).day,
        DateTime(2026, 12, 28),
      );
      expect(
        (parse('cuma günü şurup al') as TaskVoiceCommand).day,
        DateTime(2026, 12, 25),
      );
    });

    test('günsüz görev, başlığın ilk harfi büyük', () {
      final command = parse('görev ilaç sipariş et') as TaskVoiceCommand;
      expect(command.day, isNull);
      expect(command.title, 'İlaç sipariş et');
    });

    test('İngilizce', () {
      final command = parse(
        'remind me to order foundation in 3 days',
        en,
      ) as TaskVoiceCommand;
      expect(command.day, DateTime(2026, 12, 24));
      expect(command.title, 'Order foundation');
    });
  });

  test('anlaşılmayan', () {
    expect(parse('merhaba nasılsın'), isA<UnknownVoiceCommand>());
    expect(parse(''), isA<UnknownVoiceCommand>());
  });

  test('desteklenen diller', () {
    expect(VoiceGrammar.forLanguage('tr'), same(tr));
    expect(VoiceGrammar.forLanguage('en'), same(en));
    expect(VoiceGrammar.forLanguage('de'), isNull);
  });
}
