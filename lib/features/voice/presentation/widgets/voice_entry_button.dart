import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/features/team/presentation/team_providers.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';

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
    return IconButton(
      tooltip: AppLocalizations.of(context).voiceAssistantTitle,
      icon: const Icon(Icons.mic_rounded),
      onPressed: () => context.push(
        AppRoutes.voiceAssistant(apiaryId: apiaryId, hiveId: hiveId),
      ),
    );
  }
}

/// Bugün'ün köşesindeki büyük sesli asistan düğmesi.
class VoiceAssistantFab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!voiceAssistantAvailable(context, ref)) return const SizedBox.shrink();
    final label = AppLocalizations.of(context).voiceAssistantTitle;
    return FloatingActionButton.large(
      heroTag: 'voice-assistant',
      tooltip: label,
      onPressed: () => context.push(AppRoutes.voiceAssistant()),
      child: const Icon(Icons.mic_rounded),
    );
  }
}
