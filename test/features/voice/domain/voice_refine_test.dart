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

  group('eşanlamlılar ve yöresel söyleyiş', () {
    test('ballık, kurtlu, sırlı, yüksük, kireç', () {
      final voice = parseVoiceInspectionText(
        'ballık koydum, 4 kurtlu, 3 sırlı, yüksük yok, kireç var',
        tr,
      );
      expect(voice.values.actions, {InspectionAction.superAdded});
      expect(voice.values.broodFrames, 4);
      expect(voice.values.honeyFrames, 3);
      expect(voice.values.queenCells, QueenCells.none);
      expect(voice.values.diseaseSuspected, isTrue);
    });

    test('"kovanlara mama verdim" besleme; "şeker suyu" şurup', () {
      final feed = parse('hepsine mama verdim') as FeedVoiceCommand;
      expect(feed.wholeApiary, isTrue);
      final syrup = parse('5 numaraya 2 litre şeker suyu') as FeedVoiceCommand;
      expect(syrup.hiveNumber, '5');
      expect(syrup.amount, 2);
    });

    test('muayene denince besleme işlem olarak kalır', () {
      final command = parse('12 numarayı muayene ettim mama verdim');
      expect(command, isA<InspectVoiceCommand>());
    });

    test('İngilizce: honey box, sugar water, chalkbrood', () {
      final voice = parseVoiceInspectionText(
        'added a honey box, chalkbrood seen',
        en,
      );
      expect(voice.values.actions, {InspectionAction.superAdded});
      expect(voice.values.diseaseSuspected, isTrue);
      expect(parse('feed hive 3 sugar water', en), isA<FeedVoiceCommand>());
    });
  });

  group('bir cümlede birden çok komut', () {
    List<VoiceUtterance> many(String text, [VoiceGrammar? g]) =>
        parseVoiceCommands(text, g ?? tr, today: today);

    test('"5\'e şurup verdim, yarın da ilaç hatırlat" besleme ve görev', () {
      final commands = many("5'e 2 litre şurup verdim, yarın da ilaç hatırlat");
      expect(commands.map((c) => c.command.runtimeType), [
        FeedVoiceCommand,
        TaskVoiceCommand,
      ]);
      expect(commands.first.command.hiveNumber, '5');
      expect((commands.last.command as TaskVoiceCommand).day, isNotNull);
    });

    test('virgüllü muayene tek komut', () {
      final commands = many('12 numara, ana var, 7 arılı, sakin');
      expect(commands, hasLength(1));
      final inspect = commands.single.command as InspectVoiceCommand;
      expect(inspect.hiveNumber, '12');
      expect(inspect.inspection.values.beeFrames, 7);
    });

    test('"bir de" aynı türde iki komutu da ayırır', () {
      final commands = many("5'e şurup ver bir de 7'ye kek ver");
      expect(commands, hasLength(2));
      expect(commands.last.command.hiveNumber, '7');
      expect(
        (commands.last.command as FeedVoiceCommand).kind,
        FeedingKind.beeCake,
      );
    });

    test('baştaki "kovan 8," sonraki işin kovanı olur', () {
      final commands = many('kovan 8, varroa saydım');
      expect(commands, hasLength(1));
      final varroa = commands.single.command as RecordVoiceCommand;
      expect(varroa.kind, VoiceRecordKind.varroa);
      expect(varroa.hiveNumber, '8');
    });

    test('"5. kovan" sıra sayısı bölünmez', () {
      expect(many('5. kovanı muayene ettim. ana var'), hasLength(1));
    });

    test('İngilizce "and then"', () {
      final commands = many(
        'inspect hive 3 queen seen and then remind me tomorrow to add supers',
        en,
      );
      expect(commands.map((c) => c.command.runtimeType), [
        InspectVoiceCommand,
        TaskVoiceCommand,
      ]);
    });
  });

  group('yeni komutlar', () {
    test('ilaç: kovan numarası ve arılığın tümü', () {
      final one = parse("12'ye ilaç verdim") as RecordVoiceCommand;
      expect(one.kind, VoiceRecordKind.treat);
      expect(one.hiveNumber, '12');
      final all = parse('bütün kovanlara okzalik attım') as RecordVoiceCommand;
      expect(all.wholeApiary, isTrue);
    });

    test('varroa, ana ve hasat', () {
      expect(
        (parse('5 numarada varroa saydım') as RecordVoiceCommand).kind,
        VoiceRecordKind.varroa,
      );
      final queen = parse('7 numaralı kovana ana verdim') as RecordVoiceCommand;
      expect(queen.kind, VoiceRecordKind.queen);
      expect(queen.hiveNumber, '7');
      final harvest = parse('bugün bal sağdık') as RecordVoiceCommand;
      expect(harvest.kind, VoiceRecordKind.harvest);
      expect(harvest.hiveNumber, isNull);
      expect(
        (parse('requeened hive 4', en) as RecordVoiceCommand).kind,
        VoiceRecordKind.queen,
      );
    });

    test('"ana ızgarası taktım" ana vermek değil, muayene işlemi', () {
      expect(parse('ana ızgarası taktım'), isA<InspectVoiceCommand>());
    });

    test('muayene denince kayıt formu açılmaz', () {
      expect(parse('12 muayene, ilaç verdim'), isA<InspectVoiceCommand>());
    });

    test('ilaç hatırlatması görevdir', () {
      expect(parse('yarın ilaç vermeyi hatırlat'), isA<TaskVoiceCommand>());
    });

    test('sorular', () {
      final last =
          parse('12 en son ne zaman muayene edildi') as QueryVoiceCommand;
      expect(last.kind, VoiceQueryKind.lastInspection);
      expect(last.hiveNumber, '12');
      expect(
        (parse('bugün ne işim var') as QueryVoiceCommand).kind,
        VoiceQueryKind.today,
      );
      expect(
        (parse(
          'when was hive 3 last inspected',
          en,
        ) as QueryVoiceCommand).hiveNumber,
        '3',
      );
      expect(
        (parse('what do i have today', en) as QueryVoiceCommand).kind,
        VoiceQueryKind.today,
      );
    });

    test('düzeltme: kovan numarası kayda yazılır', () {
      final command = refine(
        const RecordVoiceCommand(kind: VoiceRecordKind.treat),
        '9',
      ) as RecordVoiceCommand;
      expect(command.kind, VoiceRecordKind.treat);
      expect(command.hiveNumber, '9');
    });
  });

  group('anlaşılan sözcükler', () {
    test('komuta girenler işaretli; düzeltme sözü ve dolgu değil', () {
      final words = voiceUnderstoodWords(
        'hayır 12 numarada ana gördüm galiba',
        tr,
        today: today,
      );
      expect([
        for (final w in words)
          if (w.understood) w.word,
      ], containsAll(<String>['12', 'numarada', 'ana']));
      expect(words.first, (word: 'hayır', understood: false));
      expect(words.last.understood, isFalse);
    });

    test('olumsuzluk sözü de işaretli: "ana yok"', () {
      final words = voiceUnderstoodWords('ana yok', tr, today: today);
      expect(words.every((w) => w.understood), isTrue);
    });
  });
}
