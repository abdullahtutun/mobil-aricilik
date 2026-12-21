import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/features/apiaries/domain/apiary.dart';
import 'package:mobil_arici/features/hives/domain/hive.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';

void main() {
  final at = DateTime.utc(2026, 12, 21);

  Hive hive(
    String id,
    String number, {
    String apiaryId = 'a1',
    HiveStatus status = HiveStatus.active,
  }) => Hive(
    id: id,
    orgId: 'o',
    apiaryId: apiaryId,
    number: number,
    type: HiveType.langstroth,
    status: status,
    createdAt: at,
    updatedAt: at,
  );

  Apiary apiary(String id, String name) =>
      Apiary(id: id, orgId: 'o', name: name, createdAt: at, updatedAt: at);

  group('applyVoiceInspection', () {
    const previous = InspectionDraft(
      values: InspectionValues(
        queenState: QueenState.seen,
        beeFrames: 8,
        temperament: Temperament.calm,
        actions: {InspectionAction.fed},
      ),
      suggested: {
        InspectionField.queenState,
        InspectionField.beeFrames,
        InspectionField.temperament,
      },
    );

    test('yalnız söylenen alanlar yazılır, öneri olmaktan çıkar', () {
      const voice = VoiceInspection(
        values: InspectionValues(
          beeFrames: 6,
          temperament: Temperament.nervous,
          actions: {InspectionAction.framesAdded},
        ),
        fields: {InspectionField.beeFrames, InspectionField.temperament},
      );

      final (:draft, :fill) = applyVoiceInspection(
        previous,
        voice,
        withdrawalLocked: false,
      );

      expect(draft.values.beeFrames, 6);
      expect(draft.values.temperament, Temperament.nervous);
      // Söylenmeyen ana önceki gibi, hâlâ öneri.
      expect(draft.values.queenState, QueenState.seen);
      expect(draft.suggested, {InspectionField.queenState});
      expect(draft.values.actions, {
        InspectionAction.fed,
        InspectionAction.framesAdded,
      });
      expect(fill.fields, voice.fields);
      expect(fill.actions, {InspectionAction.framesAdded});
      expect(fill.superBlocked, isFalse);
    });

    test('bekleme süresindeki kovana bal katı yazılmaz', () {
      const voice = VoiceInspection(
        values: InspectionValues(
          actions: {InspectionAction.superAdded, InspectionAction.fed},
        ),
      );

      final (:draft, :fill) = applyVoiceInspection(
        previous,
        voice,
        withdrawalLocked: true,
      );

      expect(draft.values.actions, {InspectionAction.fed});
      expect(fill.superBlocked, isTrue);
      expect(fill.actions, {InspectionAction.fed});
    });

    test('bal katı zaten seçiliyse kilit engel sayılmaz', () {
      final withSuper = previous.copyWith(
        values: previous.values.copyWith(
          actions: {InspectionAction.superAdded},
        ),
      );
      const voice = VoiceInspection(
        values: InspectionValues(actions: {InspectionAction.superAdded}),
      );

      final (:draft, :fill) = applyVoiceInspection(
        withSuper,
        voice,
        withdrawalLocked: true,
      );

      expect(fill.superBlocked, isFalse);
      expect(draft.values.actions, {InspectionAction.superAdded});
    });
  });

  group('hivesForNumber', () {
    final hives = [
      hive('1', '101'),
      hive('2', '101', apiaryId: 'a2'),
      hive('3', '102', status: HiveStatus.dead),
      hive('4', ' 103 '),
    ];

    test('numara birden çok arılıkta: hepsi; arılık söylendiyse orası', () {
      expect(hivesForNumber('101', hives).map((h) => h.id), ['1', '2']);
      expect(
        hivesForNumber('101', hives, preferApiaryId: 'a2').map((h) => h.id),
        ['2'],
      );
      // Tercih edilen arılıkta yoksa hepsi.
      expect(
        hivesForNumber('101', hives, preferApiaryId: 'a9').map((h) => h.id),
        ['1', '2'],
      );
    });

    test('muayene edilemeyen kovan sayılmaz; boşluk yok sayılır', () {
      expect(hivesForNumber('102', hives), isEmpty);
      expect(hivesForNumber('103', hives).single.id, '4');
    });
  });

  test('apiariesNamedIn: ekli söyleniş de tutar', () {
    final apiaries = [
      apiary('a1', 'Çamlık'),
      apiary('a2', 'Yayla Üst'),
      apiary('a3', 'Ova'),
    ];
    final grammar = turkishVoiceGrammar;

    expect(
      apiariesNamedIn('çamlığa yeni kovan', apiaries, grammar).single.id,
      'a1',
    );
    expect(
      apiariesNamedIn('Yayla üstteki 5 numara', apiaries, grammar).single.id,
      'a2',
    );
    expect(apiariesNamedIn('yeni kovan 14', apiaries, grammar), isEmpty);
  });

  test('voiceFeedingAmount: yuvarlar, en az 1', () {
    expect(voiceFeedingAmount(0.5), 1);
    expect(voiceFeedingAmount(1.5), 2);
    expect(voiceFeedingAmount(3), 3);
  });
}
