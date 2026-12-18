import '../backend.dart';
import 'scheduler.dart';
import 'touch_maps.dart';

/// What a gesture handler can do to an instrument (the inlets of `nc.sound`).
abstract interface class GestureHost {
  /// A `step velocity` message; velocity 0 is a note-off.
  void note(int step, int velocity);

  /// Pitch bend, -1..1 (bầu rod).
  void bend(double value);

  /// Breath level, 0..1 (sáo).
  void breath(double level);
}

/// One `p touch_<id>`.
///
/// Max receives `touch x y finger state` and `nc.touch` emits, in this order:
/// finger, y, x, state. Handlers keep that order, because the later stages
/// rely on the earlier values having been stored.
abstract class GestureHandler {
  GestureHandler(this.host, this.scheduler);

  final GestureHost host;
  final Scheduler scheduler;

  void touch(TouchPoint point);

  /// Only the bầu has a rod.
  void rod(TouchPoint point) {}

  void dispose() {}
}

int _finger(TouchPoint p) => p.finger.clamp(0, 4);

/// `makenote <velocity> <ms>`: note-on now, note-off [ms] later.
class MakeNote {
  MakeNote(this._scheduler, this._host, this.durationMs);

  final Scheduler _scheduler;
  final GestureHost _host;
  final double durationMs;
  final List<ScheduledTask> _pending = [];

  void play(int step, int velocity) {
    _host.note(step, velocity);
    late ScheduledTask task;
    task = _scheduler.after(durationMs, () {
      _pending.remove(task);
      _host.note(step, 0);
    });
    _pending.add(task);
  }

  void cancelAll() {
    for (final t in _pending) {
      t.cancel();
    }
    _pending.clear();
  }
}

/// `nc.slide`: per-finger `change -1`, so a swipe plays each zone once.
/// Values outside 0..99 (the -1 "no note" zones) are ignored (`split 0 99`).
class SlideDedupe {
  final List<int> _last = List.filled(6, -1);

  /// Returns the step if it differs from the finger's previous one.
  int? offer(int finger, int step) {
    if (step < 0 || step > 99) return null;
    if (_last[finger] == step) return null;
    _last[finger] = step;
    return step;
  }

  /// Touch up: `set -1`.
  void release(int finger) => _last[finger] = -1;
}

/// Đàn bầu: tap plays the string zone under the finger (`makenote 105 50`).
class BauHandler extends GestureHandler {
  BauHandler(super.host, super.scheduler)
      : _make = MakeNote(scheduler, host, 50);

  final MakeNote _make;
  final BendTracker _bend = BendTracker();

  @override
  void touch(TouchPoint p) {
    // Max stores the step on every message and fires on state 1 (finger down).
    if (p.phase != TouchPhase.down) return;
    _make.play(bauX.lookup(toPixel(p.x, bauWidth)), 105);
  }

  @override
  void rod(TouchPoint point) {
    final y = toPixel(point.y, surfaceHeight);
    final out = _bend.update(point.phase, y);
    if (out != null) host.bend(out);
  }

  @override
  void dispose() => _make.cancelAll();
}

/// `nc.bend`: dragging up from where you touched bends up.
/// `scale -90 90 1. -1.` then `clip -1. 1.`; release returns to 0.
class BendTracker {
  bool _open = false;
  int _stored = 0;
  int _anchor = 0;

  /// Returns the new bend value, or null when nothing is output.
  double? update(TouchPhase phase, int y) {
    switch (phase) {
      case TouchPhase.down:
        _stored = y;
        _open = true;
        _anchor = _stored;
        return null;
      case TouchPhase.move:
        _stored = y;
        if (!_open) return null;
        final dy = y - _anchor;
        return (1.0 - (dy + 90) * 2.0 / 180.0).clamp(-1.0, 1.0);
      case TouchPhase.up:
        _open = false;
        return 0.0;
    }
  }
}

/// Đàn tranh: swipe = glissando. Velocity from the time since the previous
/// note: 5 ms -> 125 down to 300 ms -> 60, slower than that -> 95.
class TranhHandler extends GestureHandler {
  TranhHandler(super.host, super.scheduler)
      : _make = MakeNote(scheduler, host, 50);

  final MakeNote _make;
  final SlideDedupe _slide = SlideDedupe();
  double? _lastNoteMs;

  @override
  void touch(TouchPoint p) {
    final f = _finger(p);
    if (p.phase == TouchPhase.up) {
      _slide.release(f);
      return;
    }
    final step = _slide.offer(f, tranhY.lookup(toPixel(p.y, surfaceHeight)));
    if (step == null) return;
    final now = scheduler.nowMs;
    final last = _lastNoteMs;
    _lastNoteMs = now;
    var velocity = 95;
    if (last != null) {
      final elapsed = now - last;
      if (elapsed >= 0 && elapsed <= 300) {
        velocity = (125 + (elapsed - 5) * (60 - 125) / (300 - 5))
            .clamp(60, 125)
            .truncate();
      }
    }
    _make.play(step, velocity);
  }

  @override
  void dispose() => _make.cancelAll();
}

/// Sáo trúc: hold to blow, slide to change hole (the previous note is released
/// first, so it is monophonic), y sets the breath, release stops the note.
class SaoHandler extends GestureHandler {
  SaoHandler(super.host, super.scheduler);

  final SlideDedupe _slide = SlideDedupe();
  final Set<int> _held = {};

