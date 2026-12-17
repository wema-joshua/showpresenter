import 'package:flutter/material.dart';

import '../../core/extensions/context_extensions.dart';

/// A lightweight shimmer built from an AnimatedBuilder + gradient sweep —
/// no external package needed for one effect this small.
class LoadingShimmer extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const LoadingShimmer({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 8,
  });

  @override
  State<LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.borderColor.withValues(alpha: 0.5);
    final highlight = context.borderColor.withValues(alpha: 0.15);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1 + _controller.value * 3, 0),
                  end: Alignment(0 + _controller.value * 3, 0),
                  colors: [base, highlight, base],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PresentationCardSkeleton extends StatelessWidget {
  const PresentationCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: context.borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          LoadingShimmer(height: 110, radius: 12),
          SizedBox(height: 14),
          LoadingShimmer(height: 14, width: 160),
          SizedBox(height: 8),
          LoadingShimmer(height: 12, width: 100),
        ],
      ),
    );
  }
}
