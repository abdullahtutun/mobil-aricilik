import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobil_arici/app/router.dart';
import 'package:mobil_arici/app/routes.dart';
import 'package:mobil_arici/features/organization/presentation/organization_providers.dart';
import 'package:mobil_arici/features/team/presentation/team_providers.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/presentation/voice_session_providers.dart';

/// "Tuşla sesli komut" açıksa kulaklığın tuşu (oynat/duraklat, kulaklık
/// kancası) ya da ses açma tuşuna uzun basış sesli komutu başlatır: ekranda
/// "Sesle doldur" ya da asistan varsa o dinler, yoksa asistan açılır.
/// Telefon cepte, eldivenle ekrana dokunmadan.
///
/// Ses tuşunun kısa basışı sesi açmaya devam eder; yalnız basılı tutunca
/// ([longPress]) komut başlar. Kulaklık tuşu bazı telefonlarda müzik
/// uygulamasına gider; o zaman ses tuşu kullanılır.
class VoiceHotkeyScope extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  static const longPress = Duration(milliseconds: 700);

  /// Tek basışta komut başlatan kulaklık tuşları.
  static final Set<LogicalKeyboardKey> headsetKeys = {
    LogicalKeyboardKey.headsetHook,
    LogicalKeyboardKey.mediaPlayPause,
    LogicalKeyboardKey.mediaPlay,
  };

  @override
  ConsumerState<VoiceHotkeyScope> createState() => _VoiceHotkeyScopeState();
}

class _VoiceHotkeyScopeState extends ConsumerState<VoiceHotkeyScope> {
  var _registered = false;
  Timer? _volumeHold;

  /// Uzun basış komutu başlattı; tuş bırakılana kadar ses değişmesin.
  var _volumeTriggered = false;

  @override
  void dispose() {
    _unregister();
    super.dispose();
  }

  void _register() {
    if (_registered) return;
    HardwareKeyboard.instance.addHandler(_onKey);
    _registered = true;
  }

  void _unregister() {
    if (!_registered) return;
    HardwareKeyboard.instance.removeHandler(_onKey);
    _registered = false;
    _volumeHold?.cancel();
  }

  bool _onKey(KeyEvent event) {
    final key = event.logicalKey;
    if (VoiceHotkeyScope.headsetKeys.contains(key)) {
      if (event is KeyDownEvent) _trigger();
      return true;
    }
    if (key != LogicalKeyboardKey.audioVolumeUp) return false;
    switch (event) {
      case KeyDownEvent():
        _volumeTriggered = false;
        _volumeHold?.cancel();
        _volumeHold = Timer(VoiceHotkeyScope.longPress, () {
          _volumeTriggered = true;
          _trigger();
        });
        return false;
      case KeyUpEvent():
        _volumeHold?.cancel();
        final triggered = _volumeTriggered;
        _volumeTriggered = false;
        return triggered;
      default:
        return _volumeTriggered;
    }
  }

  void _trigger() {
    if (!mounted) return;
    final languageCode = Localizations.maybeLocaleOf(context)?.languageCode;
    if (languageCode == null ||
        VoiceGrammar.forLanguage(languageCode) == null ||
        !ref.read(canWriteRecordsProvider) ||
        ref.read(currentOrgIdProvider) == null) {
      return;
    }
    final router = ref.read(routerProvider);
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (ref.read(voiceFillTargetsProvider).isNotEmpty ||
        path == AppRoutes.voiceAssistantPath) {
      ref.read(voiceHotkeyPressesProvider.notifier).press();
    } else {
      unawaited(router.push(AppRoutes.voiceAssistant()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(voiceHotkeyEnabledProvider).value ?? false;
    if (enabled) {
      _register();
    } else {
      _unregister();
    }
    return widget.child;
  }
}
