import 'dart:typed_data';

import 'package:breathe_flow/features/coach/application/coach_speech.dart';
import 'package:breathe_flow/features/coach/engine/cue_manager.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';
import 'package:breathe_flow/features/coach/engine/pose_guard.dart';
import 'package:breathe_flow/features/coach/engine/pose_recording.dart';
import 'package:breathe_flow/features/coach/engine/rep_patterns.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:flutter_test/flutter_test.dart';

import 'synthetic_pose.dart';

/// Önden duran tam vücut (kollar yanda). [lx] kişinin yatay kayması,
/// [wristDx] sol bileğin yana açılması.
PoseFrame frontBody(int t, {double lx = 0, double wristDx = 0, double scale = 1, bool swapped = false}) {
  Vec2 p(double x, double y) => Vec2(0.375 + (x - 0.375) * scale + lx, 0.5 + (y - 0.5) * scale);
  final pts = <Lm, Vec2>{
    Lm.nose: p(0.375, 0.12),
    Lm.leftEar: p(0.40, 0.11),
    Lm.rightEar: p(0.35, 0.11),
    Lm.leftShoulder: p(0.46, 0.25),
    Lm.rightShoulder: p(0.29, 0.25),
    Lm.leftElbow: p(0.48, 0.40),
    Lm.rightElbow: p(0.27, 0.40),
    Lm.leftWrist: p(0.49 + wristDx, 0.53),
    Lm.rightWrist: p(0.26, 0.53),
    Lm.leftHip: p(0.42, 0.55),
    Lm.rightHip: p(0.33, 0.55),
    Lm.leftKnee: p(0.42, 0.72),
    Lm.rightKnee: p(0.33, 0.72),
    Lm.leftAnkle: p(0.42, 0.90),
    Lm.rightAnkle: p(0.33, 0.90),
  };
  final f = PoseFrame.fromPoints(t, pts, aspect: aspect);
  return swapped ? f.swappedSides() : f;
}

PoseFrame moved(PoseFrame f, Lm l, Vec2 to) {
  final xy = Float64List.fromList(f.rawXY);
  xy[l.index * 2] = to.x;
  xy[l.index * 2 + 1] = to.y;
  return f.copyWith(xy: xy);
}

(AnalyzerOutput, List<AnalysisEvent>) runA(MovementAnalyzer a, Iterable<PoseFrame> frames) {
  late AnalyzerOutput out;
  final ev = <AnalysisEvent>[];
  for (final f in frames) {
    out = a.process(f);
    ev.addAll(a.drainEvents());
  }
  return (out, ev);
}

Iterable<PoseFrame> stillFrames(PoseFrame Function(int t) gen, int from, int dur, {int fps = 15}) sync* {
  final step = 1000 ~/ fps;
  for (var t = from + step; t <= from + dur; t += step) {
    yield gen(t);
  }
}

Iterable<PoseFrame> squat(int t0, {int downMs = 1200, int holdMs = 300, int upMs = 1000, double depth = 100, double Function(int t)? dx}) sync* {
  for (final (t, k) in timeline(178, [(downMs, depth), (holdMs, depth), (upMs, 178), (400, 178)], t0: t0)) {
    final f = sideBody(t, kneeInterior: k);
    if (dx == null) {
      yield f;
    } else {
      final xy = Float64List.fromList(f.rawXY);
      for (var i = 0; i < xy.length; i += 2) {
        xy[i] += dx(t);
      }
      yield f.copyWith(xy: xy);
    }
  }
}

