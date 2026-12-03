import 'package:flutter/material.dart';

import 'tokens/songlet_colors.dart';

/// The page stock: warm paper under everything.
///
/// A flat colour plus a laid-paper texture — fine horizontal lines, the way a
/// letterpress sheet catches the light — and nothing that moves. Replaces the
/// old drifting aurora: the product is printed, not projected.
///
/// The paper is painted *behind* the page rather than as an ancestor of it, so
/// Material ink and list tiles still find their own Material.
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, this.child, this.texture = true});

  final Widget? child;

  /// Draws the laid-paper lines. Off for surfaces that print their own
  /// (the share card, full-bleed media).
  final bool texture;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.canvas,
              gradient: LinearGradient(
                begin: AlignmentDirectional.topCenter,
                end: AlignmentDirectional.bottomCenter,
                colors: [
                  c.canvas,
                  Color.alphaBlend(
                    c.surfaceMuted.withValues(alpha: 0.32),
                    c.canvas,
                  ),
                ],
              ),
            ),
          ),
          if (texture)
            IgnorePointer(
              child: CustomPaint(
                painter: LaidPaperPainter(color: c.hairline),
              ),
            ),
          if (texture)
            IgnorePointer(
              child: CustomPaint(
                painter: PaperGrainPainter(color: c.ink),
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}

/// Paints the laid-paper lines: one hairline every [spacing] points, at low
/// alpha, so the page reads as stock rather than as a flat fill.
class LaidPaperPainter extends CustomPainter {
  const LaidPaperPainter({required this.color, this.spacing = 6});

  final Color color;
  final double spacing;

  /// Very low alpha: the texture must never compete with the text.
  static const double opacity = 0.11;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = 0.6;
    for (var y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant LaidPaperPainter old) =>
      old.color != color || old.spacing != spacing;
}

/// Paints the tooth of the stock: a deterministic speckle, so the page looks
/// printed rather than rendered. Fixed seed — the grain never crawls.
class PaperGrainPainter extends CustomPainter {
  const PaperGrainPainter({required this.color, this.seed = 7});

  final Color color;
  final int seed;

  /// Barely there: enough to break the flat fill, not enough to read as noise.
  static const double opacity = 0.035;

  @override
  void paint(Canvas canvas, Size size) {
    final random = _Lcg(seed);
    final paint = Paint()..color = color.withValues(alpha: opacity);
    final count = (size.width * size.height / 950).clamp(0, 900).toInt();
    for (var i = 0; i < count; i++) {
      final dx = random.next() * size.width;
      final dy = random.next() * size.height;
      final r = 0.4 + random.next() * 0.8;
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant PaperGrainPainter old) =>
      old.color != color || old.seed != seed;
}

/// A tiny linear congruential generator: the same grain on every frame.
class _Lcg {
  _Lcg(this._state);

  int _state;

  double next() {
    _state = (_state * 1103515245 + 12345) & 0x7fffffff;
    return _state / 0x7fffffff;
  }
}
