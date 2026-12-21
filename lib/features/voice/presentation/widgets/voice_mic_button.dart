import 'package:flutter/material.dart';
import 'package:mobil_arici/core/design_system/design_system.dart';

/// Sesli asistanın ortadaki büyük, yuvarlak mikrofonu. Dinlerken dolu ve
/// çevresinde atan halka, ikon durdur olur; dinlemiyorken çerçeveli
/// mikrofon. Durumu renk tek başına anlatmaz: ikon ve [label] de değişir.
/// Hareket azaltıldıysa halka durur.
class VoiceMicButton extends StatefulWidget {
  const new({
    required this.listening,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final bool listening;

  /// Ekran okuyucunun ve uzun basmanın etiketi ("Bitir", "Yeniden söyle").
  final String label;
  final VoidCallback? onPressed;

  @override
  State<VoiceMicButton> createState() => _VoiceMicButtonState();
}

class _VoiceMicButtonState extends State<VoiceMicButton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(VoiceMicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final animate =
        widget.listening && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!animate && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = context.sizes.voiceMic;
    final listening = widget.listening;

    final button = Material(
      shape: CircleBorder(
        side: listening
            ? BorderSide.none
            : BorderSide(color: colors.primary, width: context.strokes.focus),
      ),
      color: listening ? colors.primary : colors.surface,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: widget.onPressed,
        child: SizedBox.square(
          dimension: size,
          child: Icon(
            listening ? Icons.stop_rounded : Icons.mic_rounded,
            size: context.sizes.illustrationIcon,
            color: listening ? colors.onPrimary : colors.primary,
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.label,
        child: SizedBox.square(
          // Halka düğmenin çevresinde büyür; yer önceden ayrılır, sayfa
          // zıplamaz.
          dimension: size * 1.4,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (listening)
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) {
                    final t = _pulse.isAnimating ? _pulse.value : 0.5;
                    return Container(
                      width: size * (1 + 0.4 * t),
                      height: size * (1 + 0.4 * t),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primary.withValues(alpha: 0.25 * (1 - t)),
                      ),
                    );
                  },
                ),
              button,
            ],
          ),
        ),
      ),
    );
  }
}
