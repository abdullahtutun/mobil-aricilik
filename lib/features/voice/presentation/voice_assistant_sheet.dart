import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/db/local_settings_provider.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/core/region/region_provider.dart';
import 'package:mobil_arici/core/utils/app_format.dart';
import 'package:mobil_arici/features/apiaries/domain/apiary_summary.dart';
import 'package:mobil_arici/features/apiaries/presentation/apiary_providers.dart';
import 'package:mobil_arici/features/feeding/presentation/widgets/feeding_labels.dart';
import 'package:mobil_arici/features/tasks/presentation/widgets/task_labels.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';
import 'package:mobil_arici/features/voice/presentation/voice_assistant_controller.dart';
import 'package:mobil_arici/features/voice/presentation/voice_listen_controller.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';
import 'package:mobil_arici/features/voice/presentation/widgets/voice_labels.dart';
import 'package:mobil_arici/features/voice/presentation/widgets/voice_mic_button.dart';

/// Sesli asistan (alttan açılan sayfa). Açılınca dinlemeye başlar;
/// arıcı susunca söyleneni anlar, ne anladığını gösterir ve sesli okur.
/// Kovan belli değilse seçtirir. "Muayeneyi aç" gibi düğme ilgili formu
/// söylenenlerle doldurulmuş açar; kayıt orada onaylanır, asistan hiçbir
/// şey yazmaz. Tanıma ve anlama telefonda, internetsiz.
///
/// [apiaryId] ve [hiveId] asistanın açıldığı ekranınki; numarası
/// söylenmeyen komut oraya gider.
class VoiceAssistantSheet extends ConsumerStatefulWidget {
  const new({super.key, this.apiaryId, this.hiveId});

  final String? apiaryId;
  final String? hiveId;

  /// Dinlemenin sahibi; sayfa kapanınca dinleme bırakılır.
  static const listenTarget = 'assistant';

