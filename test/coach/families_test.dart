import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';
import 'package:breathe_flow/features/coach/engine/rep_patterns.dart';
import 'package:breathe_flow/features/coach/engine/specs/families.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:flutter_test/flutter_test.dart';

String patternMetric(RepPattern p) => switch (p) {
      CyclicPattern(:final metric) => metric,
      AlternatingHoldPattern(:final metric) => metric,
      HoldPattern(:final metric) => metric,
      AlternatingCyclicPattern(:final metric) => metric,
      ActivityPattern(:final metric) => metric,
      _ => throw StateError('bilinmeyen desen ${p.runtimeType}'),
    };

/// Tüm noktaları içeren, ayakta duran kaba bir iskelet (yalnızca metriklerin
/// çökmeden çalıştığını görmek için).
PoseFrame fullBody(int t, {double dx = 0}) {
  final pts = <Lm, Vec2>{};
  for (final l in Lm.values) {
    final i = l.index;
    final left = l.name.startsWith('left');
    final y = 0.1 + (i / Lm.values.length) * 0.8;
    pts[l] = Vec2(0.375 + (left ? 0.08 : -0.08) + dx, y);
  }
  return PoseFrame.fromPoints(t, pts);
}

void main() {
  final exercises = (jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();

  group('Kapsam', () {
    test('nefes dışındaki her egzersizin kamera eşlemesi ve koç tanımı var', () {
      final missing = <String>[];
      for (final e in exercises) {
        if (e['category'] == 'breathing') {
          expect(e['camera'], isNull, reason: '${e['id']} nefes hareketi kameralı olmamalı');
          continue;
        }
        final cam = e['camera'] as Map?;
        // Kamera desteği bilinçli olarak yok (V2 ile eklenen hareketler; kamera
        // doğrulama çalışması ayrı yürür).
        if (cam?['status'] == 'none') continue;
        final key = cam?['analyzer'] as String?;
        if (cam == null || cam['status'] != 'beta' || !(cam['platforms'] as List).contains('android') || CoachSpecs.byAnalyzerKey(key) == null) {
          missing.add(e['id'] as String);
        }
      }
      expect(missing, isEmpty);
    });

    test('her tanım tutarlı: desen, hata, kalibrasyon ve açıklık metrikleri tanımlı', () {
      for (final s in CoachSpecs.all.values) {
        final ids = s.metrics.keys.toSet();
        expect(ids, contains(patternMetric(s.pattern)), reason: '${s.id} desen metriği');
        for (final f in s.faults) {
          expect(ids, contains(f.metric), reason: '${s.id} hata ${f.id}');
        }
        for (final c in s.calibrationMetrics) {
          expect(ids, contains(c), reason: '${s.id} kalibrasyon $c');
        }
        if (s.romMetric != null) expect(ids, contains(s.romMetric), reason: '${s.id} açıklık');
        expect(s.required, isNotEmpty, reason: '${s.id} gerekli noktalar');
        expect(s.requiredFor(BodySide.left), isNotEmpty);
      }
    });

    test('her metrik tam iskelette çökmeden çalışır', () {
      final f = fullBody(100);
      for (final s in CoachSpecs.all.values) {
        for (final side in BodySide.values) {
          final ctx = MetricContext(side: side);
          for (final m in s.metrics.values) {
            expect(() => m.fn(f, ctx), returnsNormally, reason: '${s.id}.${m.id}');
          }
        }
      }
    });

    test('kademe: form/sayım/tutuş/izleme', () {
      final tiers = {for (final s in CoachFamilies.byExercise.values) s.id: tierOf(s)};
      expect(tiers.values.toSet(), containsAll([CoachTier.form, CoachTier.count, CoachTier.hold]));
    });
  });

  group('Yeni dedektörler', () {
    test('HoldDetector bantta süreyi sayar, kısa çıkışı affeder, uzun çıkışta düşer', () {
      final d = HoldDetector(const HoldPattern(metric: 'm', min: 0, max: 10, graceMs: 700));
      final events = <PatternEventType>[];
      var t = 0;
      void feed(double v, int ms) {
        for (var i = 0; i < ms ~/ 100; i++) {
          t += 100;
          events.addAll(d.update(v, t).map((e) => e.type));
        }
      }

      feed(5, 2000);
      expect(d.phase, 'holding');
      expect(d.heldMs, inInclusiveRange(1800, 2000));
      feed(50, 400); // kısa titreşim
      expect(d.phase, 'holding');
      feed(5, 1000);
      expect(events.where((e) => e == PatternEventType.holdLost), isEmpty);
      feed(50, 1500);
      expect(d.phase, 'out');
      expect(events, contains(PatternEventType.holdLost));
      final held = d.heldMs;
      feed(50, 1000);
      expect(d.heldMs, held, reason: 'dışarıdayken süre işlemez');
    });

    test('AlternatingCyclicDetector sağ ve sol tekrarları ayrı sayar', () {
      final d = AlternatingCyclicDetector(const AlternatingCyclicPattern(metric: 'm', rest: 0.05, target: 0.2));
      var t = 0;
      void go(double v) {
        for (var i = 0; i < 5; i++) {
          t += 80;
          d.update(v, t);
        }
      }

      for (var i = 0; i < 3; i++) {
        go(0.3);
        go(0);
        go(-0.3);
        go(0);
      }
      expect(d.leftReps, 3);
      expect(d.rightReps, 3);
      expect(d.reps, 6);
    });

    test('AlternatingCyclicDetector çok hızlı dokunuşu saymaz', () {
      final d = AlternatingCyclicDetector(const AlternatingCyclicPattern(metric: 'm', rest: 0.05, target: 0.2, minRepMs: 250));
      d.update(0.3, 100);
      d.update(0, 150);
      expect(d.reps, 0);
    });

    test('ActivityDetector hareketi izler, durunca bir kez uyarır', () {
      final d = ActivityDetector(const ActivityPattern(metric: 'm', minSpeed: 0.15, idleMs: 2500));
      var t = 0;
      final events = <PatternEventType>[];
      for (var i = 0; i < 40; i++) {
        t += 66;
        events.addAll(d.update(i.isEven ? 0.0 : 0.1, t).map((e) => e.type));
      }
      expect(d.phase, 'moving');
      expect(d.movingMs, greaterThan(1500));
      for (var i = 0; i < 100; i++) {
        t += 66;
        events.addAll(d.update(0.05, t).map((e) => e.type));
      }
      expect(d.phase, 'still');
      expect(events.where((e) => e == PatternEventType.idle).length, 1);
    });
  });
}
