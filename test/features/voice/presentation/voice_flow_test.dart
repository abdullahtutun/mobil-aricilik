import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobil_arici/app/app.dart';
import 'package:mobil_arici/app/router.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/db/app_database.dart';
import 'package:mobil_arici/core/db/local_settings_repository.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/app_language.dart';
import 'package:mobil_arici/core/l10n/language_provider.dart';
import 'package:mobil_arici/core/services/speech_recognizer.dart';
import 'package:mobil_arici/features/apiaries/data/apiary_repository.dart';
import 'package:mobil_arici/features/apiaries/domain/apiary.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/feeding/presentation/feeding_form_screen.dart';
import 'package:mobil_arici/features/harvest/presentation/harvest_form_screen.dart';
import 'package:mobil_arici/features/health/presentation/treatment_form_screen.dart';
import 'package:mobil_arici/features/health/presentation/varroa_form_screen.dart';
import 'package:mobil_arici/features/hives/data/hive_repository.dart';
import 'package:mobil_arici/features/hives/domain/hive.dart';
import 'package:mobil_arici/features/hives/presentation/hive_form_screen.dart';
import 'package:mobil_arici/features/inspections/data/inspection_draft_repository.dart';
import 'package:mobil_arici/features/inspections/data/inspection_repository.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/presentation/inspection_sheet.dart';
import 'package:mobil_arici/features/inspections/presentation/tour_providers.dart';
import 'package:mobil_arici/features/tasks/presentation/task_form_screen.dart';
import 'package:mobil_arici/features/voice/presentation/voice_assistant_sheet.dart';
import 'package:mobil_arici/features/voice/presentation/voice_guide_screen.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';

import '../../../helpers/fake_auth_service.dart';
import '../../../helpers/fake_organization_service.dart';
import '../../../helpers/fake_speech.dart';
import '../../../helpers/test_database.dart';

final String _orgId = testOrganization.id;