  @override
  ConsumerState<VoiceAssistantSheet> createState() =>
      _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends ConsumerState<VoiceAssistantSheet> {
  VoiceAssistantControllerProvider get _assistant =>
      voiceAssistantControllerProvider(
        apiaryId: widget.apiaryId,
        hiveId: widget.hiveId,
      );

  static final VoiceListenControllerProvider _listen =
      voiceListenControllerProvider(VoiceAssistantSheet.listenTarget);

  VoiceGrammar? get _grammar =>
      VoiceGrammar.forLanguage(Localizations.localeOf(context).languageCode);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Önceki cümlede söylenip sırada bekleyen komut varsa onunla başlar.
      final pending = ref.read(voicePendingCommandsProvider.notifier);
      if (pending.take() case final next?) {
        unawaited(_resume(next, ref.read(voicePendingCommandsProvider)));
      } else {
        unawaited(_start());
      }
    });
  }

  /// Asistanın arka arkaya kendiliğinden sorup dinlediği; arıcı cevap
  /// vermezse soru döngüye girmesin.
  var _autoAsks = 0;
  static const _maxAutoAsks = 2;

  Future<void> _resume(VoiceUtterance next, List<VoiceUtterance> rest) async {
    final grammar = _grammar;
    if (grammar == null) return;
    // Sırada kalanlar artık bu sonucun; açılınca yeniden sıraya girer.
    ref.read(voicePendingCommandsProvider.notifier).replace(const []);
    final result = await ref
        .read(_assistant.notifier)
        .resume(next, rest, grammar);
    if (!mounted || _answers(result)) return;
    final l10n = AppLocalizations.of(context);
    await ref.read(_listen.notifier).speak(_readback(l10n, result), grammar);
  }

  /// Baştan dinler: anlaşılan komut atılır.
  Future<void> _start() async {
    _autoAsks = 0;
    ref.read(_assistant.notifier).clear();
    await _listenAgain();
  }

  /// Anlaşılan komut kalır; söylenen onun düzeltmesi ya da cevabı olur.
  Future<void> _listenAgain() async {
    final grammar = _grammar;
    if (grammar == null) return;
    await ref.read(_listen.notifier).start(grammar);
  }

  Future<void> _correct() {
    _autoAsks = 0;
    return _listenAgain();
  }

  Future<void> _understand(String text) async {
    final grammar = _grammar;
    if (grammar == null) return;
    final l10n = AppLocalizations.of(context);
    final assistant = ref.read(_assistant.notifier);
    final result = ref.read(_assistant) == null
        ? await assistant.interpret(text, grammar)
        : await assistant.refine(text, grammar);
    // Hazır soruyu cevap okur ([_answerQuery]).
    if (!mounted || _answers(result)) return;
    final ask = _question(l10n, result);
    final listen = ref.read(_listen.notifier);
    await listen.speak([_readback(l10n, result), ?ask].join('. '), grammar);
    // Eksik olanı sordu: cevabı dinler (arıcı ekrana bakmadan sürdürür).
    if (ask != null && mounted && _autoAsks < _maxAutoAsks) {
      _autoAsks++;
      await _listenAgain();
    }
  }

  /// Sorunun ekranda yazan ve sesli okunan cevabı; soru değilse null.
  String? _answer;
  VoiceAssistantResult? _answered;

  static bool _answers(VoiceAssistantResult result) =>
      result.command is QueryVoiceCommand && result.ready;

  /// Hazır sorunun cevabını yerel kayıtlardan bulur, yazar ve okur.
  Future<void> _answerQuery(VoiceAssistantResult result) async {
    if (identical(_answered, result)) return;
    _answered = result;
    final grammar = _grammar;
    final answer = await ref.read(_assistant.notifier).answer();
    if (!mounted || answer == null || grammar == null) return;
    final text = _answerText(AppLocalizations.of(context), answer);
    setState(() => _answer = text);
    await ref.read(_listen.notifier).speak(text, grammar);
  }

  String _answerText(AppLocalizations l10n, VoiceQueryAnswer answer) =>
      switch (answer) {
        LastInspectionAnswer(:final hive, at: null) =>
          l10n.voiceAnswerNeverInspected(l10n.hiveLabel(hive.number)),
        LastInspectionAnswer(:final hive, :final at?) =>
          l10n.voiceAnswerLastInspection(
            l10n.hiveLabel(hive.number),
            AppFormat.of(context).weekdayDate(at.toLocal()),
          ),
        TodayTasksAnswer(:final tasks) when tasks.isEmpty =>
          l10n.voiceAnswerNoTasks,
        TodayTasksAnswer(:final tasks) => [
          l10n.voiceAnswerTasks(tasks.length),
          for (final view in tasks) taskTitle(l10n, view),
        ].join('. '),
      };

  /// Sesli okunacak: komut, kovan ve anlaşılan alanlar.
  String _readback(AppLocalizations l10n, VoiceAssistantResult result) {
    final command = result.command;
    final hive = result.hive;
    return [
      if (command is! UnknownVoiceCommand) command.title(l10n),
      if (hive != null) l10n.hiveLabel(hive.number),
      if (command case InspectVoiceCommand(:final inspection))
        ...voiceInspectionSummary(l10n, inspection),
      if (command case TaskVoiceCommand(:final title) when title.isNotEmpty)
        title,
      if (result.hiveMissing) l10n.voiceHiveMissing(command.hiveNumber ?? ''),
      if (result.pending.isNotEmpty)
        l10n.voicePendingCount(result.pending.length),
    ].join('. ');
  }

  /// Komutu tamamlamak için sorulan; eksik yoksa null.
  String? _question(AppLocalizations l10n, VoiceAssistantResult result) =>
      result.command is UnknownVoiceCommand
      ? l10n.voiceAskAgain
      : switch (result.question) {
          VoiceQuestion.hive => l10n.voiceAskHive,
          VoiceQuestion.apiary => l10n.voiceAskApiary,
          null => null,
        };

  /// Rehberi açar; dinleme bırakılır. "Şimdi dene" ile dönülürse baştan
  /// dinler.
  Future<void> _openGuide() async {
    final router = GoRouter.of(context);
    unawaited(ref.read(_listen.notifier).cancel());
    final tryNow = await router.push<bool>(
      AppRoutes.voiceGuide(fromAssistant: true),
    );
    if (mounted && tryNow == true) await _start();
  }

  void _open() {
    final location = ref.read(_assistant.notifier).confirm();
    if (location == null) return;
    final router = GoRouter.of(context);
    unawaited(ref.read(_listen.notifier).cancel());
    router
      ..pop()
      ..go(location);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    ref
      ..listen(_listen, (_, next) {
        if (next is VoiceHeard) unawaited(_understand(next.text));
      })
      // Soru hazır olunca (kovanı söylendi ya da seçildi) cevaplanır.
      ..listen(_assistant, (_, next) {
        if (next != null && _answers(next)) {
          unawaited(_answerQuery(next));
        } else if (_answer != null) {
          setState(() => _answer = null);
        }
      });
    // Kulaklık ya da ses tuşu: dinlemiyorsa dinler.
    ref.listen(voiceHotkeyPressesProvider, (_, _) {
      if (ref.read(_listen) is! VoiceListening) {
        unawaited(ref.read(_assistant) == null ? _start() : _correct());
      }
    });
    final listen = ref.watch(_listen);
    final result = ref.watch(_assistant);
    final listening = listen is VoiceListening;

    final Widget content;
    final Widget action;
    if (result != null) {
      content = _Result(
        result,
        assistant: _assistant,
        listening: listen,
        answer: _answer,
        onGuide: _openGuide,
      );
      final correct = BigIconButton(
        icon: listening ? Icons.stop_rounded : Icons.mic_rounded,
        label: listening ? l10n.voiceStop : l10n.voiceCorrect,
        onPressed: listening ? ref.read(_listen.notifier).stop : _correct,
      );
      action = result.ready
          ? Row(
              children: [
                correct,
                SizedBox(width: context.touchTargets.gap),
                Expanded(
                  child: BigButton(
                    label: result.command.openLabel(l10n),
                    onPressed: result.command is QueryVoiceCommand
                        ? () => context.pop()
                        : _open,
                  ),
                ),
              ],
            )
          : listening
          ? BigButton(
              label: l10n.voiceStop,
              icon: Icons.stop_rounded,
              onPressed: ref.read(_listen.notifier).stop,
            )
          : BigButton(
              label: result.command is UnknownVoiceCommand
                  ? l10n.voiceRetry
                  : l10n.voiceAnswer,
              icon: Icons.mic_rounded,
              onPressed: result.command is UnknownVoiceCommand
                  ? _start
                  : _correct,
            );
    } else {
      content = switch (listen) {
        VoiceFailed(:final failure) => _Listening(
          listening: false,
          onMic: _start,
          onGuide: _openGuide,
          message: StatusMessage(
            status: AppStatus.warning,
            message: failure.message(l10n),
          ),
        ),
        VoiceListening(:final text) || VoiceHeard(:final text) => _Listening(
          listening: listening,
          text: text,
          onMic: listening ? ref.read(_listen.notifier).stop : null,
          onGuide: _openGuide,
        ),
        VoiceIdle() => _Listening(
          listening: false,
          onMic: _start,
          onGuide: _openGuide,
        ),
      };
      action = listening
          ? BigButton(
              label: l10n.voiceStop,
              icon: Icons.stop_rounded,
              onPressed: ref.read(_listen.notifier).stop,
            )
          : BigButton(
              label: l10n.voiceRetry,
              icon: Icons.mic_rounded,
              onPressed: listen is VoiceHeard ? null : _start,
            );
    }

    return BottomActionLayout(
      separated: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: spacing.lg,
              end: spacing.sm,
              bottom: spacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.voiceAssistantTitle,
                      style: context.typography.headline,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.voiceGuideOpen,
                  icon: const Icon(Icons.help_outline_rounded),
                  onPressed: () => unawaited(_openGuide()),
                ),
                if (result != null)
                  IconButton(
                    tooltip: l10n.voiceStartOver,
                    icon: const Icon(Icons.restart_alt_rounded),
                    onPressed: _start,
                  ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => context.pop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: spacing.lg),
              child: content,
            ),
          ),
        ],
      ),
      action: action,
    );
  }
}

