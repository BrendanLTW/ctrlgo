import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:flutter/material.dart';

/// A placeholder block while content loads (DESIGN §3 `Skeleton`), with a
/// 1.3 s shimmer. With reduce motion on it stays still.
class Skeleton extends StatefulWidget {
  const new({required this.width, required this.height, super.key});

  /// A fraction of the available width (0–1).
  final double width;
  final double height;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shimmer.stop();
    } else if (!_shimmer.isAnimating) {
      _shimmer.repeat();
    }
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shine = Colors.white.withValues(alpha: dark ? 0.06 : 0.55);
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widget.width,
      child: AnimatedBuilder(
        animation: _shimmer,
        builder: (context, _) => Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              colors: [c.fill, shine, c.fill],
              stops: [
                for (final s in [-0.3, 0.0, 0.3])
                  (_shimmer.value * 1.6 - 0.3 + s).clamp(0.0, 1.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
