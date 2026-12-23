import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';
import 'package:mobil_arici/features/voice/presentation/voice_listen_controller.dart';

/// "Asistana nasıl söylenir": her iş için kısa bir kalıp ve örnek
/// cümleler. Örneklerde asistanın dinlediği sözcükler koyu; koyuluk o dilin
/// sözlüğünden hesaplanır, rehber asistanla çelişmez. Hoparlör örneği
/// sesli okur (okuması zayıf ya da eldivenli arıcı için). "Şimdi dene"
/// asistanı açar.
///
/// [fromAssistant]: asistandan açıldı; "Şimdi dene" ona geri döner.
class VoiceGuideScreen extends ConsumerWidget {
  const new({super.key, this.fromAssistant = false});

  final bool fromAssistant;

  /// Sesli okumanın sahibi.
  static const listenTarget = 'guide';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Okumanın sahibi ekran açık kaldıkça yaşar: dinleyen olmazsa hemen
    // kapanır ve kapanırken okumayı susturur. Ekrandan çıkınca okuma susar.
    ref.watch(voiceListenControllerProvider(listenTarget));
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final gap = SizedBox(height: spacing.lg);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.voiceGuideTitle)),
      body: BottomActionLayout(
        separated: true,
        body: ListView(
          padding: EdgeInsets.all(spacing.lg),
          children: [
            Text(
              l10n.voiceGuideIntro,
              style: context.typography.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            gap,
            SectionCard(
              title: l10n.voiceGuideBasicsTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (icon, text) in [
                    (
                      Icons.record_voice_over_outlined,
                      l10n.voiceGuideBasicShort,
                    ),
                    (Icons.numbers_rounded, l10n.voiceTipHive),
                    (Icons.fact_check_outlined, l10n.voiceGuideBasicSave),
                    (Icons.headset_mic_outlined, l10n.voiceTipHeadset),
                  ])
                    _Point(icon: icon, text: text),
                ],
              ),
            ),
            for (final topic in _topics(l10n)) ...[gap, _TopicCard(topic)],
          ],
        ),
        action: BigButton(
          label: l10n.voiceGuideTry,
          icon: Icons.mic_rounded,
          onPressed: () => _try(context),
        ),
      ),
    );
  }

  void _try(BuildContext context) {
    if (fromAssistant) {
      context.pop(true);
    } else {
      context.pushReplacement(AppRoutes.voiceAssistant());
    }
  }

  /// Arıcının en sık yaptığından başlayarak işler.
  static List<_Topic> _topics(AppLocalizations l10n) => [
    _Topic(
      icon: Icons.fact_check_outlined,
      title: l10n.voiceCommandInspect,
      how: l10n.voiceGuideInspectHow,
      examples: [
        l10n.voiceExampleInspect,
        l10n.voiceGuideInspectNone,
        l10n.voiceGuideInspectCells,
      ],
      words: l10n.voiceGuideInspectWords,
    ),
    _Topic(
      icon: Icons.water_drop_outlined,
      title: l10n.voiceCommandFeed,
      how: l10n.voiceGuideFeedHow,
      examples: [l10n.voiceExampleFeed, l10n.voiceGuideFeedAll],
    ),
    _Topic(
      icon: Icons.medication_outlined,
      title: l10n.voiceGuideRecordsTitle,
      how: l10n.voiceGuideRecordsHow,
      examples: [
        l10n.voiceExampleTreat,
        l10n.voiceGuideVarroa,
        l10n.voiceGuideQueen,
        l10n.voiceGuideHarvest,
      ],
    ),
    _Topic(
      icon: Icons.add_box_outlined,
      title: l10n.voiceCommandAddHive,
      how: l10n.voiceGuideAddHiveHow,
      examples: [l10n.voiceExampleAddHive],
    ),
    _Topic(
      icon: Icons.task_alt_rounded,
      title: l10n.voiceCommandTask,
      how: l10n.voiceGuideTaskHow,
      examples: [l10n.voiceExampleTask, l10n.voiceGuideTaskDay],
    ),
    _Topic(
      icon: Icons.help_outline_rounded,
      title: l10n.voiceGuideQuestionTitle,
      how: l10n.voiceGuideQuestionHow,
      examples: [l10n.voiceExampleQuestion, l10n.voiceGuideToday],
    ),
    // Düzeltme ve birden çok iş tek başına komut değil; koyu yazılmaz.
    _Topic(
      icon: Icons.edit_outlined,
      title: l10n.voiceGuideCorrectTitle,
      how: l10n.voiceGuideCorrectHow,
      examples: [
        l10n.voiceGuideCorrectFrames,
        l10n.voiceGuideCorrectClear,
        l10n.voiceGuideCorrectHive,
      ],
      highlight: false,
    ),
    _Topic(
      icon: Icons.playlist_add_check_rounded,
      title: l10n.voiceGuideManyTitle,
      how: l10n.voiceGuideManyHow,
      examples: [l10n.voiceGuideMany],
      highlight: false,
    ),
    _Topic(
      icon: Icons.front_hand_outlined,
      title: l10n.voiceHandsFree,
      how: l10n.voiceGuideHandsFreeHow,
      examples: const [],
    ),
  ];
}