/// Dinleme: ortada büyük mikrofon, altında durum ve duyulan; en altta
/// örnek cümleler.
class _Listening extends StatelessWidget {
  const new({
    required this.listening,
    required this.onMic,
    required this.onGuide,
    this.text = '',
    this.message,
  });

  final bool listening;
  final String text;
  final VoidCallback? onMic;
  final VoidCallback onGuide;
  final Widget? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final colors = context.colors;
    final message = this.message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: VoiceMicButton(
            listening: listening,
            label: listening ? l10n.voiceStop : l10n.voiceRetry,
            onPressed: onMic,
          ),
        ),
        SizedBox(height: spacing.md),
        if (listening) ...[
          Text(
            l10n.voiceListening,
            textAlign: TextAlign.center,
            style: context.typography.title,
          ),
          Text(
            l10n.voiceListeningHint,
            textAlign: TextAlign.center,
            style: context.typography.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
        if (text.isNotEmpty) ...[
          SizedBox(height: spacing.lg),
          Semantics(
            liveRegion: true,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: context.typography.subtitle.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
        if (message != null) ...[SizedBox(height: spacing.lg), message],
        SizedBox(height: spacing.xl),
        const _Tips(),
        _Examples(onGuide: onGuide),
        SizedBox(height: spacing.lg),
      ],
    );
  }
}

