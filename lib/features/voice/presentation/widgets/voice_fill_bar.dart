import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';
import 'package:mobil_arici/core/l10n/generated/app_localizations.dart';
import 'package:mobil_arici/core/services/speech_recognizer.dart';
import 'package:mobil_arici/features/inspections/presentation/inspection_form_controller.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_parser.dart';
import 'package:mobil_arici/features/voice/presentation/voice_listen_controller.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';
import 'package:mobil_arici/features/voice/presentation/widgets/voice_labels.dart';

/// Muayene formunun üstünde "Sesle doldur": dokununca dinler, söylenen
/// alanları forma yazar ve sesli okur. "Kaydet" ya da "sıradaki" de
/// söylendiyse [onSave]. Dinlerken düğme duyulanı gösteren şeride döner
/// ("Bitir" ile durur). Uygulamanın dilinde sesli komut yoksa görünmez.
///
/// [handsFree] verilirse (arılık turu) altında "Eller serbest" anahtarı
/// olur: açıkken form açılınca [announce] ("Kovan 12") okunur ve
/// kendiliğinden dinlenir; her cevaptan sonra yeniden dinler. "Dur" deyince
/// ya da üç kez üst üste bir şey duyulmayınca kapanır. Kulaklık ya da ses
/// tuşu da dinlemeyi başlatır (`VoiceHotkeyScope`).
class VoiceFillBar extends ConsumerStatefulWidget {
  const new({
    required this.hiveId,
    required this.onSave,
    super.key,
    this.announce,
    this.handsFree = false,
  });

  final String hiveId;
  final Future<void> Function() onSave;
  final String? announce;
  final bool handsFree;

  @override
  ConsumerState<VoiceFillBar> createState() => _VoiceFillBarState();
}

class _VoiceFillBarState extends ConsumerState<VoiceFillBar> {
  VoiceListenControllerProvider get _listen =>
      voiceListenControllerProvider('inspection-voice:${widget.hiveId}');

  VoiceGrammar? get _grammar =>
      VoiceGrammar.forLanguage(Localizations.localeOf(context).languageCode);

  late final VoiceFillTargets _targets;

  /// Eller serbestken üst üste duyulmayan; sınırda mod kapanır.
  var _misses = 0;
  static const _maxMisses = 3;

  bool get _handsFree => widget.handsFree && ref.read(voiceHandsFreeProvider);

  @override
  void initState() {
    super.initState();
    _targets = ref.read(voiceFillTargetsProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _targets.add(widget.hiveId);
      if (_handsFree) unawaited(_announceAndListen());
    });
  }

  @override
  void dispose() {
    final hiveId = widget.hiveId;
    // Ağaç kilitliyken provider değişmez; bir sonraki karede.
    unawaited(Future.microtask(() => _targets.remove(hiveId)));
    super.dispose();
  }

  Future<void> _announceAndListen() async {
    final grammar = _grammar;
    final announce = widget.announce;
    if (grammar == null) return;
    if (announce != null) {
      await ref.read(_listen.notifier).speak(announce, grammar);
    }
    if (mounted) await _start();
  }

  Future<void> _start() async {
    final grammar = _grammar;
    if (grammar == null) return;
    await ref.read(_listen.notifier).start(grammar);
  }

  void _setHandsFree({required bool enabled}) {
    _misses = 0;
    ref.read(voiceHandsFreeProvider.notifier).setEnabled(enabled: enabled);
    if (enabled) {
      unawaited(_start());
    } else {
      unawaited(ref.read(_listen.notifier).cancel());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final grammar = _grammar;
    if (grammar == null) return const SizedBox.shrink();

    ref
      ..listen(_listen, (_, next) async {
        switch (next) {
          case VoiceHeard(:final text):
            ref.read(_listen.notifier).reset();
            _misses = 0;
            await _apply(grammar, text);
          case VoiceFailed(:final failure):
            ref.read(_listen.notifier).reset();
            await _failed(failure);
          case VoiceIdle() || VoiceListening():
            break;
        }
      })
      ..listen(voiceHotkeyPressesProvider, (_, _) {
        if (ref.read(_listen) is! VoiceListening) unawaited(_start());
      });

    final state = ref.watch(_listen);
    final handsFree = widget.handsFree && ref.watch(voiceHandsFreeProvider);
    final controller = ref.read(_listen.notifier);
    final Widget bar = switch (state) {
      VoiceListening(:final text) => _ListeningStrip(
        text: text,
        onStop: controller.stop,
      ),
      _ => BigButton(
        label: l10n.inspectionVoiceFill,
        icon: Icons.record_voice_over_outlined,
        variant: BigButtonVariant.secondary,
        onPressed: () => unawaited(_start()),
      ),
    };
    if (!widget.handsFree) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar,
        SizedBox(height: context.spacing.sm),
        ListGroup(
          children: [
            SwitchListTile(
              value: handsFree,
              onChanged: (enabled) => _setHandsFree(enabled: enabled),
              secondary: const Icon(Icons.front_hand_outlined),
              contentPadding: EdgeInsets.symmetric(
                horizontal: context.spacing.lg,
              ),
              title: Text(l10n.voiceHandsFree, style: context.typography.body),
              subtitle: Text(
                l10n.voiceHandsFreeHint,
                style: context.typography.bodySmall.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _failed(SpeechFailure failure) async {
    final l10n = AppLocalizations.of(context);
    if (_handsFree &&
        failure == SpeechFailure.noMatch &&
        ++_misses < _maxMisses) {
      await _start();
      return;
    }
    if (_handsFree) {
      ref.read(voiceHandsFreeProvider.notifier).setEnabled(enabled: false);
      _misses = 0;
      if (mounted) _show(l10n.voiceHandsFreeStopped);
      return;
    }
    if (mounted) _show(failure.message(l10n));
  }

  Future<void> _apply(VoiceGrammar grammar, String text) async {
    final l10n = AppLocalizations.of(context);
    final listen = ref.read(_listen.notifier);
    if (_handsFree && saysStopListening(text, grammar)) {
      ref.read(voiceHandsFreeProvider.notifier).setEnabled(enabled: false);
      await listen.speak(l10n.voiceHandsFreeStopped, grammar);
      return;
    }
    final voice = parseVoiceInspectionText(text, grammar);
    if (voice.isEmpty && !voice.save) {
      unawaited(ref.read(voiceMissRepositoryProvider).add(text));
      if (_handsFree) {
        await listen.speak(l10n.voiceAskAgain, grammar);
        if (mounted) await _start();
      } else {
        _show(l10n.inspectionVoiceNothing);
      }
      return;
    }
    final fill = await ref
        .read(inspectionFormControllerProvider(widget.hiveId).notifier)
        .applyVoice(voice);
    if (fill == null || !mounted) return;
    final spoken = voiceInspectionSummary(l10n, voice);
    // Bal katı kilitliyse kaydetmeden önce arıcı görsün.
    final saving = voice.save && !fill.superBlocked;
    if (saving) {
      unawaited(listen.speak(spoken.join('. '), grammar));
      await widget.onSave();
      return;
    }
    await listen.speak(
      [
        ...spoken,
        if (fill.superBlocked) l10n.inspectionVoiceSuperBlocked,
      ].join('. '),
      grammar,
    );
    if (mounted && _handsFree) await _start();
  }

  void _show(String message) {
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
