import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../core/backend.dart';

/// A small round seal under a player on the stage: which loop it plays.
///
/// One dot is pattern 1, two dots pattern 2, a heart the child's own. It is
/// printed in the player's colour, with the paper-coloured off-register
/// block behind it as on the play seal. Tapping it turns the seal over to
/// the next pattern (not with reduced motion).
class PatternSeal extends StatefulWidget {
  const PatternSeal({
    super.key,
    required this.id,
    required this.source,
    required this.diameter,
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final InstrumentId id;
  final LoopSource source;
  final double diameter;

  /// Screen reader label ("Change pattern") and current pattern name.
  final String label, value;
  final VoidCallback onPressed;

  @override
  State<PatternSeal> createState() => _PatternSealState();
}

class _PatternSealState extends State<PatternSeal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  bool _down = false;
  late LoopSource _shown = widget.source;

  @override
  void didUpdateWidget(PatternSeal old) {
    super.didUpdateWidget(old);
    if (old.source == widget.source) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _shown = widget.source;
    } else {
      _flip.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final d = widget.diameter;
    return Semantics(
      button: true,
      label: widget.label,
      value: widget.value,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.9 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: SizedBox.square(
            dimension: d,
            child: AnimatedBuilder(
              animation: _flip,
              builder: (context, _) {
                final v = _flip.value;
                // Edge-on at the middle; the new face shows after it.
                if (v >= 0.5 || !_flip.isAnimating) _shown = widget.source;
                final turn = _flip.isAnimating ? math.cos(v * math.pi).abs() : 1.0;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(math.max(turn, 0.02), 1, 1),
                  child: CustomPaint(
                    painter: _PatternSealPainter(
                      field: t.fieldOf(widget.id),
                      mark: t.onFieldOf(widget.id),
                      paper: t.paper,
                      ink: t.printInk,
                      source: _shown,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PatternSealPainter extends CustomPainter {
  _PatternSealPainter({
    required this.field,
    required this.mark,
    required this.paper,
    required this.ink,
    required this.source,
  });

  final Color field, mark, paper, ink;
  final LoopSource source;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final line = math.max(2.0, r * 0.07);
    Paint stroke(double w, Color col) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeJoin = StrokeJoin.round
      ..color = col;

    // Off-register paper block, then the seal in the player's colour.
    canvas.drawCircle(c + Offset(-r * 0.06, r * 0.08), r * 0.92,
        Paint()..color = paper);
    canvas.drawCircle(c, r * 0.92, Paint()..color = field);
    canvas.drawCircle(c, r * 0.92, stroke(math.max(3.0, r * 0.1), ink));
    canvas.drawCircle(c, r * 0.72, stroke(line * 0.6, mark.withValues(alpha: 0.7)));

    final fill = Paint()..color = mark;
    final dot = r * 0.17;
    switch (source) {
      case LoopSource.a:
        canvas.drawCircle(c, dot * 1.15, fill);
      case LoopSource.b:
        canvas.drawCircle(c + Offset(-r * 0.27, 0), dot, fill);
        canvas.drawCircle(c + Offset(r * 0.27, 0), dot, fill);
      case LoopSource.mine:
        final s = r * 0.42;
        final heart = Path()
          ..moveTo(c.dx, c.dy + s)
          ..cubicTo(c.dx - s * 1.5, c.dy + s * 0.1, c.dx - s * 0.9,
              c.dy - s * 1.0, c.dx, c.dy - s * 0.35)
          ..cubicTo(c.dx + s * 0.9, c.dy - s * 1.0, c.dx + s * 1.5,
              c.dy + s * 0.1, c.dx, c.dy + s)
          ..close();
        canvas.drawPath(heart, fill);
    }
  }

  @override
  bool shouldRepaint(_PatternSealPainter old) =>
      old.source != source || old.field != field || old.mark != mark;
}