/// İlk açılışta nasıl konuşulacağı; "Anladım" denince bir daha çıkmaz.
class _Tips extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(voiceTipsSeenProvider).value != false) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final style = context.typography.bodySmall;
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: spacing.md),
      child: NoteCard(
        icon: Icons.tips_and_updates_outlined,
        title: l10n.voiceTipsTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final tip in [
              l10n.voiceTipHive,
              l10n.voiceTipMany,
              l10n.voiceTipCorrect,
              l10n.voiceTipHeadset,
            ])
              Padding(
                padding: EdgeInsetsDirectional.only(top: spacing.xs),
                child: Text(tip, style: style),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => ref
                    .read(localSettingsRepositoryProvider)
                    .setVoiceTipsSeen(),
                child: Text(l10n.voiceTipsDismiss),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Şöyle söyleyebilirsin", altı örnek ve rehbere geçiş.
class _Examples extends StatelessWidget {
  const new({required this.onGuide});

  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final style = context.typography.bodySmall.copyWith(
      color: context.colors.textSecondary,
    );
    return NoteCard(
      icon: Icons.lightbulb_outline_rounded,
      title: l10n.voiceExamplesTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final example in [
            l10n.voiceExampleInspect,
            l10n.voiceExampleFeed,
            l10n.voiceExampleTreat,
            l10n.voiceExampleAddHive,
            l10n.voiceExampleTask,
            l10n.voiceExampleQuestion,
          ])
            Padding(
              padding: EdgeInsetsDirectional.only(top: spacing.xs),
              child: Text(example, style: style),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onGuide,
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(l10n.voiceGuideMore),
            ),
          ),
        ],
      ),
    );
  }
}

/// Anlaşılan komut: duyulan cümle, komutun kartı ve gerekiyorsa kovan ya
/// da arılık seçimi.
class _Result extends ConsumerWidget {
  const new(
    this.result, {
    required this.assistant,
    required this.listening,
    required this.onGuide,
    this.answer,
  });

  final VoidCallback onGuide;

  /// Sorunun cevabı; soru değilse ya da henüz bulunmadıysa null.
  final String? answer;

  final VoiceAssistantResult result;
  final VoiceAssistantControllerProvider assistant;

