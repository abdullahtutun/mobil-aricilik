import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/core/l10n/app_language.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_de.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_es.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_fa.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_hi.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_pt.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_ru.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_uk.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';

/// Her dilin sözlüğü, o dilin ARB'sinde arıcıya gösterilen örnek cümleleri
/// anlamalı: örnekler ekranda "şöyle söyleyebilirsin" diye yazıyor.
void main() {
  // Pazartesi.
  final today = DateTime(2026, 12, 21);
  final tomorrow = DateTime(2026, 12, 22);

  VoiceCommand parse(String text, VoiceGrammar grammar) {
    final commands = parseVoiceCommands(text, grammar, today: today);
    expect(commands, hasLength(1), reason: text);
    return commands.single.command;
  }

  test('uygulamanın her dilinde sesli asistan var', () {
    for (final language in AppLanguage.values) {
      final code = language.locale?.languageCode;
      if (code == null) continue;
      expect(VoiceGrammar.forLanguage(code), isNotNull, reason: code);
    }
  });

  for (final code in ['tr', 'en', 'de', 'es', 'pt', 'ru', 'uk', 'fa', 'hi']) {
    group('$code örnek cümleler', () {
      final grammar = VoiceGrammar.forLanguage(code)!;
      final arb =
          jsonDecode(File('lib/core/l10n/app_$code.arb').readAsStringSync())
              as Map<String, dynamic>;
      String example(String key) => arb[key] as String;

      test('muayene', () {
        final text = example('voiceExampleInspect');
        final command = parse(text, grammar) as InspectVoiceCommand;
        final values = command.inspection.values;
        expect(command.hiveNumber, '12', reason: text);
        expect(values.queenState, QueenState.seen, reason: text);
        expect(values.beeFrames, 7, reason: text);
        expect(values.temperament, Temperament.calm, reason: text);
      });

      test('besleme', () {
        final text = example('voiceExampleFeed');
        final command = parse(text, grammar) as FeedVoiceCommand;
        expect(command.hiveNumber, '5', reason: text);
        expect(command.kind, FeedingKind.syrup1to1, reason: text);
        // Rusça ve Ukraynaca "литром": bir litre sayısız söyleniyor.
        expect(command.amount, anyOf(1, isNull), reason: text);
      });

      test('yeni kovan', () {
        final text = example('voiceExampleAddHive');
        final command = parse(text, grammar) as AddHiveVoiceCommand;
        expect(command.hiveNumber, '14', reason: text);
      });

      test('görev', () {
        final text = example('voiceExampleTask');
        final command = parse(text, grammar) as TaskVoiceCommand;
        expect(command.day, tomorrow, reason: text);
        expect(command.title, isNotEmpty, reason: text);
      });

      test('ilaç', () {
        final text = example('voiceExampleTreat');
        final command = parse(text, grammar) as RecordVoiceCommand;
        expect(command.kind, VoiceRecordKind.treat, reason: text);
        expect(command.hiveNumber, '12', reason: text);
      });

      test('soru', () {
        final text = example('voiceExampleQuestion');
        final command = parse(text, grammar) as QueryVoiceCommand;
        expect(command.kind, VoiceQueryKind.lastInspection, reason: text);
        expect(command.hiveNumber, '12', reason: text);
      });
    });
  }

  group('dile özgü', () {
    InspectionValues inspect(String text, VoiceGrammar grammar) =>
        (parseVoiceCommand(text, grammar, today: today) as InspectVoiceCommand)
            .inspection
            .values;

    test('Almanca tek sözcük sayılar ve olumsuzluk', () {
      final de = germanVoiceGrammar;
      expect(de.tokenize('einundzwanzig').single.number, 21);
      final values = inspect('Beute 3, Königin nicht gesehen, aggressiv', de);
      expect(values.queenState, QueenState.none);
      expect(values.temperament, Temperament.nervous);
    });

    test('İspanyolca ve Portekizce bağlaçlı sayılar', () {
      expect(spanishVoiceGrammar.tokenize('treinta y uno').single.number, 31);
      expect(portugueseVoiceGrammar.tokenize('vinte e dois').single.number, 22);
      // Arada sayı yoksa bağlaç cümleyi böler.
      final tokens = spanishVoiceGrammar.tokenize('reina y huevos');
      expect(tokens.map((t) => t.clause).toSet(), {0, 1});
      final values = inspect('colmena 4, no vi la reina', spanishVoiceGrammar);
      expect(values.queenState, QueenState.none);
    });

    test('Rusça ve Ukraynaca çekimli sözcükler', () {
      final ru = inspect('улей 8, матки нет, злые', russianVoiceGrammar);
      expect(ru.queenState, QueenState.none);
      expect(ru.temperament, Temperament.nervous);
      expect(ukrainianVoiceGrammar.tokenize('пʼять').single.number, 5);
      final uk = parseVoiceCommand(
        'нагадай у пʼятницю зняти смужки',
        ukrainianVoiceGrammar,
        today: today,
      );
      expect((uk as TaskVoiceCommand).day, DateTime(2026, 12, 25));
    });

    test('Farsça rakam, bağlaçlı sayı, olumsuz fiil ve gün adı', () {
      final fa = persianVoiceGrammar;
      expect(fa.tokenize('۱۲').single.number, 12);
      expect(fa.tokenize('بیست و یک').single.number, 21);
      expect(inspect('کندوی ۳، ملکه را ندیدم', fa).queenState, QueenState.none);
      final task = parseVoiceCommand(
        'یک شنبه یادم بنداز شربت بدهم',
        fa,
        today: today,
      );
      expect((task as TaskVoiceCommand).day, DateTime(2026, 12, 27));
    });

    test('Hintçe Devanagari rakam ve olumsuzluk', () {
      final hi = hindiVoiceGrammar;
      expect(hi.tokenize('१२').single.number, 12);
      final values = inspect('छत्ता 6, रानी नहीं दिखी, 5 फ्रेम मधुमक्खी', hi);
      expect(values.queenState, QueenState.none);
      expect(values.beeFrames, 5);
    });

    test('ayrı komutlar Kiril ve Devanagari yazısında da bölünür', () {
      final ru = parseVoiceCommands(
        'улей 5 сироп 1:1 а потом напомни завтра снять полоски',
        russianVoiceGrammar,
        today: today,
      );
      expect(ru.map((u) => u.command.runtimeType), [
        FeedVoiceCommand,
        TaskVoiceCommand,
      ]);
      final hi = parseVoiceCommands(
        'छत्ता 5 को चाशनी दें और फिर कल पट्टियाँ हटाने की याद दिलाना',
        hindiVoiceGrammar,
        today: today,
      );
      expect(hi.map((u) => u.command.runtimeType), [
        FeedVoiceCommand,
        TaskVoiceCommand,
      ]);
    });
  });
}
