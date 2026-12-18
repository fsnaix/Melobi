import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../character/mascot_figure.dart';

/// Melobi, the music-note mascot, who talks to the child.
///
/// Touch it and it hops and says the next of its [lines] in a printed speech
/// bubble. The screen can also make it speak with [TalkingMascotState.say]
/// (a greeting on arrival, a hint when the stage is empty). The bubble opens
/// up and to the left, so the mascot can sit in a bottom-right corner.
class TalkingMascot extends StatefulWidget {
  const TalkingMascot({
    super.key,
    required this.height,
    required this.lines,
    required this.name,
  });

  final double height;

  /// What it says on each touch, in turn.
  final List<String> lines;

  /// Its name for screen readers.
  final String name;

  @override
  State<TalkingMascot> createState() => TalkingMascotState();
}

class TalkingMascotState extends State<TalkingMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  String? _text;
  int _next = 0;
  Timer? _hide;

  /// Says [text] for a few seconds (longer lines stay longer).
  void say(String text) {
    _hide?.cancel();
    setState(() => _text = text);
    if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _hop.forward(from: 0);
    }
    final ms = 1800 + text.length * 60;
    _hide = Timer(Duration(milliseconds: ms), () {
      if (mounted) setState(() => _text = null);
    });
  }

  void _touched() {
    if (widget.lines.isEmpty) return;
    say(widget.lines[_next % widget.lines.length]);
    _next++;
  }

  @override
  void dispose() {
    _hide?.cancel();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final h = widget.height;
    final bubbleW = math.max(200.0, h * 1.5);
    return SizedBox(
      width: h * 0.8,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              label: widget.name,
              child: GestureDetector(
                key: const Key('mascot'),
                behavior: HitTestBehavior.opaque,
                onTap: _touched,
                child: AnimatedBuilder(
                  animation: _hop,
                  builder: (context, child) {
                    final v = _hop.value;
                    final y = v == 0 || v == 1
                        ? 0.0
                        : math.sin(v * math.pi * 2).abs();
                    return Transform.translate(
                      offset: Offset(0, -y * h * 0.12),
                      child: child,
                    );
                  },
                  child: ExcludeSemantics(child: MascotFigure(height: h)),
                ),
              ),
            ),
          ),
          Positioned(
            right: h * 0.55,
            bottom: h * 0.72,
            width: bubbleW,
            child: IgnorePointer(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (child, a) => ScaleTransition(
                  scale: a,
                  alignment: Alignment.bottomRight,
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: _text == null
                    ? const SizedBox.shrink()
                    : Align(
                        key: ValueKey(_text),
                        alignment: Alignment.bottomRight,
                        child: Semantics(
                          liveRegion: true,
                          child: _Bubble(text: _text!, tokens: t),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A paper speech bubble with a carved outline and an off-register red
/// block behind it, its tail pointing down-right at the mascot.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.tokens});
  final String text;
  final MelobiTokens tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    return CustomPaint(
      painter: _BubblePainter(t),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 26),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: MelobiTokens.displayFont,
            fontVariations: MelobiTokens.displayWeight(700),
            fontSize: 22,
            height: 1.2,
            color: t.printInk,
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.t);
  final MelobiTokens t;

  Path _shape(Size s) {
    const tail = 16.0;
    final body = RRect.fromLTRBR(
        0, 0, s.width, s.height - tail, const Radius.circular(20));
    final tip = Path()
      ..moveTo(s.width - 54, s.height - tail - 2)
      ..lineTo(s.width - 18, s.height)
      ..lineTo(s.width - 26, s.height - tail - 2)
      ..close();
    return Path.combine(PathOperation.union, Path()..addRRect(body), tip);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _shape(size);
    canvas.drawPath(path.shift(const Offset(5, 5)), Paint()..color = t.sonRed);
    canvas.drawPath(path, Paint()..color = t.paper);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = t.printInk,
    );
  }

  @override
  bool shouldRepaint(_BubblePainter old) => false;
}
