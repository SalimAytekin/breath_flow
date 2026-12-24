import 'dart:math' as math;

import 'package:breathe_flow/features/coach/engine/cue_manager.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';

import 'body3d.dart';
import 'motions.dart';

double _ease(double k) => (1 - math.cos(k * math.pi)) / 2;

/// Bir seansın pozları: [ready] ms başlangıçta bekler, [reps] tekrar yapar.
/// [amp] 1 = tam, <1 = yarım tekrar.
List<(int, P, Pin)> script(Motion m, {int reps = 5, double amp = 1, int ready = 4000, int fps = 20, double speed = 1, P Function(P)? tweak, math.Random? rnd}) {
  final out = <(int, P, Pin)>[];
  var t = 0;
  final step = 1000 ~/ fps;
  void seg(P a, P b, int ms, Pin pin) {
    final n = math.max(1, (ms / speed) ~/ step);
    for (var i = 1; i <= n; i++) {
      t += step + (rnd == null ? 0 : rnd.nextInt(12) - 6);
      final p = lerp(a, b, _ease(i / n));
      out.add((t, tweak == null ? p : tweak(p), pin));
    }
  }

  void still(P a, int ms, Pin pin) => seg(a, a, ms, pin);

  still(m.start, (ready * speed).round(), m.pin);
  if (m.isHold) {
    seg(m.start, lerp(m.start, m.target, amp), 1200, m.pin);
    still(lerp(m.start, m.target, amp), (10000 * speed).round(), m.pin);
    return out;
  }
  for (var r = 0; r < reps * m.cycles; r++) {
    final flip = m.alternate && r.isOdd;
    final pin = flip ? mirrorPin(m.pin) : m.pin;
    final target = flip ? mirror(m.target) : m.target;
    final path = [m.start, ...m.via, target].map((p) => amp == 1 ? p : lerp(m.start, p, amp)).toList();
    for (var i = 1; i < path.length; i++) {
      seg(path[i - 1], path[i], m.go ~/ (path.length - 1), pin);
    }
    if (m.hold > 0) still(path.last, m.hold, pin);
    if (m.via.isNotEmpty && m.back > 1000) {
      for (var i = path.length - 1; i > 0; i--) {
        seg(path[i], path[i - 1], m.back ~/ (path.length - 1), pin);
      }
    } else {
      seg(path.last, path.first, m.back, pin);
    }
    if (m.rest > 0) still(m.start, m.rest, m.pin);
  }
  still(m.start, (1200 * speed).round(), m.pin);
  return out;
}

class SimResult {
  final MovementAnalyzer a;
  final List<Cue> spoken;
  final int activeAt;
  final Set<PositionIssue> issues;
  final Cam cam;
  SimResult(this.a, this.spoken, this.activeAt, this.issues, this.cam);
  int get reps => a.detector.reps;
  MovementSummary get summary => a.summary();
}

SimResult simulate(
  MovementSpec spec,
  Motion m, {
  int reps = 5,
  double amp = 1,
  double speed = 1,
  int fps = 20,
  double noise = .003,
  double farVis = .75,
  int seed = 7,
  double azOff = 0,
  bool otherSide = false,
  double? height,
  double? distance,
  Build build = const Build(),
  P Function(P)? tweak,
  List<(int, P, Pin)>? frames,
  P? home,
}) {
  final rnd = math.Random(seed);
  final fr = frames ?? script(m, reps: reps, amp: amp, fps: fps, speed: speed, tweak: tweak, rnd: rnd);
  final js = [for (final f in fr) joints(f.$2, b: build, pin: f.$3, home: home ?? m.start)];
  final base = Cam(azimuth: (otherSide ? -m.az : m.az) + azOff, height: height ?? m.height);
  var cam = fit(base, js);
  if (distance != null) cam = cam.at(distance);
  final a = MovementAnalyzer(spec, targetHoldMs: m.isHold ? 10000 : null);
  final spoken = <Cue>[];
  final issues = <PositionIssue>{};
  var activeAt = -1;
  for (var i = 0; i < fr.length; i++) {
    final o = a.process(shoot(fr[i].$1 + 1000, js[i], cam, noise: noise, farVis: farVis, rnd: rnd));
    if (o.speak != null) spoken.add(o.speak!);
    if (o.issue != null) issues.add(o.issue!);
    if (activeAt < 0 && o.state == CoachState.active) activeAt = fr[i].$1;
  }
  return SimResult(a, spoken, activeAt, issues, cam);
}
