import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/core/region/region_provider.dart';
import 'package:mobil_arici/core/utils/app_format.dart';
import 'package:mobil_arici/features/apiaries/domain/apiary_summary.dart';
import 'package:mobil_arici/features/apiaries/presentation/apiary_providers.dart';
import 'package:mobil_arici/features/feeding/presentation/widgets/feeding_labels.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_rules.dart';
import 'package:mobil_arici/features/voice/presentation/voice_assistant_controller.dart';
import 'package:mobil_arici/features/voice/presentation/voice_listen_controller.dart';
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
      if (mounted) unawaited(_start());
    });
  }

  Future<void> _start() async {
    final grammar = _grammar;
    if (grammar == null) return;
    ref.read(_assistant.notifier).clear();
    await ref.read(_listen.notifier).start(grammar);
  }

  Future<void> _interpret(String transcript) async {
    final grammar = _grammar;
    if (grammar == null) return;
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(_assistant.notifier)
        .interpret(transcript, grammar);
    if (!mounted) return;
    unawaited(
      ref.read(_listen.notifier).speak(_readback(l10n, result), grammar),
    );
  }

  /// Sesli okunacak: komut, kovan ve anlaşılan alanlar.
  String _readback(AppLocalizations l10n, VoiceAssistantResult result) {
    final command = result.command;
    final hive = result.hive;
    return [
      command.title(l10n),
      if (hive != null) l10n.hiveLabel(hive.number),
      if (command case InspectVoiceCommand(:final inspection))
        ...voiceInspectionSummary(l10n, inspection),
      if (command case TaskVoiceCommand(:final title) when title.isNotEmpty)
        title,
      if (command case UnknownVoiceCommand()) l10n.voiceUnknownMessage,
    ].join('. ');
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
    ref.listen(_listen, (_, next) {
      if (next is VoiceHeard) unawaited(_interpret(next.text));
    });
    final listen = ref.watch(_listen);
    final result = ref.watch(_assistant);
    final listening = listen is VoiceListening;

    final Widget content;
    final Widget action;
    if (result != null) {
      content = _Result(result, assistant: _assistant);
      final retry = BigIconButton(
        icon: Icons.mic_rounded,
        label: l10n.voiceRetry,
        onPressed: _start,
      );
      action = result.ready
          ? Row(
              children: [
                retry,
                SizedBox(width: context.touchTargets.gap),
                Expanded(
                  child: BigButton(
                    label: result.command.openLabel(l10n),
                    onPressed: _open,
                  ),
                ),
              ],
            )
          : BigButton(
              label: l10n.voiceRetry,
              icon: Icons.mic_rounded,
              onPressed: _start,
            );
    } else {
      content = switch (listen) {
        VoiceFailed(:final failure) => _Listening(
          listening: false,
          onMic: _start,
          message: StatusMessage(
            status: AppStatus.warning,
            message: failure.message(l10n),
          ),
        ),
        VoiceListening(:final text) || VoiceHeard(:final text) => _Listening(
          listening: listening,
          text: text,
          onMic: listening ? ref.read(_listen.notifier).stop : null,
        ),
        VoiceIdle() => _Listening(listening: false, onMic: _start),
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
    this.text = '',
    this.message,
  });

  final bool listening;
  final String text;
  final VoidCallback? onMic;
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
        const _Examples(),
        SizedBox(height: spacing.lg),
      ],
    );
  }
}

/// "Şöyle söyleyebilirsin" ve dört örnek.
class _Examples extends StatelessWidget {
  const new();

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
            l10n.voiceExampleAddHive,
            l10n.voiceExampleTask,
          ])
            Padding(
              padding: EdgeInsetsDirectional.only(top: spacing.xs),
              child: Text(example, style: style),
            ),
        ],
      ),
    );
  }
}

/// Anlaşılan komut: duyulan cümle, komutun kartı ve gerekiyorsa kovan ya
/// da arılık seçimi.
class _Result extends ConsumerWidget {
  const new(this.result, {required this.assistant});

  final VoiceAssistantResult result;
  final VoiceAssistantControllerProvider assistant;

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
        Text(
          result.transcript,
          style: context.typography.body.copyWith(
            color: context.colors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
        gap,
        if (command is UnknownVoiceCommand) ...[
          NoteCard(
            icon: command.icon,
            title: l10n.voiceUnknownTitle,
            message: l10n.voiceUnknownMessage,
          ),
          gap,
          const _Examples(),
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
          ] else if (_needsHive(result)) ...[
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
          if (result.ready) ...[
            gap,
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

  /// Kovanı gereken komutta kovan yok, seçenek de yok, numara da yanlış
  /// değil: numarayı söylemesi istenir.
  static bool _needsHive(VoiceAssistantResult result) =>
      (result.command is InspectVoiceCommand ||
          result.command is FeedVoiceCommand) &&
      result.hive == null &&
      !result.hiveMissing;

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
