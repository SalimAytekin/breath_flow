// Sentetik landmark kayıtları üretir: test/fixtures/pose_recordings/.
// Gerçek insan verisi DEĞİLDİR; kayıt → oynatma zincirinin ve motor
// regresyonlarının test edilmesi içindir. Gerçek cihaz kayıtları (geliştirici
// modunda alınan .jsonl) aynı klasöre eklenebilir; footer'daki "truth"
// alanı replay testinde beklenen tekrar sayısı olarak kullanılır.
//
// Kullanım: dart run tool/coach/make_fixtures.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';
import 'package:breathe_flow/features/coach/engine/pose_recording.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';

import '../../test/coach/synthetic_pose.dart';

Iterable<PoseFrame> still(PoseFrame Function(int t) gen, int from, int dur) sync* {
  for (var t = from + 66; t <= from + dur; t += 66) {
    yield gen(t);
  }
}

void write(String name, String exercise, MovementSpec spec, List<PoseFrame> frames, int truth, {bool front = true}) {
  final lines = <String>[];
  final w = PoseRecordingWriter(
    lines.add,
    PoseRecordingHeader(
        exerciseId: exercise, specId: spec.id, provider: 'synthetic', model: 'none', platform: 'synthetic', frontCamera: front, startedAt: DateTime(2026, 12, 12)),
  );
  final a = MovementAnalyzer(spec);
  for (final f in frames) {
    w.frame(f.timestampMs, f.encode());
    a.process(f);
    a.drainEvents().forEach(w.event);
  }
  w.footer(a.summary(), truthReps: truth);
  File('test/fixtures/pose_recordings/$name.jsonl').writeAsStringSync('${lines.join('\n')}\n');
  stdout.writeln('$name: ${frames.length} kare, motor ${a.summary().reps}, gerçek $truth');
}

void main() {
  // Boyun yana eğme: Android'de iyi çalışan hareket; regresyon referansı.
  final rnd = math.Random(11);
  Iterable<PoseFrame> neckRep(int t0) sync* {
    for (final (t, v) in timeline(0, [(800, 22), (2400, 22), (800, 0), (800, -22), (2400, -22), (800, 0)], t0: t0)) {
      yield frontNeck(t, tiltDeg: v, noise: 0.004, rnd: rnd);
    }
  }

  write('synthetic_neck_side_bend', 'neck_side_bend', CoachSpecs.neckSideBend,
      [...still((t) => frontNeck(t, noise: 0.004, rnd: rnd), 0, 2500), ...neckRep(2500), ...neckRep(11000), ...neckRep(19500)], 3);

  Iterable<PoseFrame> squat(int t0) sync* {
    for (final (t, k) in timeline(178, [(1200, 100), (300, 100), (1000, 178), (400, 178)], t0: t0)) {
      yield sideBody(t, kneeInterior: k);
    }
  }

  // Squat: 3 tam tekrar + arada 1,5 sn kayıp (gerçek kayıtta sık görülen durum).
  final sq = <PoseFrame>[...still((t) => sideBody(t), 0, 3000), ...squat(3000), ...squat(6000)];
  final gap = sq.length;
  sq.addAll(squat(10500));
  write('synthetic_squat_side', 'squat', CoachSpecs.squat, sq, 3, front: false);
  stdout.writeln('(kayıp $gap. kareden sonra)');
}
