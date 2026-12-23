import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/features/team/presentation/team_providers.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';

/// Uygulamanın dilinde sesli komut var ve kullanıcı kayıt yazabiliyor.
bool voiceAssistantAvailable(BuildContext context, WidgetRef ref) =>
    ref.watch(canWriteRecordsProvider) &&
    VoiceGrammar.forLanguage(Localizations.localeOf(context).languageCode) !=
        null;

/// Üst çubuktaki sesli asistan düğmesi; asistanı bu ekranın arılığı ve
/// kovanıyla açar. Asistan yoksa (dil, rol) hiç görünmez.
class VoiceAssistantAction extends ConsumerWidget {
  const new({super.key, this.apiaryId, this.hiveId});

  final String? apiaryId;
  final String? hiveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!voiceAssistantAvailable(context, ref)) return const SizedBox.shrink();
    final pending = ref.watch(voicePendingCommandsProvider).length;
    return IconButton(
      tooltip: _tooltip(AppLocalizations.of(context), pending),
      icon: _MicIcon(pending: pending),
      onPressed: () => context.push(
        AppRoutes.voiceAssistant(apiaryId: apiaryId, hiveId: hiveId),
      ),
    );
  }
}

/// Bugün'ün köşesindeki sesli asistan düğmesi (56dp, saha alt sınırı).
class VoiceAssistantFab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!voiceAssistantAvailable(context, ref)) return const SizedBox.shrink();
    final pending = ref.watch(voicePendingCommandsProvider).length;
    return FloatingActionButton(
      heroTag: 'voice-assistant',
      tooltip: _tooltip(AppLocalizations.of(context), pending),
      onPressed: () => context.push(AppRoutes.voiceAssistant()),
      child: _MicIcon(pending: pending),
    );
  }
}

String _tooltip(AppLocalizations l10n, int pending) => pending == 0
    ? l10n.voiceAssistantTitle
    : '${l10n.voiceAssistantTitle}${l10n.titleSeparator}'
          '${l10n.voicePendingCount(pending)}';

/// Mikrofon; sırada bekleyen sesli komut varsa sayısıyla.
class _MicIcon extends StatelessWidget {
  const new({required this.pending});

  final int pending;

  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: pending > 0,
    label: Text('$pending'),
    child: const Icon(Icons.mic_rounded),
  );
}