void main() {
  late AppDatabase db;
  late FakeSpeech speech;
  late Apiary yayla;
  late Hive hive;

  setUp(() async {
    db = openTestDatabase();
    speech = FakeSpeech();
    yayla = await ApiaryRepository(db).create(orgId: _orgId, name: 'Yayla');
    hive = await HiveRepository(db).create(
      orgId: _orgId,
      number: '101',
      type: HiveType.langstroth,
      apiaryId: yayla.id,
    );
  });

  /// Uygulamayı açar ve [location]'a gider. Dinlerken mikrofonun halkası
  /// döner; testte hareket azaltılmış, sayfa durulabilsin.
  Future<ProviderContainer> open(
    WidgetTester tester,
    String location, {
    AppLanguage? language,
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final container = ProviderContainer.test(
      overrides: signedIn(db: db, speech: speech),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.pumpAndSettle();
    if (language != null) {
      container.read(languageProvider.notifier).language = language;
      await tester.pumpAndSettle();
    }
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> say(WidgetTester tester, String text) async {
    expect(speech.recognizer.listening, isTrue);
    speech.recognizer.say(text);
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

  String location(ProviderContainer container) => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .toString();

  int? stepper(WidgetTester tester, String label) =>
      tester.widget<BigStepper>(find.widgetWithText(BigStepper, label)).value;

  group('Muayenede sesle doldur', () {
    Future<void> openInspection(WidgetTester tester) =>
        open(tester, AppRoutes.hiveInspect(yayla.id, hive.id));

    testWidgets('söylenenler forma yazılır ve okunur; kayıt yazılmaz', (
      tester,
    ) async {
      await openInspection(tester);

      await tap(tester, find.widgetWithText(BigButton, 'Fill by voice'));
      expect(speech.recognizer.languages, ['en']);
      expect(find.text('Listening…'), findsOneWidget);
      speech.recognizer.say('saw the queen', isFinal: false);
      await tester.pumpAndSettle();
      expect(find.text('saw the queen'), findsOneWidget);
      await say(tester, 'saw the queen 7 frames of bees calm');

      expect(stepper(tester, 'With bees'), 7);
      expect(
        find.text(
          'Filled by voice: Queen, With bees, Temperament. '
          'Check and save.',
        ),
        findsOneWidget,
      );
      expect(speech.synthesizer.spoken.single, contains('Seen'));
      expect(await InspectionRepository(db).latestByHive(hive.id), isNull);
      final draft = await InspectionDraftRepository(db).find(hive.id);
      expect(draft?.values.beeFrames, 7);
      expect(draft?.values.queenState, QueenState.seen);
    });

    testWidgets('"save" denirse muayene kaydedilir ve sayfa kapanır', (
      tester,
    ) async {
      await openInspection(tester);

      await tap(tester, find.widgetWithText(BigButton, 'Fill by voice'));
      await say(tester, 'queen seen 5 frames of brood save');

      final saved = await InspectionRepository(db).latestByHive(hive.id);
      expect(saved?.queenState, QueenState.seen);
      expect(saved?.broodFrames, 5);
      expect(find.byType(InspectionSheet), findsNothing);
    });

    testWidgets('alan duyulmazsa ve tanıma olmazsa söyler', (tester) async {
      await openInspection(tester);

      await tap(tester, find.widgetWithText(BigButton, 'Fill by voice'));
      await say(tester, 'hello there');
      expect(
        find.textContaining("I didn't hear any inspection fields"),
        findsOneWidget,
      );

      await tap(tester, find.widgetWithText(BigButton, 'Fill by voice'));
      speech.recognizer.fail(SpeechFailure.permissionDenied);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No microphone or speech recognition permission'),
        findsOneWidget,
      );
    });

    testWidgets('Türkçe', (tester) async {
      await open(
        tester,
        AppRoutes.hiveInspect(yayla.id, hive.id),
        language: AppLanguage.turkish,
      );

      await tap(tester, find.widgetWithText(BigButton, 'Sesle doldur'));
      expect(speech.recognizer.languages, ['tr']);
      await say(tester, 'ana görmedim ama taze yumurta var, 9 arılı, sinirli');

      expect(stepper(tester, 'Arılı'), 9);
      expect(find.textContaining('Sesle dolduruldu'), findsOneWidget);
      final draft = await InspectionDraftRepository(db).find(hive.id);
      expect(draft?.values.queenState, QueenState.eggs);
      expect(draft?.values.temperament, Temperament.nervous);
    });
  });

  group('Eller serbest tur ve tuş', () {
    testWidgets(
      'turda kendiliğinden dinler, "next" ile geçer, "stop" kapatır',
      (tester) async {
        final second = await HiveRepository(db).create(
          orgId: _orgId,
          number: '102',
          type: HiveType.langstroth,
          apiaryId: yayla.id,
        );
        final container = await open(tester, AppRoutes.apiary(yayla.id));
        await container.read(tourActionsProvider.notifier).start(yayla.id);
        container
            .read(routerProvider)
            .go(AppRoutes.apiaryTourInspect(yayla.id, hive.id));
        await tester.pumpAndSettle();

        await tap(tester, find.text('Hands-free'));
        expect(speech.recognizer.listening, isTrue);
        await say(tester, 'queen seen 7 frames of bees next');

        expect(
          (await InspectionRepository(db).latestByHive(hive.id))?.beeFrames,
          7,
        );
        expect(
          location(container),
          AppRoutes.apiaryTourInspect(yayla.id, second.id),
        );
        // Yeni kovanı söyler ve kendiliğinden dinler.
        expect(speech.synthesizer.spoken.last, 'Hive 102');
        expect(speech.recognizer.listening, isTrue);

        await say(tester, 'calm');
        expect(speech.recognizer.listening, isTrue);
        await say(tester, 'stop');
        expect(speech.recognizer.listening, isFalse);
        expect(container.read(voiceHandsFreeProvider), isFalse);
        expect(await InspectionRepository(db).latestByHive(second.id), isNull);
      },
    );

    testWidgets('tuş: ekranda form yoksa asistanı açar, formda dinler', (
      tester,
    ) async {
      await LocalSettingsRepository(db).setVoiceHotkey(enabled: true);
      await open(tester, AppRoutes.today);

      await simulateKeyDownEvent(LogicalKeyboardKey.mediaPlayPause);
      await tester.pumpAndSettle();
      expect(find.byType(VoiceAssistantSheet), findsOneWidget);
      await say(tester, 'inspect hive 101');
      await tap(tester, find.widgetWithText(BigButton, 'Open inspection'));
      expect(speech.recognizer.listening, isFalse);

      await simulateKeyDownEvent(
        LogicalKeyboardKey.headsetHook,
        physicalKey: PhysicalKeyboardKey.mediaPlayPause,
      );
      await tester.pumpAndSettle();
      expect(find.byType(VoiceAssistantSheet), findsNothing);
      expect(speech.recognizer.listening, isTrue);
      await say(tester, '5 frames of brood');
      expect(stepper(tester, 'With brood'), 5);
    });

    testWidgets('Ayarlar: tuş ayarı açılır ve kalıcı', (tester) async {
      await open(tester, AppRoutes.settings);
      await tester.scrollUntilVisible(
        find.text('Voice command by button'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(tester, find.text('Voice command by button'));
      expect(
        await LocalSettingsRepository(db)
            .readValue(LocalSettingsRepository.voiceHotkeyKey),
        'true',
      );
    });

    testWidgets('tuş ayarı kapalıyken bir şey yapmaz', (tester) async {
      await open(tester, AppRoutes.today);
      await simulateKeyDownEvent(LogicalKeyboardKey.mediaPlayPause);
      await tester.pumpAndSettle();
      expect(find.byType(VoiceAssistantSheet), findsNothing);
    });
  });

  group('Anlama', () {
    testWidgets('bir cümlede iki komut: ilki açılır, ikincisi sırada bekler', (
      tester,
    ) async {
      await open(tester, AppRoutes.today, language: AppLanguage.turkish);

      await tap(tester, find.byTooltip('Sesli asistan'));
      await say(
        tester,
        '101 numaraya 2 litre şurup ver, yarın da ilaç hatırlat',
      );
      expect(find.text('Besleme'), findsOneWidget);
      expect(find.text('Sırada 1 komut daha var'), findsOneWidget);
      expect(speech.synthesizer.spoken.last, contains('Sırada 1 komut'));

      await tap(tester, find.widgetWithText(BigButton, 'Beslemeyi aç'));
      expect(find.byType(FeedingFormScreen), findsOneWidget);
      container(tester).read(routerProvider).go(AppRoutes.today);
      await tester.pumpAndSettle();
      expect(
        find.byTooltip('Sesli asistan · Sırada 1 komut daha var'),
        findsOneWidget,
      );

      await tap(
        tester,
        find.byTooltip('Sesli asistan · Sırada 1 komut daha var'),
      );
      expect(find.text('Görev'), findsOneWidget);
      expect(speech.recognizer.listening, isFalse);
      await tap(tester, find.widgetWithText(BigButton, 'Görevi aç'));
      expect(find.byType(TaskFormScreen), findsOneWidget);
    });

    testWidgets('anlaşılmayan cümle saklanır', (tester) async {
      await open(tester, AppRoutes.today);

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'gave the girls some grub');
      expect(find.text("I didn't get that"), findsOneWidget);
      expect(
        await LocalSettingsRepository(db)
            .readValue(LocalSettingsRepository.voiceMissesKey),
        contains('gave the girls some grub'),
      );
    });

    testWidgets('Ayarlar: anlaşılamayanlar gönderilir ve liste boşalır', (
      tester,
    ) async {
      await LocalSettingsRepository(db)
          .writeJson(LocalSettingsRepository.voiceMissesKey, {
            'items': ['kovanları yokladım hepsi iyi'],
          });
      await open(tester, AppRoutes.voiceMisses);
      expect(find.text('kovanları yokladım hepsi iyi'), findsOneWidget);

      await tap(tester, find.widgetWithText(BigButton, 'Send'));
      final queued = await db.select(db.feedbackQueue).get();
      expect(queued.single.message, contains('kovanları yokladım hepsi iyi'));
      expect(
        await LocalSettingsRepository(db)
            .readValue(LocalSettingsRepository.voiceMissesKey),
        isNull,
      );
    });
  });

  group('Sesli asistan', () {
    testWidgets('kovan kartından: açılınca dinler, muayeneyi dolu açar', (
      tester,
    ) async {
      final container = await open(tester, AppRoutes.hive(yayla.id, hive.id));

      await tap(tester, find.byTooltip('Voice assistant'));
      expect(find.byType(VoiceAssistantSheet), findsOneWidget);
      expect(find.text('You can say'), findsOneWidget);
      await say(tester, 'queen seen 6 frames of bees');

      expect(find.text('Inspection'), findsOneWidget);
      expect(find.text('Hive 101 · Yayla'), findsOneWidget);
      expect(find.textContaining('Seen'), findsOneWidget);
      expect(
        speech.synthesizer.spoken.single,
        startsWith('Inspection. Hive 101'),
      );

      await tap(tester, find.widgetWithText(BigButton, 'Open inspection'));
      expect(find.byType(VoiceAssistantSheet), findsNothing);
      expect(find.byType(InspectionSheet), findsOneWidget);
      expect(location(container), AppRoutes.hiveInspect(yayla.id, hive.id));
      expect(stepper(tester, 'With bees'), 6);
      expect(await InspectionRepository(db).latestByHive(hive.id), isNull);
    });

    testWidgets('Bugün: besleme formunu tür ve miktarla açar', (tester) async {
      await open(tester, AppRoutes.today);

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'feed hive 101 two liters of light syrup');

      expect(find.text('Feeding'), findsOneWidget);
      await tap(tester, find.widgetWithText(BigButton, 'Open feeding'));

      final form = tester.widget<FeedingFormScreen>(
        find.byType(FeedingFormScreen),
      );
      expect(form.hiveId, hive.id);
      expect(form.kind, FeedingKind.syrup1to1);
      expect(form.amount, 2);
    });

    testWidgets('aynı numara iki arılıkta: kovan seçtirir', (tester) async {
      final ova = await ApiaryRepository(db).create(orgId: _orgId, name: 'Ova');
      final other = await HiveRepository(db).create(
        orgId: _orgId,
        number: '101',
        type: HiveType.langstroth,
        apiaryId: ova.id,
      );
      await open(tester, AppRoutes.today);

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'inspect hive 101');

      expect(
        find.byWidgetPredicate(
          (widget) => widget is SectionLabel && widget.text == 'Which hive?',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(BigButton, 'Open inspection'), findsNothing);
      await tap(
        tester,
        find.descendant(
          of: find.byType(VoiceAssistantSheet),
          matching: find.text('Ova'),
        ),
      );
      await tap(tester, find.widgetWithText(BigButton, 'Open inspection'));
      expect(
        tester.widget<InspectionSheet>(find.byType(InspectionSheet)).hiveId,
        other.id,
      );
    });

    testWidgets('olmayan numara söylenir', (tester) async {
      await open(tester, AppRoutes.today);

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'inspect hive 999');

      expect(
        find.text('No hive number 999 that can be inspected.'),
        findsOneWidget,
      );
      // Asistan sorar ve cevabı dinler.
      expect(
        speech.synthesizer.spoken.last,
        endsWith('Which hive? Say its number.'),
      );
      await say(tester, '101');
      expect(find.text('Hive 101 · Yayla'), findsOneWidget);
      expect(find.text('101'), findsOneWidget);
      await tap(tester, find.widgetWithText(BigButton, 'Open inspection'));
      expect(
        tester.widget<InspectionSheet>(find.byType(InspectionSheet)).hiveId,
        hive.id,
      );
    });

    testWidgets('kovansız komutta sorar; cevap vermezse iki kez sonra susar', (
      tester,
    ) async {
      await open(tester, AppRoutes.today);

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'queen seen');
      expect(speech.recognizer.listening, isTrue);
      await say(tester, 'hello');
      expect(speech.recognizer.listening, isTrue);
      await say(tester, 'hello');
      expect(speech.recognizer.listening, isFalse);
      expect(find.widgetWithText(BigButton, 'Answer'), findsOneWidget);
    });

    testWidgets('sesle düzeltme: alan değişir, silinir, kovan kalır', (
      tester,
    ) async {
      await open(tester, AppRoutes.hive(yayla.id, hive.id));

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'queen seen 6 frames of bees calm');
      expect(speech.recognizer.listening, isFalse);

      await tap(tester, find.byTooltip('Correct'));
      await say(tester, 'no, 8 frames of bees');
      await tap(tester, find.byTooltip('Correct'));
      await say(tester, 'clear the temper');
      expect(find.text('no, 8 frames of bees'), findsOneWidget);
      expect(find.text('Hive 101 · Yayla'), findsOneWidget);

      await tap(tester, find.widgetWithText(BigButton, 'Open inspection'));
      expect(stepper(tester, 'With bees'), 8);
      final draft = await InspectionDraftRepository(db).find(hive.id);
      expect(draft?.values.queenState, QueenState.seen);
      expect(draft?.values.temperament, isNull);
    });

    testWidgets('Baştan söyle anlaşılanı atar', (tester) async {
      await open(tester, AppRoutes.hive(yayla.id, hive.id));

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'queen seen');
      await tap(tester, find.byTooltip('Start over'));
      expect(find.text('queen seen'), findsNothing);
      await say(tester, 'new hive 300');
      expect(find.text('New hive'), findsOneWidget);
    });

    testWidgets('arılıktan: yeni kovan formunu numarayla açar', (tester) async {
      await open(tester, AppRoutes.apiary(yayla.id));

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'new hive 205');

      await tap(tester, find.widgetWithText(BigButton, 'Open hive form'));
      expect(
        tester.widget<HiveFormScreen>(find.byType(HiveFormScreen)).number,
        '205',
      );
      expect(find.widgetWithText(TextField, '205'), findsOneWidget);
    });

    testWidgets('görev formunu gün ve başlıkla açar', (tester) async {
      await open(tester, AppRoutes.today);

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'remind me tomorrow to order foundation');

      expect(find.text('Task'), findsOneWidget);
      await tap(tester, find.widgetWithText(BigButton, 'Open task'));
      final form = tester.widget<TaskFormScreen>(find.byType(TaskFormScreen));
      expect(form.title, 'Order foundation');
      expect(form.dueDay, isNotNull);
    });

    testWidgets('anlaşılmayanı ve hatayı söyler; yeniden dinler', (
      tester,
    ) async {
      await open(tester, AppRoutes.today);

      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'good morning');
      expect(find.text("I didn't get that"), findsOneWidget);
      // Bir daha söylemesini ister ve dinler.
      expect(speech.synthesizer.spoken.last, contains('say it again'));
      expect(speech.recognizer.listening, isTrue);
      speech.recognizer.fail(SpeechFailure.unavailable);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('no speech recognition for this language'),
        findsOneWidget,
      );
    });

    testWidgets('Almanca arayüzde de açılır ve Almanca anlar', (tester) async {
      await open(tester, AppRoutes.today, language: AppLanguage.german);
      await tap(tester, find.byTooltip('Sprachassistent'));
      await say(tester, 'Beute 101, Königin gesehen, 7 Waben mit Bienen');
      expect(find.text('Durchsicht'), findsOneWidget);
      expect(find.text('Durchsicht öffnen'), findsOneWidget);
    });

    testWidgets('360dp ekranda 1.5x yazı ve eldivenle taşmaz', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await open(
        tester,
        AppRoutes.hive(yayla.id, hive.id),
        language: AppLanguage.turkish,
      );
      container.read(appearanceProvider.notifier).setGloveMode(enabled: true);
      await tester.pumpAndSettle();

      await tap(tester, find.byTooltip('Sesli asistan'));
      expect(tester.takeException(), isNull);
      await say(
        tester,
        'ana var 7 arılı çerçeve 4 yavrulu sakin oğul belirtisi yok '
        'hastalık yok bal katı ekledim',
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Muayene'), findsOneWidget);

      await tap(tester, find.widgetWithText(BigButton, 'Muayeneyi aç'));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Sesle dolduruldu'), findsOneWidget);
    });
  });

  group('Yeni komutlar', () {
    testWidgets('"101e ilaç verdim" ilaç formunu açar', (tester) async {
      await open(tester, AppRoutes.today, language: AppLanguage.turkish);
      await tap(tester, find.byTooltip('Sesli asistan'));
      await say(tester, "101'e ilaç verdim");
      expect(find.text('İlaç uygulaması'), findsOneWidget);
      await tap(tester, find.widgetWithText(BigButton, 'İlaç formunu aç'));
      expect(find.byType(TreatmentFormScreen), findsOneWidget);
    });

    testWidgets('varroa ve hasat formları', (tester) async {
      await open(tester, AppRoutes.apiary(yayla.id));
      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'harvested honey');
      await tap(tester, find.widgetWithText(BigButton, 'Open harvest'));
      expect(find.byType(HarvestFormScreen), findsOneWidget);

      container(tester).read(routerProvider).go(AppRoutes.today);
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Voice assistant'));
      await say(tester, 'mite count on hive 101');
      await tap(tester, find.widgetWithText(BigButton, 'Open mite count'));
      expect(find.byType(VarroaFormScreen), findsOneWidget);
    });

    testWidgets('soru: son muayene ve bugünkü işler sesle cevaplanır', (
      tester,
    ) async {
      await open(tester, AppRoutes.today, language: AppLanguage.turkish);
      await tap(tester, find.byTooltip('Sesli asistan'));
      await say(tester, '101 en son ne zaman muayene edildi');
      const never = 'Kovan 101 henüz hiç muayene edilmedi';
      expect(find.text(never), findsOneWidget);
      expect(speech.synthesizer.spoken.last, never);

      await tap(tester, find.byTooltip('Baştan söyle'));
      await say(tester, 'bugün ne işim var');
      expect(find.text('Bugün için açık işin yok'), findsOneWidget);
      await tap(tester, find.widgetWithText(BigButton, 'Tamam'));
      expect(find.byType(VoiceAssistantSheet), findsNothing);
    });
  });

  group('Sunum', () {
    testWidgets('ipuçları ilk açılışta; "Anladım" sonrası çıkmaz', (
      tester,
    ) async {
      await open(tester, AppRoutes.today, language: AppLanguage.turkish);
      await tap(tester, find.byTooltip('Sesli asistan'));
      expect(find.text('Nasıl konuşulur'), findsOneWidget);
      await tap(tester, find.text('Anladım'));
      expect(find.text('Nasıl konuşulur'), findsNothing);
      expect(
        await LocalSettingsRepository(db)
            .readValue(LocalSettingsRepository.voiceTipsSeenKey),
        'true',
      );
    });

    testWidgets('anlaşılan sözcükler vurgulanır', (tester) async {
      await open(tester, AppRoutes.today, language: AppLanguage.turkish);
      await tap(tester, find.byTooltip('Sesli asistan'));
      await say(tester, '101 numarada ana gördüm');
      expect(find.text('Koyu yazılan sözcükleri anladım'), findsOneWidget);
    });
  });

  group('Rehber', () {
    testWidgets('asistandan açılır, örneği okur, "Şimdi dene" dinler', (
      tester,
    ) async {
      await open(tester, AppRoutes.today, language: AppLanguage.turkish);
      await tap(tester, find.byTooltip('Sesli asistan'));
      expect(speech.recognizer.listening, isTrue);

      await tap(tester, find.byTooltip('Ne söyleyebilirim?'));
      expect(find.byType(VoiceGuideScreen), findsOneWidget);
      expect(speech.recognizer.listening, isFalse);
      expect(find.text('Asistana nasıl söylenir'), findsOneWidget);

      await tap(tester, find.byTooltip('Sesli dinle').first);
      expect(
        speech.synthesizer.spoken.last,
        '12 numaralı kovan, ana var, 7 arılı çerçeve, sakin',
      );
      // Okuma hemen susturulmaz; ekran kapanınca susar.
      expect(speech.synthesizer.speaking, isTrue);

      await tap(tester, find.widgetWithText(BigButton, 'Şimdi dene'));
      expect(find.byType(VoiceGuideScreen), findsNothing);
      expect(speech.synthesizer.speaking, isFalse);
      expect(find.byType(VoiceAssistantSheet), findsOneWidget);
      expect(speech.recognizer.listening, isTrue);
    });

    testWidgets('anlaşılmayınca örnek kartından açılır', (tester) async {
      await open(tester, AppRoutes.today, language: AppLanguage.turkish);
      await tap(tester, find.byTooltip('Sesli asistan'));
      await say(tester, 'bugün hava güzel');
      expect(find.text('Anlayamadım'), findsOneWidget);
      await tap(tester, find.text('Bütün örnekler'));
      expect(find.byType(VoiceGuideScreen), findsOneWidget);
    });

    testWidgets('Ayarlar\'dan açılır; "Şimdi dene" asistanı açar', (
      tester,
    ) async {
      await open(tester, AppRoutes.settings, language: AppLanguage.turkish);
      final row = find.text('Asistana nasıl söylenir');
      await tester.scrollUntilVisible(
        row,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(tester, row);
      expect(find.byType(VoiceGuideScreen), findsOneWidget);

      await tap(tester, find.widgetWithText(BigButton, 'Şimdi dene'));
      expect(find.byType(VoiceGuideScreen), findsNothing);
      expect(find.byType(VoiceAssistantSheet), findsOneWidget);
    });

    testWidgets('Farsça, 360dp, 1.5x yazı ve eldivenle taşmaz', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await open(
        tester,
        AppRoutes.voiceGuide(),
        language: AppLanguage.persian,
      );
      container.read(appearanceProvider.notifier).setGloveMode(enabled: true);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('بدون دست'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