  /// Düzeltme ya da cevap dinlenirken duyulan, sonucun üstünde gösterilir.
  final VoiceListenState listening;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final gap = SizedBox(height: spacing.lg);
    final command = result.command;
    final apiaryNames = <String, String>{
      for (final summary
          in ref.watch(apiaryListProvider).value ?? const <ApiarySummary>[])
        summary.apiary.id: summary.apiary.name,
    };
    final controller = ref.read(assistant.notifier);
    final hive = result.hive;
    final apiaryId = result.apiaryId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.voiceHeardTitle),
        SizedBox(height: spacing.xs),
        if (_understood(context) case final words?) ...[
          SizedBox(height: spacing.xs),
          _HeardWords(words),
        ] else
          _said(context, result.transcript),
        for (final said in result.corrections) _said(context, said),
        if (listening case VoiceListening(:final text)) ...[
          SizedBox(height: spacing.sm),
          _ListeningLine(text: text),
        ],
        if (listening case VoiceFailed(:final failure)) ...[
          SizedBox(height: spacing.sm),
          StatusMessage(
            status: AppStatus.warning,
            message: failure.message(l10n),
          ),
        ],
        gap,
        if (command is UnknownVoiceCommand) ...[
          NoteCard(
            icon: command.icon,
            title: l10n.voiceUnknownTitle,
            message: l10n.voiceUnknownMessage,
          ),
          gap,
          _Examples(onGuide: onGuide),
        ] else ...[
          _CommandHeader(
            command: command,
            subtitle: switch ((hive, apiaryId)) {
              (final hive?, _) => [
                l10n.hiveLabel(hive.number),
                ?apiaryNames[hive.apiaryId],
              ].join(l10n.titleSeparator),
              (null, final id?) => apiaryNames[id],
              _ => null,
            },
          ),
          SizedBox(height: spacing.md),
          ..._details(context, ref, command),
          if (result.hiveMissing) ...[
            gap,
            StatusMessage(
              status: AppStatus.warning,
              message: l10n.voiceHiveMissing(command.hiveNumber ?? ''),
            ),
          ],
          if (result.hiveOptions.isNotEmpty) ...[
            gap,
            SectionLabel(l10n.voiceChooseHive),
            SizedBox(height: spacing.sm),
            ListGroup(
              children: [
                for (final option in result.hiveOptions)
                  ListRow(
                    title: l10n.hiveLabel(option.number),
                    subtitle: apiaryNames[option.apiaryId],
                    onTap: () => controller.chooseHive(option),
                  ),
              ],
            ),
          ] else if (result.needsHive &&
              result.hive == null &&
              !result.hiveMissing) ...[
            gap,
            StatusMessage(
              status: AppStatus.info,
              message: l10n.voiceSayHiveNumber,
            ),
          ],
          if (result.apiaryOptions.isNotEmpty) ...[
            gap,
            SectionLabel(l10n.voiceChooseApiary),
            SizedBox(height: spacing.sm),
            ListGroup(
              children: [
                for (final apiary in result.apiaryOptions)
                  ListRow(
                    title: apiary.name,
                    onTap: () => controller.chooseApiary(apiary.id),
                  ),
              ],
            ),
          ],
          if (result.pending.isNotEmpty) ...[
            gap,
            NoteCard(
              icon: Icons.playlist_add_check_rounded,
              title: l10n.voicePendingCount(result.pending.length),
              message: [
                for (final next in result.pending)
                  '${next.command.title(l10n)}: “${next.text}”',
              ].join('\n'),
            ),
          ],
          if (command is! UnknownVoiceCommand) ...[
            gap,
            Text(
              l10n.voiceCorrectionHint,
              style: context.typography.bodySmall.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
          if (result.ready && command is! QueryVoiceCommand) ...[
            SizedBox(height: spacing.sm),
            Text(
              l10n.voiceConfirmNote,
              style: context.typography.bodySmall.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ],
        gap,
      ],
    );
  }

  /// Duyulan cümle (ya da düzeltme), soluk ve eğik.
  Widget _said(BuildContext context, String text) => Padding(
    padding: EdgeInsetsDirectional.only(top: context.spacing.xs),
    child: Text(
      text,
      style: context.typography.body.copyWith(
        color: context.colors.textSecondary,
        fontStyle: FontStyle.italic,
      ),
    ),
  );

  /// İlk cümlenin sözcükleri ve anlaşılanlar; telefon anladıysa. İnternetle
  /// anlaşılan ya da hiç anlaşılmayan cümlede null.
  List<VoiceWord>? _understood(BuildContext context) {
    final grammar = VoiceGrammar.forLanguage(
      Localizations.localeOf(context).languageCode,
    );
    if (grammar == null || result.command is UnknownVoiceCommand) {
      return null;
    }
    final now = clock.now();
    final words = voiceUnderstoodWords(
      result.transcript,
      grammar,
      today: DateTime(now.year, now.month, now.day),
    );
    return words.any((w) => w.understood) ? words : null;
  }

  /// Komutun anlaşılan alanları.
  List<Widget> _details(
    BuildContext context,
    WidgetRef ref,
    VoiceCommand command,
  ) {
    final l10n = AppLocalizations.of(context);
    switch (command) {
      case InspectVoiceCommand(:final inspection):
        final lines = voiceInspectionSummary(l10n, inspection);
        if (lines.isEmpty) {
          return [
            NoteCard(
              icon: Icons.history_rounded,
              message: l10n.voiceNothingSaid,
            ),
          ];
        }
        return [
          ListGroup(children: [for (final line in lines) ListRow(title: line)]),
        ];
      case FeedVoiceCommand(:final kind, :final amount, :final wholeApiary):
        final units = ref.watch(regionConfigProvider).defaultUnits;
        return [
          ListGroup(
            children: [
              ListRow(
                title: l10n.feedingKind,
                value: kind?.label(l10n) ?? l10n.voiceAskInForm,
              ),
              ListRow(
                title: l10n.voiceFieldAmount,
                value: amount == null
                    ? l10n.voiceAskInForm
                    : kind == null
                    ? '${voiceFeedingAmount(amount)}'
                    : '${voiceFeedingAmount(amount)} '
                          '${feedingUnitLabel(l10n, kind, units)}',
              ),
              if (wholeApiary) ListRow(title: l10n.voiceWholeApiary),
            ],
          ),
        ];
      case AddHiveVoiceCommand(:final hiveNumber):
        return [
          ListGroup(
            children: [
              ListRow(
                title: l10n.hiveFormNumber,
                value: hiveNumber ?? l10n.voiceAskInForm,
              ),
            ],
          ),
        ];
      case TaskVoiceCommand(:final title, :final day):
        return [
          ListGroup(
            children: [
              ListRow(
                title: l10n.voiceFieldTitle,
                value: title.isEmpty ? l10n.voiceAskInForm : title,
              ),
              if (day != null)
                ListRow(
                  title: l10n.voiceFieldDay,
                  value: AppFormat.of(context).weekdayDate(day),
                ),
            ],
          ),
        ];
      case RecordVoiceCommand(:final wholeApiary):
        return [
          NoteCard(
            icon: Icons.edit_note_rounded,
            message: [
              if (wholeApiary) l10n.voiceWholeApiary,
              l10n.voiceAskInForm,
            ].join(l10n.titleSeparator),
          ),
        ];
      case QueryVoiceCommand():
        final answer = this.answer;
        if (answer == null) return const [];
        return [
          Semantics(
            liveRegion: true,
            child: Text(answer, style: context.typography.title),
          ),
        ];
      case UnknownVoiceCommand():
        return const [];
    }
  }
}

