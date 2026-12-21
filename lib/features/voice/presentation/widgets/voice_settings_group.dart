import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobil_arici/core/db/local_settings_provider.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';

/// Ayarlar'daki "Sesli asistan" grubu: kulaklık ya da ses tuşuyla açma.
class VoiceSettingsGroup extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hotkey = ref.watch(voiceHotkeyEnabledProvider).value ?? false;
    final secondary = context.typography.bodySmall.copyWith(
      color: context.colors.textSecondary,
    );
    return ListGroup(
      children: [
        SwitchListTile(
          value: hotkey,
          onChanged: (enabled) => ref
              .read(localSettingsRepositoryProvider)
              .setVoiceHotkey(enabled: enabled),
          contentPadding: EdgeInsets.symmetric(horizontal: context.spacing.lg),
          title: Text(l10n.voiceHotkey, style: context.typography.body),
          subtitle: Text(l10n.voiceHotkeyHint, style: secondary),
        ),
      ],
    );
  }
}
