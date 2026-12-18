import 'dart:math' as math;
import 'package:flutter/painting.dart';

import '../../core/backend.dart';
import '../../core/music/touch_maps.dart';
import 'instrument_surface.dart';

/// Đàn t'rưng: graduated bamboo tubes struck with mallets. The tube hit gives
/// the note, where along the tube it is hit gives the strength.
///
/// The picture (1280x1280, square) stands the instrument upright like a
/// ladder: 14 horizontal tubes hang from two ropes, longest at the bottom,
/// each sloping down a little to the right (about 0.13 px per px). The Max
/// photo `photo.trung.png` (canonical 540x304) has 11 tubes, longest at the
/// top, and `trungY` gives them steps 0 (longest, lowest) to 10. Here the
/// bottom 11 tubes are steps 0..10 going up, so the longest is still the
/// lowest note; the 3 shortest tubes at the top have no Max counterpart and
/// play the top step too, so a child's tap never lands on a dead tube.
///
/// Measured on the picture, per tube from the bottom: the centre-line y at
/// x=700 ([_y700]), and the left and right ends ([_left], [_right]). A touch
/// takes the tube whose centre line is nearest vertically, anywhere up to
/// half the gap to the next tube (so the whole gap between thin tubes
/// counts), and within 25 px of the tube's ends. Canonical y is the middle
/// of that step's band in `trungY` (so the same step plays); canonical x runs
/// along the tube so its middle is canonical 220 (velocity 120) and its ends
/// are 0 and 440 (velocity 79).
class TrungSurface extends InstrumentSurface {
  const TrungSurface();

  @override
  InstrumentId get id => InstrumentId.trung;

  @override
  Size get imageSize => const Size(1280, 1280);

  /// Tube centre-line y at x=700, bottom (longest) to top (shortest).
  static const List<double> _y700 = [
    820, 745, 677, 612, 550, 490, 432, 373, 318, 264, 213, 163, 110, 61,
  ];
  static const List<double> _left = [
    410, 447, 473, 496, 518, 540, 558, 575, 593, 608, 630, 647, 660, 668,
  ];
  static const List<double> _right = [
    915, 878, 862, 850, 832, 815, 805, 805, 805, 802, 802, 802, 805, 840,
  ];

  /// Half the tube's thickness (for drawing feedback).
  static const List<double> _half = [
    31, 29, 27, 26, 25, 24, 22, 21, 20, 19, 18, 17, 16, 15,
  ];

  static const double _slope = 0.13;
  static const int tubeCount = 14;

  /// Steps of the 11 musical tubes; the 3 on top repeat the highest.
  static int stepOf(int tube) => math.min(tube, 10);

  static double _cy(int tube, double x) => _y700[tube] + _slope * (x - 700);

  /// Middle canonical pixel row of each step's band in [trungY].
  static const List<int> _bandRow = [
    14, 44, 76, 107, 135, 160, 185, 211, 237, 262, 290,
  ];

  @override
  List<Offset> get marks => [
        for (var k = 0; k < 11; k++)
          Offset((_left[k] + _right[k]) / 2,
              _cy(k, (_left[k] + _right[k]) / 2)),
      ];

  @override
  double get markRadius => 20;

  @override
  Alignment get playerCorner => Alignment.bottomLeft;

  /// Index of the tube under [p], or null.
  int? tubeAt(Offset p) {
    var best = -1;
    var bestD = double.infinity;
    for (var k = 0; k < tubeCount; k++) {
      final d = (p.dy - _cy(k, p.dx)).abs();
      if (d < bestD) {
        bestD = d;
        best = k;
      }
    }
    final k = best;
    // Reach: half the gap to the neighbour on the touch's side; a little
    // more than a tube's own thickness at the two outer tubes.
    final above = p.dy < _cy(k, p.dx);
    final other = above ? k + 1 : k - 1;
    final reach = other < 0 || other >= tubeCount
        ? _half[k] + 18
        : (_cy(k, p.dx) - _cy(other, p.dx)).abs() / 2;
    if (bestD > reach) return null;
    if (p.dx < _left[k] - 25 || p.dx > _right[k] + 25) return null;
    return k;
  }

  @override
  Offset? toCanonical(Offset p) {
    final k = tubeAt(p);
    if (k == null) return null;
    final u = ((p.dx - _left[k]) / (_right[k] - _left[k])).clamp(0.0, 1.0);
    final x = (220 + (u - 0.5) * 440) / surfaceWidth;
    final y = (_bandRow[stepOf(k)] + 0.5) / surfaceHeight;
    return Offset(x, y);
  }

  /// The struck tube shakes and rings: a red outline jitters and fades, with
  /// a gold ripple spreading from the mallet.
  @override
  void paintFeedback(Canvas canvas, List<SurfaceHit> hits, double now) {
    for (final h in hits) {
      final age = now - h.time;
      if (age < 0 || age > 0.7) continue;
      final k = tubeAt(h.at);
      if (k == null) continue;
      final fade = math.exp(-age * 4.5);
      final shake = 5 * fade * math.sin(age * 70);
      final l = _left[k], r = _right[k], t = _half[k] + 3;
      final path = Path()
        ..moveTo(l, _cy(k, l) - t + shake)
        ..lineTo(r, _cy(k, r) - t + shake)
        ..lineTo(r, _cy(k, r) + t + shake)
        ..lineTo(l, _cy(k, l) + t + shake)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFFB0321E).withValues(alpha: 0.85 * fade),
      );
      canvas.drawPath(
        path,
        Paint()..color = const Color(0xFFE5B62C).withValues(alpha: 0.22 * fade),
      );
      canvas.drawCircle(
        h.at,
        14 + age * 90,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFF2E2216).withValues(alpha: 0.6 * fade),
      );
    }
  }
}