/// İkon, komutun adı ve altında kovan ya da arılık.
class _CommandHeader extends StatelessWidget {
  const new({required this.command, this.subtitle});

  final VoiceCommand command;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final subtitle = this.subtitle;
    return Row(
      children: [
        Icon(command.icon, size: context.sizes.icon, color: colors.primary),
        SizedBox(width: context.spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(command.title(l10n), style: context.typography.title),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: context.typography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Duyulan cümle: anlaşılan sözcükler koyu ve vurgulu, diğerleri soluk;
/// altında ne anlama geldiği.
class _HeardWords extends StatelessWidget {
  const new(this.words);

  final List<VoiceWord> words;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final base = context.typography.body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              for (final (i, word) in words.indexed)
                TextSpan(
                  text: i == 0 ? word.word : ' ${word.word}',
                  style: word.understood
                      ? base.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        )
                      : base.copyWith(color: colors.textSecondary),
                ),
            ],
          ),
        ),
        Text(
          l10n.voiceUnderstoodHint,
          style: context.typography.bodySmall.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Düzeltme dinlenirken: mikrofon ikonu ve duyulan.
class _ListeningLine extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(Icons.mic_rounded, color: colors.primary),
          SizedBox(width: context.spacing.sm),
          Expanded(
            child: Text(
              text.isEmpty ? l10n.voiceListening : text,
              style: context.typography.body.copyWith(
                color: colors.primary,
                fontStyle: text.isEmpty ? null : FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
