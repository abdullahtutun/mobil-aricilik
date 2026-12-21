import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/features/inspections/presentation/inspection_form_controller.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';
import 'package:mobil_arici/features/voice/presentation/voice_listen_controller.dart';
import 'package:mobil_arici/features/voice/presentation/widgets/voice_labels.dart';

/// Muayene formunun üstünde "Sesle doldur": dokununca dinler, söylenen
/// alanları forma yazar ve sesli okur. "Kaydet" de söylendiyse [onSave].
/// Dinlerken düğme duyulanı gösteren şeride döner ("Bitir" ile durur).
/// Uygulamanın dilinde sesli komut yoksa görünmez.
class VoiceFillBar extends ConsumerWidget {
  const new({required this.hiveId, required this.onSave, super.key});

  final String hiveId;
  final Future<void> Function() onSave;

  VoiceListenControllerProvider get _listen =>
      voiceListenControllerProvider('inspection-voice:$hiveId');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final grammar = VoiceGrammar.forLanguage(
      Localizations.localeOf(context).languageCode,
    );
    if (grammar == null) return const SizedBox.shrink();

    ref.listen(_listen, (_, next) async {
      switch (next) {
        case VoiceHeard(:final text):
          ref.read(_listen.notifier).reset();
          await _apply(context, ref, grammar, text);
        case VoiceFailed(:final failure):
          ref.read(_listen.notifier).reset();
          if (context.mounted) _show(context, failure.message(l10n));
        case VoiceIdle() || VoiceListening():
          break;
      }
    });

    final state = ref.watch(_listen);
    final controller = ref.read(_listen.notifier);
    if (state case VoiceListening(:final text)) {
      return _ListeningStrip(text: text, onStop: controller.stop);
    }
    return BigButton(
      label: l10n.inspectionVoiceFill,
      icon: Icons.record_voice_over_outlined,
      variant: BigButtonVariant.secondary,
      onPressed: () => unawaited(controller.start(grammar)),
    );
  }

  Future<void> _apply(
    BuildContext context,
    WidgetRef ref,
    VoiceGrammar grammar,
    String text,
  ) async {
    final l10n = AppLocalizations.of(context);
    final voice = parseVoiceInspectionText(text, grammar);
    if (voice.isEmpty && !voice.save) {
      _show(context, l10n.inspectionVoiceNothing);
      return;
    }
    final fill = await ref
        .read(inspectionFormControllerProvider(hiveId).notifier)
        .applyVoice(voice);
    if (fill == null || !context.mounted) return;
    final spoken = voiceInspectionSummary(l10n, voice);
    if (spoken.isNotEmpty) {
      unawaited(ref.read(_listen.notifier).speak(spoken.join('. '), grammar));
    }
    // Bal katı kilitliyse kaydetmeden önce arıcı görsün.
    if (voice.save && !fill.superBlocked) await onSave();
  }

  static void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Dinlerken: atan mikrofon ikonu, "Dinliyorum…" ve duyulan; yanında Bitir.
class _ListeningStrip extends StatelessWidget {
  const new({required this.text, required this.onStop});

  final String text;
  final Future<void> Function() onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;

    return Container(
      constraints: BoxConstraints(minHeight: context.touchTargets.button),
      padding: EdgeInsetsDirectional.only(
        start: spacing.md,
        end: spacing.xs,
        top: spacing.xs,
        bottom: spacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(context.radii.button),
        border: Border.all(color: colors.primary, width: context.strokes.focus),
      ),
      child: Row(
        children: [
          Icon(Icons.mic_rounded, color: colors.primary),
          SizedBox(width: spacing.sm),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                text.isEmpty ? l10n.voiceListening : text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.typography.body.copyWith(
                  fontStyle: text.isEmpty ? null : FontStyle.italic,
                ),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.stop_rounded),
            label: Text(l10n.voiceStop),
          ),
        ],
      ),
    );
  }
}
