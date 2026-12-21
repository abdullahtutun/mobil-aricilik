import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/features/feedback/domain/feedback.dart';
import 'package:mobil_arici/features/feedback/presentation/feedback_providers.dart';
import 'package:mobil_arici/features/organization/presentation/organization_providers.dart';
import 'package:mobil_arici/features/voice/domain/voice_misses.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';

/// Asistanın anlayamadığı cümleler (bu telefonda). "Gönder" hepsini bir
/// görüş olarak kuyruğa yazar (internet gelince gider) ve listeyi boşaltır;
/// sözlüğe sahadaki söyleyişler eklenir. Cümleler başka hiçbir yere gitmez.
class VoiceMissesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final misses = ref.watch(voiceMissesProvider).value ?? const <String>[];

    final list = ListView(
      padding: EdgeInsets.all(spacing.lg),
      children: [
        Text(
          l10n.voiceMissesIntro,
          style: context.typography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: spacing.lg),
        if (misses.isEmpty)
          EmptyState(
            icon: Icons.record_voice_over_outlined,
            title: l10n.voiceMissesEmpty,
            message: l10n.voiceMissesEmptyHint,
          )
        else
          ListGroup(
            children: [for (final miss in misses) ListRow(title: miss)],
          ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.voiceMissesTitle)),
      body: misses.isEmpty
          ? list
          : BottomActionLayout(
              body: list,
              action: Row(
                children: [
                  BigIconButton(
                    icon: Icons.delete_outline_rounded,
                    label: l10n.voiceMissesClear,
                    onPressed: () =>
                        ref.read(voiceMissRepositoryProvider).clear(),
                  ),
                  SizedBox(width: context.touchTargets.gap),
                  Expanded(
                    child: BigButton(
                      label: l10n.voiceMissesSend,
                      icon: Icons.send_rounded,
                      onPressed: () => unawaited(_send(context, ref, misses)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _send(
    BuildContext context,
    WidgetRef ref,
    List<String> misses,
  ) async {
    final l10n = AppLocalizations.of(context);
    final orgId = ref.read(currentOrgIdProvider);
    if (orgId == null) return;
    await ref
        .read(feedbackRepositoryProvider)
        .queue(
          orgId: orgId,
          kind: FeedbackKind.suggestion,
          message: voiceMissesMessage(
            misses,
            header: l10n.voiceMissesFeedbackHeader,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        );
    await ref.read(voiceMissRepositoryProvider).clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.voiceMissesSent)));
    context.pop();
  }
}