  void _release() {
    for (final s in _held.toList()) {
      host.note(s, 0);
    }
    _held.clear();
  }

  @override
  void touch(TouchPoint p) {
    final f = _finger(p);
    if (p.phase == TouchPhase.up) {
      _slide.release(f);
      _release();
      return;
    }
    // `scale 50 260 1. 0.15` then `clip 0.15 1.`
    final y = toPixel(p.y, surfaceHeight);
    host.breath((1.0 + (y - 50) * (0.15 - 1.0) / (260 - 50)).clamp(0.15, 1.0));
    final step = _slide.offer(f, saoX.lookup(toPixel(p.x, surfaceWidth)));
    if (step == null) return;
    _release();
    _held.add(step);
    host.note(step, 100);
  }

  @override
  void dispose() => _held.clear();
}

/// Đàn t'rưng: tube from y, velocity from x (centre x=220 -> 120, edge -> 60).
class TrungHandler extends GestureHandler {
  TrungHandler(super.host, super.scheduler)
      : _make = MakeNote(scheduler, host, 50);

  final MakeNote _make;
  final SlideDedupe _slide = SlideDedupe();

  @override
  void touch(TouchPoint p) {
    final f = _finger(p);
    if (p.phase == TouchPhase.up) {
      _slide.release(f);
      return;
    }
    final tube = trungY.lookup(toPixel(p.y, surfaceHeight));
    final dx = (toPixel(p.x, surfaceWidth) - 220).abs();
    // `scale 0 320 120 60` with integer arguments gives an integer.
    final velocity = (120 + dx * (60 - 120) / 320).truncate();
    final step = _slide.offer(f, tube);
    if (step == null) return;
    _make.play(step, velocity);
  }

  @override
  void dispose() => _make.cancelAll();
}

/// Trống cơm: x picks a column, y the centre band (deep) or edge (bright).
class TrongHandler extends GestureHandler {
  TrongHandler(super.host, super.scheduler)
      : _make = MakeNote(scheduler, host, 50);

  final MakeNote _make;

  @override
  void touch(TouchPoint p) {
    if (p.phase != TouchPhase.down) return;
    final column = trongX.lookup(toPixel(p.x, surfaceWidth));
    final centre = trongY.lookup(toPixel(p.y, surfaceHeight));
    _make.play(trongStep.lookup(column * 2 + centre), 105);
  }

  @override
  void dispose() => _make.cancelAll();
}

/// `nc.gong <index>`: tap = short ring, hold = longer ring, tap again = stop.
class GongNote {
  GongNote(this.index, this._scheduler, this._host);

  final int index;
  final Scheduler _scheduler;
  final GestureHost _host;

  bool _toggle = false;
  bool _gateOpen = false;
  double _startMs = 0;
  ScheduledTask? _delay;

  /// Inlet 0: the gong was tapped (a bang flips the toggle).
  void tap() {
    _toggle = !_toggle;
    if (_toggle) {
      _gateOpen = true;
      _startMs = _scheduler.nowMs;
      _host.note(index, 110);
    } else {
      _delay?.cancel();
      _delay = null;
      _gateOpen = false;
      _host.note(index, 0);
    }
  }

  /// Inlet 1: a finger lifted. Decides how long the note rings.
  void release() {
    if (!_gateOpen) return;
    _gateOpen = false;
    final held = _scheduler.nowMs - _startMs;
    double? ringMs;
    if (held >= 0 && held <= 220) {
      ringMs = 150;
    } else if (held > 220 && held <= 1000) {
      ringMs = held * 6;
    }
    if (ringMs == null) return; // held longer than a second: rings until tapped
    _delay?.cancel();
    _delay = _scheduler.after(ringMs, () {
      _delay = null;
      _toggle = false;
      _host.note(index, 0);
    });
  }

  void dispose() => _delay?.cancel();
}

/// Cồng chiêng: two rows of gongs (y <= 104 top, otherwise bottom).
class GongHandler extends GestureHandler {
  GongHandler(super.host, super.scheduler) {
    for (var i = 0; i < 6; i++) {
      _gongs.add(GongNote(i, scheduler, host));
    }
  }

  final List<GongNote> _gongs = [];
  int _stored = -1;

  @override
  void touch(TouchPoint p) {
    switch (p.phase) {
      case TouchPhase.up:
        for (final g in _gongs) {
          g.release();
        }
      case TouchPhase.move:
        break;
      case TouchPhase.down:
        final y = toPixel(p.y, surfaceHeight);
        final x = toPixel(p.x, surfaceWidth);
        _stored = (y > gongRowSplit ? gongBottomX : gongTopX).lookup(x);
        if (_stored >= 0 && _stored < _gongs.length) _gongs[_stored].tap();
    }
  }

  @override
  void dispose() {
    for (final g in _gongs) {
      g.dispose();
    }
  }
}

GestureHandler createHandler(
    InstrumentId id, GestureHost host, Scheduler scheduler) {
  switch (id) {
    case InstrumentId.bau:
      return BauHandler(host, scheduler);
    case InstrumentId.tranh:
      return TranhHandler(host, scheduler);
    case InstrumentId.sao:
      return SaoHandler(host, scheduler);
    case InstrumentId.trung:
      return TrungHandler(host, scheduler);
    case InstrumentId.trong:
      return TrongHandler(host, scheduler);
    case InstrumentId.gong:
      return GongHandler(host, scheduler);
  }
}