void main() {
  group('PoseGuard', () {
    test('tek karelik sıçrama tutulur, gerçek hızlı kol hareketi tutulmaz', () {
      final g = PoseGuard();
      g.apply(frontBody(0), frontView: true);
      // tek karede bilek vücudun öbür yanına (≈1,3 gövde) sıçrar: 33 ms'de olanaksız hız
      final spike = moved(frontBody(33), Lm.leftWrist, const Vec2(0.10, 0.53));
      final r = g.apply(spike, frontView: true);
      expect(r.heldPoints, 1);
      expect(r.frame.p(Lm.leftWrist).x, closeTo(0.49, 1e-6));

      // hızlı ama gerçek yumruk: kare başına 0.15 birim / 33 ms (≈ 15 gövde/sn ≈ 7,5 m/sn) → tutulmaz
      final g2 = PoseGuard();
      for (var i = 0; i <= 3; i++) {
        final r2 = g2.apply(frontBody(i * 33, wristDx: -0.2 + i * 0.15), frontView: true);
        expect(r2.heldPoints, 0, reason: 'kare $i');
        expect(r2.frame.p(Lm.leftWrist).x, closeTo(0.29 + i * 0.15, 1e-6));
      }
    });

    test('sürüp giden sıçrama en fazla 2 kare tutulur, sonra kabul edilir', () {
      final g = PoseGuard();
      g.apply(frontBody(0), frontView: true);
      final held = <int>[];
      for (var i = 1; i <= 4; i++) {
        held.add(g.apply(moved(frontBody(i * 33), Lm.leftWrist, const Vec2(0.10, 0.53)), frontView: true).heldPoints);
      }
      expect(held, [1, 1, 0, 0]);
    });

    test('önden çekimde sağ-sol etiket karışması kalibrasyon yönüne göre düzeltilir', () {
      final g = PoseGuard();
      for (var t = 0; t < 600; t += 66) {
        g.observeCalibration(frontBody(t), frontView: true);
      }
      g.lockCalibration();
      final r = g.apply(frontBody(700, swapped: true), frontView: true);
      expect(r.swapped, isTrue);
      expect(r.frame.p(Lm.leftShoulder).x, greaterThan(r.frame.p(Lm.rightShoulder).x));
      expect(g.apply(frontBody(766), frontView: true).swapped, isFalse);
    });

    test('kalibrasyondakinden çok uzun uzuv: uç nokta o karede görünmez sayılır', () {
      final g = PoseGuard();
      for (var t = 0; t < 600; t += 66) {
        g.observeCalibration(frontBody(t), frontView: true);
      }
      g.lockCalibration();
      g.apply(frontBody(600), frontView: true);
      // ön kol iki katına uzamış (bilek yanlış yerde, ama yavaş kaymış gibi)
      var f = frontBody(1200);
      f = moved(f, Lm.leftWrist, const Vec2(0.50, 0.68));
      final r = g.apply(f, frontView: true);
      expect(r.inconsistent, contains(Lm.leftWrist));
      expect(r.frame.vis(Lm.leftWrist), 0);
    });

    test('bütün vücudun tek karede kayması ya da ölçek değişimi kişi değişimi şüphesidir', () {
      final g = PoseGuard();
      g.apply(frontBody(0), frontView: true);
      expect(g.apply(frontBody(66), frontView: true).personSuspect, isFalse);
      expect(g.apply(frontBody(132, lx: 0.3), frontView: true).personSuspect, isTrue);
      final g2 = PoseGuard();
      g2.apply(frontBody(0), frontView: true);
      expect(g2.apply(frontBody(66, scale: 0.55), frontView: true).personSuspect, isTrue);
    });

    test('yavaş yürüyerek yer değiştirme kişi değişimi sayılmaz', () {
      final g = PoseGuard();
      var suspect = false;
      for (var i = 0; i < 30; i++) {
        suspect |= g.apply(frontBody(i * 66, lx: i * 0.01), frontView: true).personSuspect;
      }
      expect(suspect, isFalse);
    });
  });

  group('MovementAnalyzer güvenilirlik', () {
    MovementAnalyzer calibrated({int? prescribedRepMs}) {
      final a = MovementAnalyzer(CoachSpecs.squat, prescribedRepMs: prescribedRepMs);
      final (out, _) = runA(a, stillFrames((t) => sideBody(t), 0, 3000));
      expect(out.state, CoachState.active);
      return a;
    }

    test('yavaş tekrar sessizce atılmaz: neden olay olarak bildirilir ve görünür ipucu verilir', () {
      final a = calibrated();
      final (out, ev) = runA(a, squat(3000, downMs: 30000, holdMs: 8000, upMs: 10000));
      expect(out.reps, 0);
      final rej = ev.where((e) => e.type == 'repRejected').toList();
      expect(rej, hasLength(1));
      expect(rej.single.data['reason'], RepReject.tooSlow);
      expect(a.summary().rejectedReps, {RepReject.tooSlow: 1});
    });

    test('reçetedeki yavaş tempo (20 sn/tekrar) izin verilen süreyi uzatır', () {
      final a = calibrated(prescribedRepMs: 20000);
      final (out, _) = runA(a, squat(3000, downMs: 30000, holdMs: 8000, upMs: 10000));
      expect(out.reps, 1, reason: '≈ 48 sn < 3 × 20 sn');
    });

    test('normal tempo eskisi gibi sayılır', () {
      final a = calibrated();
      var t = 3000;
      for (var i = 0; i < 3; i++) {
        runA(a, squat(t));
        t += 3000;
      }
      expect(a.summary().reps, 3);
      expect(a.summary().rejectedReps, isEmpty);
    });

    test('tekrar ortasında uzun takip kaybı: yarım tekrar bırakılır, kayıp sonrası yukarı çıkış sayılmaz', () {
      final a = calibrated();
      // aşağı in
      runA(a, squat(3000, downMs: 1200, holdMs: 0, upMs: 0).take(18));
      // 1.5 sn kimse yok
      for (var t = 4300; t < 5800; t += 66) {
        a.processMissing(t);
      }
      final ev = a.drainEvents();
      expect(ev.map((e) => e.type), contains('repDiscarded'));
      // dönüş: ayağa kalk
      final (out, _) = runA(a, stillFrames((t) => sideBody(t), 5800, 1500));
      expect(out.reps, 0);
    });

    test('kısa takip kaybı (≈ 400 ms) tekrarı bozmaz', () {
      final a = calibrated();
      final frames = squat(3000).toList();
      for (final f in frames) {
        if (f.timestampMs > 4000 && f.timestampMs < 4400) {
          a.processMissing(f.timestampMs);
        } else {
          a.process(f);
        }
      }
      expect(a.summary().reps, 1);
    });

    test('tekrar sırasında yerinden ayrılmak tekrar saydırmaz', () {
      // Sentetik kişi kadrajda kalsın diye eşik küçük; mekanizma aynı (varsayılan 1,2 gövde).
      final a = MovementAnalyzer(CoachSpecs.squat, bodyMoveTorso: 0.4);
      runA(a, stillFrames((t) => sideBody(t), 0, 3000));
      final (out, ev) = runA(a, squat(3000, dx: (t) => (t - 3000) / 2900 * 0.2));
      expect(out.reps, 0);
      expect(ev.where((e) => e.type == 'repRejected').map((e) => e.data['reason']), contains(RepReject.bodyMoved));
    });

    test('yeniden kalibrasyon sayılmış tekrarları korur', () {
      final a = calibrated();
      runA(a, squat(3000));
      expect(a.summary().reps, 1);
      a.recalibrate(6000);
      final (out, _) = runA(a, stillFrames((t) => sideBody(t), 6000, 3000));
      expect(out.state, CoachState.active);
      expect(out.reps, 1);
      runA(a, squat(9000));
      expect(a.summary().reps, 2);
    });

    test('metrik kendi noktaları görünmezse ayrı olarak NaN olur (diğerleri etkilenmez)', () {
      final a = calibrated();
      late AnalyzerOutput out;
      for (var t = 3100; t < 4000; t += 66) {
        final f = sideBody(t);
        final v = Float64List.fromList(f.rawV)..[Lm.leftHeel.index] = 0.1;
        out = a.process(f.copyWith(v: v));
      }
      // heelRise (topuk kalkışı) topuğu okur → görünmezse ölçülmez.
      // (heelY bilerek minVisibility 0: yalnız kalibrasyon referansı.)
      expect(out.metrics['heelRise']!.isNaN, isTrue);
      expect(out.metrics['knee']!.isNaN, isFalse);
    });

    test('hata ayıklama çıktısı yalnız açıkken üretilir', () {
      final a = calibrated();
      expect(a.process(sideBody(3100)).debug, isNull);
      a.debug = true;
      final d = a.process(sideBody(3166)).debug!;
      expect(d.sideLocked, isTrue);
      expect(d.baseline['knee'], closeTo(178, 1));
      expect(d.metricVisibility, isNotEmpty);
    });
  });

  group('Landmark kaydı', () {
    test('kayıt → okuma → kamerasız oynatma aynı tekrar sayısını verir', () {
      final lines = <String>[];
      final header = PoseRecordingHeader(
          exerciseId: 'squat', specId: CoachSpecs.squat.id, provider: 'mlkit', model: 'base', platform: 'test', frontCamera: false, startedAt: DateTime(2026, 12, 12));
      final w = PoseRecordingWriter(lines.add, header);
      final a = MovementAnalyzer(CoachSpecs.squat);
      final frames = [...stillFrames((t) => sideBody(t), 0, 3000), ...squat(3000), ...squat(6000)];
      for (final f in frames) {
        w.frame(f.timestampMs, f.encode());
        a.process(f);
        for (final e in a.drainEvents()) {
          w.event(e);
        }
      }
      w.footer(a.summary(), truthReps: 2);
      final text = lines.join('\n');
      expect(text, isNot(contains('uid')));
      expect(text, isNot(contains('email')));

      final rec = PoseRecording.parse(text);
      expect(rec.header.engineVersion, coachEngineVersion);
      expect(rec.frames, hasLength(frames.length));
      expect(rec.recordedReps, 2);
      expect(rec.truthReps, 2);
      final now = replayRecording(rec, CoachSpecs.squat);
      expect(now.reps, 2);
      final cmp = ReplayComparison.of(rec, now);
      expect(cmp.replayFalsePositives, 0);
      expect(cmp.replayFalseNegatives, 0);
    });

    test('bilinmeyen biçim ve yeni sürüm reddedilir', () {
      expect(() => PoseRecording.parse('{"k":"header","format":"x"}'), throwsFormatException);
      expect(() => PoseRecording.parse('{"k":"header","format":"evenly-pose-rec","v":99}'), throwsFormatException);
    });
  });

  group('CoachSpeech', () {
    test('tekrar sayısı form uyarısını kesmez; uyarı bitince söylenir', () {
      final said = <(String, bool)>[];
      final s = CoachSpeech((t, {required interrupt}) => said.add((t, interrupt)));
      s.speak(const Cue('chestUp', CueKind.form, priority: 3), 'Göğsünü kaldır', 0);
      s.speak(const Cue('rep', CueKind.rep), '3', 300);
      expect(said.map((e) => e.$1), ['Göğsünü kaldır']);
      s.pump(500);
      expect(said, hasLength(1));
      s.pump(s.estimateMs('Göğsünü kaldır') + 10);
      expect(said.last, ('3', false));
    });

    test('bekleyen eski sayı atlanır; form uyarısı sayıyı keser', () {
      final said = <(String, bool)>[];
      final s = CoachSpeech((t, {required interrupt}) => said.add((t, interrupt)), repStaleMs: 1000);
      s.speak(const Cue('x', CueKind.form, priority: 3), 'çok uzun bir form uyarısı metni burada', 0);
      s.speak(const Cue('rep', CueKind.rep), '4', 100);
      s.pump(5000);
      expect(said.map((e) => e.$1), isNot(contains('4')));
      s.speak(const Cue('rep', CueKind.rep), '5', 6000);
      s.speak(const Cue('x', CueKind.form, priority: 3), 'uyarı', 6100);
      expect(said.last, ('uyarı', true));
    });

    test('daha önemli uyarı söylenirken daha az önemlisi onu kesmez', () {
      final said = <String>[];
      final s = CoachSpeech((t, {required interrupt}) => said.add(t));
      s.speak(const Cue('safety', CueKind.safety, priority: 4), 'güvenlik uyarısı', 0);
      s.speak(const Cue('form', CueKind.form, priority: 2), 'form', 200);
      expect(said, ['güvenlik uyarısı']);
    });
  });
}
