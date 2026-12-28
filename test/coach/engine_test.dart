import 'dart:math' as math;
import 'dart:typed_data';

import 'package:breathe_flow/features/coach/engine/cue_manager.dart';
import 'package:breathe_flow/features/coach/engine/geometry.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/pose_filter.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';
import 'package:breathe_flow/features/coach/engine/rep_patterns.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:flutter_test/flutter_test.dart';

import 'synthetic_pose.dart';

/// Analizörü bir kare dizisiyle çalıştırır, son çıktıyı ve konuşulan
/// mesaj anahtarlarını döndürür.
(AnalyzerOutput, List<String>) run(MovementAnalyzer a, Iterable<PoseFrame> frames) {
  late AnalyzerOutput out;
  final spoken = <String>[];
  for (final f in frames) {
    out = a.process(f);
    if (out.speak != null) spoken.add(out.speak!.key);
  }
  return (out, spoken);
}

Iterable<PoseFrame> still(PoseFrame Function(int t) gen, int fromMs, int durMs, {int fps = 15}) sync* {
  final step = 1000 ~/ fps;
  for (var t = fromMs + step; t <= fromMs + durMs; t += step) {
    yield gen(t);
  }
}

void main() {
  group('Geometri', () {
    test('eklem açısı', () {
      expect(Geo.jointAngle(const Vec2(0, 0), const Vec2(1, 0), const Vec2(2, 0)), closeTo(180, 1e-9));
      expect(Geo.jointAngle(const Vec2(0, 0), const Vec2(1, 0), const Vec2(1, 1)), closeTo(90, 1e-9));
      expect(Geo.jointAngle(const Vec2(0, 0), const Vec2(0, 0), const Vec2(1, 1)).isNaN, isTrue);
    });
    test('dikeyden sapma (y aşağı)', () {
      expect(Geo.angleFromVertical(const Vec2(0, 1), const Vec2(0, 0)), closeTo(0, 1e-9));
      expect(Geo.angleFromVertical(const Vec2(0, 1), const Vec2(1, 0)), closeTo(45, 1e-9));
      expect(Geo.signedFromVertical(const Vec2(0, 1), const Vec2(-1, 0)), closeTo(-45, 1e-9));
    });
    test('hat eğimi uç sırasından bağımsız', () {
      expect(Geo.lineTilt(const Vec2(0, 0), const Vec2(1, -1)), closeTo(45, 1e-9));
      expect(Geo.lineTilt(const Vec2(1, -1), const Vec2(0, 0)), closeTo(45, 1e-9));
    });
    test('wrap', () {
      expect(Geo.wrap(190), closeTo(-170, 1e-9));
      expect(Geo.wrap(-190), closeTo(170, 1e-9));
    });
  });

  group('PoseFrame sözleşmesi', () {
    test('encode/decode simetrik ve en-boy normalize', () {
      final f = sideBody(1234, kneeInterior: 120);
      final d = PoseFrame.decode(f.encode(imageHeight: 1280))!;
      expect(d.timestampMs, 1234);
      expect(d.aspect, closeTo(aspect, 1e-9));
      for (final l in Lm.values) {
        expect(d.p(l).x, closeTo(f.p(l).x, 1e-9));
        expect(d.p(l).y, closeTo(f.p(l).y, 1e-9));
        expect(d.vis(l), closeTo(f.vis(l), 1e-9));
      }
    });
    test('poz yoksa null; bozuk veri hata', () {
      final data = Float64List(PoseFrame.headerLength)
        ..[0] = 1
        ..[1] = 5
        ..[2] = 720
        ..[3] = 1280;
      expect(PoseFrame.decode(data), isNull);
      expect(() => PoseFrame.decode(Float64List(3)), throwsFormatException);
      expect(() => PoseFrame.decode(Float64List.fromList([2, 0, 720, 1280, 0, 1])), throwsFormatException);
      expect(() => PoseFrame.decode(Float64List.fromList([1, 0, 0, 1280, 0, 1])), throwsFormatException);
      expect(() => PoseFrame.decode(Float64List.fromList([1, 0, 720, 1280, 0, 1, 0.5])), throwsFormatException);
    });
    test('NaN görünürlük 0 sayılır', () {
      final f = frontNeck(0);
      final enc = f.encode();
      enc[PoseFrame.headerLength + 3] = double.nan;
      expect(PoseFrame.decode(enc)!.vis(Lm.nose), 0);
    });
    test('ön kamera bayrağı', () {
      final enc = frontNeck(0).encode();
      enc[4] = 0;
      expect(PoseFrame.decode(enc)!.frontCamera, isFalse);
    });
  });

  group('Filtre', () {
    test('zaman sabitli EMA basamak yanıtı', () {
      final e = ScalarEma(100);
      e.update(0, 0);
      final v = e.update(10, 100);
      expect(v, closeTo(10 * (1 - math.exp(-1)), 1e-6));
    });
    test('uzun boşluktan sonra sıfırlanır', () {
      final e = ScalarEma(100);
      e.update(0, 0);
      expect(e.update(10, 2000), 10);
    });
    test('düşük görünürlüklü nokta eski değerini korur', () {
      final pf = PoseFilter(tauMs: 50);
      pf.apply(frontNeck(0));
      final moved = frontNeck(66, tiltDeg: 30);
      final low = PoseFrame.fromPoints(66, {for (final l in Lm.values) l: moved.p(l)}, aspect: aspect, visibility: 0.1);
      final out = pf.apply(low);
      expect(out.p(Lm.leftEar).y, closeTo(frontNeck(0).p(Lm.leftEar).y, 1e-9));
    });
  });

  group('Sentetik model doğruluğu', () {
    test('sideBody diz açısını üretir', () {
      for (final k in [178.0, 150.0, 120.0, 95.0]) {
        final f = sideBody(0, kneeInterior: k);
        expect(CoachSpecs.kneeAngle(f, const MetricContext(side: BodySide.left)), closeTo(k, 0.5));
      }
    });
    test('frontNeck eğimi üretir (işaret anatomik)', () {
      expect(CoachSpecs.neckTilt(frontNeck(0, tiltDeg: 20), const MetricContext(side: BodySide.left)), closeTo(20, 0.5));
      expect(CoachSpecs.neckTilt(frontNeck(0, tiltDeg: -20), const MetricContext(side: BodySide.left)), closeTo(-20, 0.5));
      // omuz eğik olsa da göreli eğim korunur
      expect(CoachSpecs.neckTilt(frontNeck(0, tiltDeg: 15, shoulderTiltDeg: 8), const MetricContext(side: BodySide.left)), closeTo(15, 0.5));
    });
  });

  group('CyclicRepDetector', () {
    const p = CyclicPattern(metric: 'k', targetIsLower: true, rest: 160, target: 120, hysteresis: 5, minRepMs: 900);
    test('tam tekrar sayılır, kısmi sayılmaz', () {
      final d = CyclicRepDetector(p);
      final ev = <PatternEventType>[];
      for (final (t, v) in timeline(175, [(900, 100), (900, 175), (600, 135), (600, 175)])) {
        ev.addAll(d.update(v, t).map((e) => e.type));
      }
      expect(d.reps, 1);
      expect(d.partials, 1);
      expect(ev.where((e) => e == PatternEventType.repCompleted).length, 1);
    });
    test('hedef etrafında titreşim çift sayım yapmaz', () {
      final d = CyclicRepDetector(p);
      final seq = [...timeline(175, [(800, 118)]), ...[for (var i = 0; i < 20; i++) (900 + i * 66, i.isEven ? 117.0 : 124.0)], ...timeline(124, [(800, 175)], t0: 2300)];
      for (final (t, v) in seq) {
        d.update(v, t);
      }
      expect(d.reps, 1);
    });
    test('çok hızlı (titreşim) hareket sayılmaz', () {
      final d = CyclicRepDetector(p);
      for (final (t, v) in timeline(175, [(200, 110), (200, 175)])) {
        d.update(v, t);
      }
      expect(d.reps, 0);
    });
    test('NaN değerler yok sayılır', () {
      final d = CyclicRepDetector(p);
      expect(d.update(double.nan, 0), isEmpty);
      expect(d.phase, 'rest');
    });
    test('countOnTarget: hedefte sayılır (sandalyeden kalkma)', () {
      final d = CyclicRepDetector(const CyclicPattern(metric: 'k', targetIsLower: false, rest: 120, target: 160, countOnTarget: true, minRepMs: 800));
      for (final (t, v) in timeline(95, [(1000, 172), (1000, 95), (1000, 172)])) {
        d.update(v, t);
      }
      expect(d.reps, 2);
    });
  });

  group('AlternatingHoldDetector', () {
    const p = AlternatingHoldPattern(metric: 'tilt', neutralBand: 7, enter: 15, exit: 11, holdMs: 2000);
    test('sol tut + sağ tut = 1 tekrar, taraf zirveleri kaydedilir', () {
      final d = AlternatingHoldDetector(p);
      final seq = timeline(0, [(800, 22), (2300, 22), (800, 0), (800, -18), (2300, -18), (800, 0)]);
      RepRecord? rep;
      for (final (t, v) in seq) {
        for (final e in d.update(v, t)) {
          if (e.type == PatternEventType.repCompleted) rep = e.rep;
        }
      }
      expect(d.reps, 1);
      expect(rep!.leftPeak, closeTo(22, 0.01));
      expect(rep.rightPeak, closeTo(18, 0.01));
    });
    test('tutma süresi dolmadan bırakmak sayılmaz', () {
      final d = AlternatingHoldDetector(p);
      for (final (t, v) in timeline(0, [(600, 20), (1000, 20), (600, 0), (600, -20), (1000, -20), (600, 0)])) {
        d.update(v, t);
      }
      expect(d.reps, 0);
    });
    test('aynı tarafa iki kez gitmek tekrar saymaz', () {
      final d = AlternatingHoldDetector(p);
      for (final (t, v) in timeline(0, [(600, 20), (2200, 20), (600, 0), (600, 20), (2200, 20), (600, 0)])) {
        d.update(v, t);
      }
      expect(d.reps, 0);
      expect(d.doneSides, {'left'});
    });
  });

  group('CueManager', () {
    test('aynı uyarı bekleme süresinde tekrar söylenmez', () {
      final c = CueManager(minGapMs: 1000, sameKeyCooldownMs: 5000);
      const cue = Cue('chestUp', CueKind.form, priority: 3);
      expect(c.offer([cue], 0)?.key, 'chestUp');
      expect(c.offer([cue], 2000), isNull);
      expect(c.offer([cue], 6000)?.key, 'chestUp');
    });
    test('öncelik sırası', () {
      final c = CueManager();
      final s = c.offer([const Cue('rep', CueKind.rep, priority: 1, args: ['3']), const Cue('chestUp', CueKind.form, priority: 3)], 0);
      expect(s?.key, 'chestUp');
    });
    test('tekrar sayısı kısa aralıklarla söylenebilir', () {
      final c = CueManager();
      expect(c.offer([const Cue('rep', CueKind.rep)], 0), isNotNull);
      expect(c.offer([const Cue('rep', CueKind.rep)], 1500), isNotNull);
    });
    test('düşük güvenli ipucu sesli söylenmez ama gösterilir', () {
      final c = CueManager();
      expect(c.offer([const Cue('heelsDown', CueKind.form, speak: false)], 0), isNull);
      expect(c.visibleAt(100)?.key, 'heelsDown');
    });
  });

  group('Squat analizörü (uçtan uca, sentetik)', () {
    Iterable<PoseFrame> squatReps(int n, {double depth = 100, double extraTrunk = 0, int t0 = 0, int downMs = 1200, int upMs = 1000}) sync* {
      var t = t0;
      for (var i = 0; i < n; i++) {
        for (final (tt, k) in timeline(178, [(downMs, depth), (300, depth), (upMs, 178), (400, 178)], t0: t)) {
          yield sideBody(tt, kneeInterior: k, extraTrunk: k < 140 ? extraTrunk : 0);
          t = tt;
        }
      }
    }

    test('konumlandırma → kalibrasyon → aktif → 3 tekrar', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      var (out, _) = run(a, still((t) => sideBody(t), 0, 3000));
      expect(out.state, CoachState.active);
      expect(a.baseline['knee'], closeTo(178, 1));
      (out, _) = run(a, squatReps(3, t0: 3000));
      expect(out.reps, 3);
      final s = a.summary();
      expect(s.reps, 3);
      expect(s.romValues.length, 3);
      for (final r in s.romValues) {
        expect(r, closeTo(80, 3), reason: 'diz fleksiyonu ≈ 180-100');
      }
      expect(s.trackingCoverage, greaterThan(0.95));
      expect(s.faultCounts, isEmpty);
    });

    test('yetersiz derinlik tekrar sayılmaz, kısmi deneme olarak kaydedilir', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      run(a, still((t) => sideBody(t), 0, 3000));
      final (out, spoken) = run(a, squatReps(2, depth: 138, t0: 3000));
      expect(out.reps, 0);
      expect(out.partials, 2);
      expect(spoken, contains('partial'));
    });

    test('aşırı öne eğilme form uyarısı üretir', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      run(a, still((t) => sideBody(t), 0, 3000));
      final (_, spoken) = run(a, squatReps(2, extraTrunk: 35, t0: 3000));
      expect(spoken, contains('chestUp'));
      expect(a.summary().faultCounts['chestUp'], 2);
    });

    test('gövde-tibia paralel squat uyarı üretmez', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      run(a, still((t) => sideBody(t), 0, 3000));
      final (_, spoken) = run(a, squatReps(2, extraTrunk: 5, t0: 3000));
      expect(spoken, isNot(contains('chestUp')));
    });

    test('önden duran kişi için açı uyarısı (yan dönmesi istenir)', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      // önden: omuzlar geniş
      PoseFrame front(int t) {
        final b = sideBody(t);
        return PoseFrame.fromPoints(t, {
          for (final l in Lm.values) l: b.p(l),
          Lm.leftShoulder: Vec2(b.p(Lm.leftShoulder).x + 0.10, b.p(Lm.leftShoulder).y),
          Lm.rightShoulder: Vec2(b.p(Lm.leftShoulder).x - 0.10, b.p(Lm.leftShoulder).y),
        }, aspect: aspect);
      }

      final (out, _) = run(a, still(front, 0, 1500));
      expect(out.state, CoachState.positioning);
      expect(out.issue, PositionIssue.wrongView);
    });

    test('algılama kaybı → lost, geri gelince devam; kayıp süre kapsama oranını düşürür', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      run(a, still((t) => sideBody(t), 0, 3000));
      run(a, squatReps(1, t0: 3000));
      AnalyzerOutput? o;
      for (var t = 6100; t <= 7500; t += 66) {
        o = a.process(sideBody(t, vis: 0.1));
      }
      expect(o!.state, CoachState.lost);
      final (out, _) = run(a, squatReps(1, t0: 7500));
      expect(out.state, CoachState.active);
      expect(out.reps, 2);
      expect(a.summary().trackingCoverage, lessThan(0.85));
    });

    test('kalibrasyon sırasında hareket edilirse kalibrasyon yeniden başlar', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      final frames = [
        ...still((t) => sideBody(t), 0, 1000),
        ...[for (final (t, k) in timeline(178, [(500, 150), (500, 178)], t0: 1000)) sideBody(t, kneeInterior: k)],
      ];
      final (out, _) = run(a, frames);
      expect(out.state, isNot(CoachState.active));
    });

    test('başlangıç pozisyonu dışında kalibrasyon başlamaz', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      final (out, _) = run(a, still((t) => sideBody(t, kneeInterior: 120), 0, 3000));
      expect(out.state, CoachState.positioning);
      expect(out.issue, PositionIssue.notInStartPosition);
    });

    test('çok yakın / çok uzak', () {
      PoseFrame scaled(int t, double k) {
        final b = sideBody(t);
        return PoseFrame.fromPoints(t, {for (final l in Lm.values) l: Vec2(0.375 + (b.p(l).x - 0.375) * k, 0.5 + (b.p(l).y - 0.5) * k)}, aspect: aspect);
      }

      final far = MovementAnalyzer(CoachSpecs.squat);
      expect(run(far, still((t) => scaled(t, 0.35), 0, 500)).$1.issue, PositionIssue.tooFar);
      final near = MovementAnalyzer(CoachSpecs.squat);
      expect(run(near, still((t) => scaled(t, 1.35), 0, 500)).$1.issue, anyOf(PositionIssue.tooClose, PositionIssue.notVisible));
    });

    test('duraklatma tekrar saymayı durdurur', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      run(a, still((t) => sideBody(t), 0, 3000));
      a.pause();
      run(a, squatReps(2, t0: 3000));
      expect(a.summary().reps, 0);
      a.resume();
      final (out, _) = run(a, squatReps(1, t0: 9000));
      expect(out.reps, 1);
    });
  });

  group('Boyun yana eğme analizörü (sentetik)', () {
    Iterable<PoseFrame> neckRep(int t0, {double peak = 22, double shoulderHike = 0, double turn = 0}) sync* {
      for (final (t, v) in timeline(0, [(800, peak), (2400, peak), (800, 0), (800, -peak), (2400, -peak), (800, 0)], t0: t0)) {
        final hike = v.abs() > 10 ? shoulderHike * v.sign : 0.0;
        yield frontNeck(t, tiltDeg: v, shoulderTiltDeg: hike, turn: v.abs() > 10 ? turn : 0);
      }
    }

    test('kalibrasyon ve iki taraflı tekrar', () {
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      var (out, _) = run(a, still((t) => frontNeck(t), 0, 2500));
      expect(out.state, CoachState.active);
      (out, _) = run(a, neckRep(2500));
      (out, _) = run(a, neckRep(11000));
      expect(out.reps, 2);
      final s = a.summary();
      expect(s.leftPeakMean, closeTo(22, 1.5));
      expect(s.rightPeakMean, closeTo(22, 1.5));
      expect(s.faultCounts, isEmpty);
    });

    test('gerçekçi landmark titremesinde hareketsiz kullanıcı kalibre olur', () {
      // Cihaz testi 2026-12-06: kare kare hız toplamı titremeyi hareket sanıyordu.
      final rnd = math.Random(7);
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      final (out, _) = run(a, still((t) => frontNeck(t, noise: 0.012, rnd: rnd), 0, 3500));
      expect(out.state, CoachState.active);
    });

    test('başlangıçta baş eğikse düz tutması istenir', () {
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      final (out, _) = run(a, still((t) => frontNeck(t, tiltDeg: 18), 0, 2500));
      expect(out.state, CoachState.positioning);
      expect(out.issue, PositionIssue.notInStartPosition);
    });

    test('kişinin doğal baş eğikliği kalibrasyonla sıfırlanır', () {
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      run(a, still((t) => frontNeck(t, tiltDeg: 6), 0, 2500));
      expect(a.baseline['tilt'], closeTo(6, 1));
      // 6° doğal eğiklik + 16° = 22° mutlak: sola 16° (enter 15) sayılmalı
      final frames = [
        for (final (t, v) in timeline(6, [(800, 22), (2400, 22), (800, 6), (800, -10), (2400, -10), (800, 6)], t0: 2500)) frontNeck(t, tiltDeg: v),
      ];
      final (out, _) = run(a, frames);
      expect(out.reps, 1);
    });

    test('omuz kaldırma kompansasyonu yakalanır', () {
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      run(a, still((t) => frontNeck(t), 0, 2500));
      final (_, spoken) = run(a, neckRep(2500, shoulderHike: 10));
      // Sağ ve sol için iki kural, tek uyarı: tekrar başına bir kez söylenir ve sayılır.
      expect(spoken.where((k) => k == 'shoulderHike'), hasLength(1));
      expect(a.summary().faultCounts, {'shoulderHike': 1});
    });

    test('yana eğmek yerine dönme yakalanır', () {
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      run(a, still((t) => frontNeck(t), 0, 2500));
      final (_, spoken) = run(a, neckRep(2500, turn: 0.45));
      // Sağ ve sol için iki kural, tek uyarı: tekrar başına bir kez söylenir ve sayılır.
      expect(spoken.where((k) => k == 'noTurn'), hasLength(1));
      expect(a.summary().faultCounts, {'noTurn': 1});
    });

    test('gürültülü veride tekrar sayısı kararlı', () {
      final rnd = math.Random(7);
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      run(a, still((t) => frontNeck(t, noise: 0.002, rnd: rnd), 0, 2500));
      final frames = [
        for (final f in neckRep(2500)) frontNeck(f.timestampMs, tiltDeg: CoachSpecs.neckTilt(f, const MetricContext(side: BodySide.left)), noise: 0.002, rnd: rnd),
      ];
      final (out, _) = run(a, frames);
      expect(out.reps, 1);
    });

    test('poz kaybolursa searching durumu ve görünmüyor uyarısı', () {
      final a = MovementAnalyzer(CoachSpecs.neckSideBend);
      final o = a.processMissing(100);
      expect(o.state, CoachState.searching);
      expect(o.speak?.key, 'issue.notVisible');
    });
  });

  group('Sandalyeden kalkma analizörü (sentetik)', () {
    test('oturarak kalibrasyon, kalkışlar sayılır, yarım kalkış sayılmaz', () {
      final a = MovementAnalyzer(CoachSpecs.sitToStand);
      var (out, _) = run(a, still((t) => sideBody(t, kneeInterior: 95), 0, 2500));
      expect(out.state, CoachState.active);
      final frames = [
        for (final (t, k) in timeline(95, [(1100, 174), (400, 174), (1200, 95), (500, 95), (1100, 174), (400, 174), (1200, 95), (500, 95), (900, 145), (900, 95)], t0: 2500))
          sideBody(t, kneeInterior: k),
      ];
      (out, _) = run(a, frames);
      expect(out.reps, 2);
    });
  });

  group('Spec bütünlüğü', () {
    test('her spec için metrik ve kurallar tutarlı', () {
      for (final s in CoachSpecs.all.values) {
        expect(s.metrics.containsKey(s.pattern.metric), isTrue, reason: s.id);
        for (final f in s.faults) {
          expect(s.metrics.containsKey(f.metric), isTrue, reason: '${s.id}.${f.id}');
        }
        for (final c in s.calibrationMetrics) {
          expect(s.metrics.containsKey(c), isTrue, reason: '${s.id} calib $c');
        }
        if (s.romMetric != null) expect(s.metrics.containsKey(s.romMetric), isTrue);
      }
    });
    test('analizör anahtarları', () {
      expect(CoachSpecs.byAnalyzerKey('neckmovement')?.id, 'neck_side_bend');
      expect(CoachSpecs.byAnalyzerKey('squat')?.id, 'squat');
      expect(CoachSpecs.byAnalyzerKey('unknown'), isNull);
    });
  });
}
