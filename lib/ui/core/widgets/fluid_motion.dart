import 'package:material_ui/material_ui.dart';

/// Subtle fade + vertical glide entrance animation tuned for 60fps Android UI.
class FluidEntrance extends StatelessWidget {
  const FluidEntrance({
    super.key,
    required this.child,
    this.offsetY = 14,
    this.duration = const Duration(milliseconds: 420),
    this.delayIndex = 0,
  });

  final Widget child;
  final double offsetY;
  final Duration duration;
  final int delayIndex;

  @override
  Widget build(BuildContext context) {
    final extraMs = (delayIndex.clamp(0, 6)) * 45;
    final total = Duration(milliseconds: duration.inMilliseconds + extraMs);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: Curves.easeOutQuart,
      builder: (context, value, widgetChild) {
        final dy = (1.0 - value) * offsetY;
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}

/// Subtle tactile scale feedback wrapper for cards & folios.
class FluidTapScale extends StatefulWidget {
  const FluidTapScale({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
  });

  final Widget child;
  final VoidCallback onTap;
  final BorderRadius borderRadius;

  @override
  State<FluidTapScale> createState() => _FluidTapScaleState();
}

class _FluidTapScaleState extends State<FluidTapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.982 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          child: widget.child,
        ),
      ),
    );
  }
}