class _Topic {
  const new({
    required this.icon,
    required this.title,
    required this.how,
    required this.examples,
    this.words,
    this.highlight = true,
  });

  final IconData icon;
  final String title;

  /// Cümlenin kalıbı: ne, hangi sırayla söylenir.
  final String how;
  final List<String> examples;

  /// Anlaşılan alanların listesi; yalnız muayenede.
  final String? words;

  /// Örneklerde dinlenen sözcükler koyu yazılır.
  final bool highlight;
}

class _TopicCard extends StatelessWidget {
  const new(this.topic);

  final _Topic topic;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final words = topic.words;
    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(
                    topic.icon,
                    size: context.sizes.icon,
                    color: colors.primary,
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Text(topic.title, style: context.typography.title),
                  ),
                ],
              ),
            ),
            SizedBox(height: spacing.sm),
            Text(topic.how, style: context.typography.body),
            if (words != null) ...[
              SizedBox(height: spacing.sm),
              Text(
                words,
                style: context.typography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (topic.examples.isNotEmpty) ...[
              SizedBox(height: spacing.sm),
              for (final example in topic.examples)
                _Example(example, highlight: topic.highlight),
            ],
          ],
        ),
      ),
    );
  }
}

/// Örnek cümle ve onu sesli okuyan hoparlör.
class _Example extends ConsumerWidget {
  const new(this.text, {required this.highlight});

  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final base = context.typography.body;
    final grammar = VoiceGrammar.forLanguage(
      Localizations.localeOf(context).languageCode,
    );
    final words = grammar == null || !highlight
        ? null
        : voiceExampleWords(text, grammar, today: _today());
    final sentence = words == null
        ? Text(
            text,
            style: base.copyWith(
              color: colors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          )
        : Text.rich(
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
          );
    return Row(
      children: [
        Expanded(child: sentence),
        IconButton(
          tooltip: l10n.voiceGuideHear,
          icon: const Icon(Icons.volume_up_outlined),
          onPressed: grammar == null
              ? null
              : () => unawaited(
                  ref
                      .read(
                        voiceListenControllerProvider(
                          VoiceGuideScreen.listenTarget,
                        ).notifier,
                      )
                      .speak(_spoken(text), grammar),
                ),
        ),
      ],
    );
  }

  static DateTime _today() {
    final now = clock.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Okunacak cümle: tırnaksız.
  static String _spoken(String text) =>
      text.replaceAll(RegExp('[“”„«»"]'), '').trim();
}

/// İkonlu kısa kural.
class _Point extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: spacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.primary),
          SizedBox(width: spacing.md),
          Expanded(child: Text(text, style: context.typography.body)),
        ],
      ),
    );
  }
}
