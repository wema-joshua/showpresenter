import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/ai_models.dart';
import '../../core/theme/app_colors.dart';

/// Concentric pulsing rings behind the mic icon while actively listening.
class MicPulse extends StatefulWidget {
  final ListeningState state;
  final double size;

  const MicPulse({super.key, required this.state, this.size = 88});

  @override
  State<MicPulse> createState() => _MicPulseState();
}

class _MicPulseState extends State<MicPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _color => switch (widget.state) {
    ListeningState.listening => AppColors.primary,
    ListeningState.analyzing => AppColors.accent,
    ListeningState.paused => Colors.grey,
    ListeningState.idle => Colors.grey,
  };

  IconData get _icon => widget.state == ListeningState.paused
      ? LucideIcons.micOff
      : LucideIcons.mic;

  @override
  Widget build(BuildContext context) {
    final active =
        widget.state == ListeningState.listening ||
        widget.state == ListeningState.analyzing;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              if (active)
                for (final delay in [0.0, 0.33, 0.66])
                  _ring((_controller.value + delay) % 1.0),
              Container(
                width: widget.size * 0.6,
                height: widget.size * 0.6,
                decoration: BoxDecoration(
                  color: _color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _icon,
                  color: Colors.white,
                  size: widget.size * 0.28,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _ring(double t) {
    final scale = 0.6 + t * 0.75;
    final opacity = (1 - t).clamp(0.0, 1.0).toDouble() * 0.45;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _color.withValues(alpha: opacity),
            width: 2,
          ),
        ),
      ),
    );
  }
}
