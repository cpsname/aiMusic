import 'package:flutter/material.dart';

import '../motion.dart';
import '../tokens/songlet_type.dart';

/// A staggered entrance: the block fades and rises into place, a beat after the
/// one above it. Used to give a page a reading order instead of dropping every
/// card on screen at once.
///
/// Reduce-motion shows the block immediately (no transform, no fade).
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.rise = 14,
    this.step = 60,
    this.duration = 420,
  });

  /// Position in the sequence; the delay is [step] × index.
  final int index;
  final Widget child;

  /// How far the block rises, in logical pixels.
  final double rise;

  /// Delay between two blocks, in milliseconds.
  final int step;
  final int duration;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.duration),
  );
  late final Animation<double> _curved = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MotionPolicy.reduceMotion(context)) {
      _controller.value = 1;
      return;
    }
    Future<void>.delayed(
      Duration(milliseconds: widget.step * widget.index),
      () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MotionPolicy.reduceMotion(context)) return widget.child;
    return AnimatedBuilder(
      animation: _curved,
      builder: (context, child) => Opacity(
        opacity: _curved.value,
        child: Transform.translate(
          offset: Offset(0, widget.rise * (1 - _curved.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Press feedback with a spring: the block dips under the finger and springs
/// back. Nothing animates on tap targets the pointer never touches.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.scale = 0.975,
    this.enabled = true,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool value) {
    if (!widget.enabled || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    if (MotionPolicy.reduceMotion(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// The wordmark as a rubber stamp: a small rotated plate, printed — the one
/// piece of the identity that is allowed to be crooked.
class StampTag extends StatelessWidget {
  const StampTag({
    super.key,
    required this.label,
    this.color,
    this.background,
    this.rotation = -0.05,
  });

  final String label;
  final Color? color;
  final Color? background;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: SongletType.eyebrow.copyWith(
            color: color,
            fontSize: 9,
            letterSpacing: 1.6,
          ),
        ),
      ),
    );
  }
}
