import 'dart:async';
import 'dart:typed_data';

import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:breathe_flow/features/coach/application/live_coach_controller.dart';
import 'package:breathe_flow/features/coach/engine/cue_manager.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/platform/pose_stream.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'synthetic_pose.dart';

class FakeSource implements PoseSource {
  final ctrl = StreamController<PoseStreamEvent>.broadcast();
  int starts = 0, stops = 0;
  bool fail = false;
  PoseModel? lastModel;
  @override
  Stream<PoseStreamEvent> get events => ctrl.stream;
  @override
  Future<PoseStreamStart> start({bool front = true, PoseModel model = PoseModel.mlkitBase}) async {
    if (fail) throw PlatformException(code: 'CAMERA_START');
    starts++;
    lastModel = model;
    return PoseStreamStart(7, front);
  }

  @override
  Future<void> stop() async => stops++;
}

/// Kotlin EvenlyPoseCamera.pack ile aynı düzende ham dizi üretir.
Float64List nativeArray({required int t, required List<double> xyzv, int w = 480, int h = 640, bool front = true, bool found = true}) {
  final out = Float64List(found ? 6 + 33 * 4 : 6);
  out[0] = 1;
  out[1] = t.toDouble();
  out[2] = w.toDouble();
  out[3] = h.toDouble();
  out[4] = front ? 1 : 0;
  out[5] = found ? 1 : 0;
  if (found) out.setRange(6, 6 + 33 * 4, xyzv);
  return out;
}

void main() {
  group('native ↔ Dart sözleşmesi', () {
    test('kare dizisi doğru çözülür (piksel → yükseklik normalize)', () {
      final lm = List<double>.filled(33 * 4, 0);
      // burun (0): x=240, y=320, v=0.9
      lm[0] = 240;
      lm[1] = 320;
      lm[3] = 0.9;
      final e = MethodChannelPoseSource.parseEvent(nativeArray(t: 1234, xyzv: lm)) as PoseFrameEvent;
      expect(e.timestampMs, 1234);
      final f = e.frame!;
      expect(f.aspect, closeTo(0.75, 1e-9));
      expect(f.frontCamera, isTrue);
      expect(f.rawXY[0], closeTo(240 / 640, 1e-9));
      expect(f.rawXY[1], closeTo(0.5, 1e-9));
      expect(f.rawV[0], closeTo(0.9, 1e-9));
    });

    test('poz yoksa kısa dizi null kare verir', () {
      final e = MethodChannelPoseSource.parseEvent(nativeArray(t: 50, xyzv: const [], found: false)) as PoseFrameEvent;
      expect(e.frame, isNull);
      expect(e.timestampMs, 50);
    });

    test('bozuk veya bilinmeyen sürüm atlanır', () {
      final bad = nativeArray(t: 1, xyzv: List.filled(132, 0))..[0] = 2;
      expect(MethodChannelPoseSource.parseEvent(bad), isNull);
      expect(MethodChannelPoseSource.parseEvent(Float64List(3)), isNull);
      expect(MethodChannelPoseSource.parseEvent('x'), isNull);
    });

    test('durum mesajları çözülür', () {
      expect(MethodChannelPoseSource.parseEvent({'type': 'preview', 'width': 640, 'height': 480, 'rotation': 270}), isA<PreviewInfoEvent>().having((e) => e.rotation, 'rot', 270));
      expect(MethodChannelPoseSource.parseEvent({'type': 'stats', 'fps': 24.5, 'inferenceMs': 30}), isA<StatsEvent>().having((e) => e.fps, 'fps', 24.5));
      expect(MethodChannelPoseSource.parseEvent({'type': 'transform', 'rotation': 90}), isA<TransformEvent>());
    });

    test('encode → native dizi → decode aynı noktaları verir', () {
      final f = sideBody(100, kneeInterior: 120);
      final back = MethodChannelPoseSource.parseEvent(f.encode(imageHeight: 640)) as PoseFrameEvent;
      for (var i = 0; i < 66; i++) {
        expect(back.frame!.rawXY[i], closeTo(f.rawXY[i], 1e-9));
      }
    });
  });

  group('LiveCoachController', () {
    test('kamera kesintisi değerlendirmeyi durdurur, bitince devam eder; kayıt alıcısı kare ve olay alır', () async {
      final src = FakeSource();
      final rec = _MemSink();
      final c = LiveCoachController(spec: CoachSpecs.squat, source: src, recorder: rec);
      await c.start();
      var t = 0;
      for (var i = 0; i < 45; i++) {
        t += 66;
        c.handle(PoseFrameEvent(sideBody(t), t));
      }
      expect(c.output!.state, CoachState.active);
      expect(rec.frames, 45);
      expect(rec.events, contains('calibrated'));
      c.handle(const CameraStateEvent('interrupted', 'systemPressure'));
      expect(c.cameraInterrupted, isTrue);
      expect(c.analyzer.state, CoachState.paused);
      expect(rec.cameraStates, ['interrupted']);
      c.handle(const CameraStateEvent('resumed'));
      expect(c.cameraInterrupted, isFalse);
      expect(c.analyzer.state, CoachState.active);
    });

    test('algılama uzun süre yetersizse yardım seçenekleri istenir; yeniden kalibrasyon tekrarları korur', () async {
      final src = FakeSource();
      final c = LiveCoachController(spec: CoachSpecs.squat, source: src, troubleAfterMs: 5000);
      await c.start();
      for (var t = 0; t < 6000; t += 66) {
        c.handle(PoseFrameEvent(null, t));
      }
      expect(c.needsHelp, isTrue);
      c.dismissHelp();
      expect(c.needsHelp, isFalse);
      c.recalibrate();
      expect(c.analyzer.state, CoachState.searching);
    });

    test('model native tarafa iletilir', () async {
      final src = FakeSource();
      final c = LiveCoachController(spec: CoachSpecs.squat, source: src, model: PoseModel.mlkitAccurate);
      await c.start();
      expect(src.lastModel, PoseModel.mlkitAccurate);
      expect(c.activeModel, PoseModel.mlkitAccurate);
    });

    test('start → texture alınır, kareler motora gider, finish kaynağı durdurur', () async {
      final src = FakeSource();
      final spoken = <Cue>[];
      final c = LiveCoachController(spec: CoachSpecs.squat, source: src, onSpeak: spoken.add);
      await c.start();
      expect(c.textureId, 7);
      expect(c.phase, LiveCoachPhase.running);

      // 2 sn hazır duruş + 3 squat
      var t = 0;
      void feed(double knee) {
        t += 66;
        c.handle(PoseFrameEvent(sideBody(t, kneeInterior: knee), t));
      }

      for (var i = 0; i < 45; i++) {
        feed(175);
      }
      for (var r = 0; r < 3; r++) {
        for (final (_, v) in timeline(175, [(800, 95), (300, 95), (800, 175), (400, 175)], fps: 15)) {
          feed(v);
        }
      }
      expect(c.output!.reps, 3);
      expect(spoken.where((s) => s.kind == CueKind.rep), isNotEmpty);

      final s = await c.finish();
      expect(s.reps, 3);
      expect(src.stops, 1);
      expect(c.phase, LiveCoachPhase.finished);
      // bitişten sonra gelen kare sonucu değiştirmez
      c.handle(PoseFrameEvent(sideBody(t + 66, kneeInterior: 95), t + 66));
      expect(c.result!.reps, 3);
      c.dispose();
    });

    test('poz yok kareleri kayıp olarak işlenir; duraklatma kareleri yok sayar', () async {
      final src = FakeSource();
      final c = LiveCoachController(spec: CoachSpecs.squat, source: src);
      await c.start();
      c.handle(const PoseFrameEvent(null, 100));
      expect(c.output!.state, CoachState.searching);
      c.togglePause();
      final before = c.framesWithPose;
      c.handle(PoseFrameEvent(sideBody(200), 200));
      expect(c.framesWithPose, before);
      c.togglePause();
      c.dispose();
    });

    test('kamera açılamazsa hata durumuna geçer', () async {
      final src = FakeSource()..fail = true;
      final c = LiveCoachController(spec: CoachSpecs.neckSideBend, source: src);
      await c.start();
      expect(c.phase, LiveCoachPhase.error);
      expect(c.textureId, isNull);
      c.dispose();
    });

    test('önizleme bilgisi güncellenir', () async {
      final c = LiveCoachController(spec: CoachSpecs.squat, source: FakeSource());
      c.handle(const PreviewInfoEvent(640, 480, 270));
      c.handle(const StatsEvent(22, 35));
      expect(c.rotation, 270);
      expect(c.previewWidth, 640);
      expect(c.fps, 22);
      c.dispose();
    });
  });

  group('CoachHistory', () {
    test('özet kaydı json gidiş-dönüşü; görüntü/kişisel veri içermez', () {
      final a = MovementAnalyzer(CoachSpecs.squat);
      a.process(sideBody(0));
      final r = CoachSessionRecord.fromSummary('squat', a.summary(), beta: true, at: DateTime(2026, 12, 6));
      final j = r.toJson();
      final back = CoachSessionRecord.fromJson(j)!;
      expect(back.exerciseId, 'squat');
      expect(back.source, RepSource.camera);
      expect(back.beta, isTrue);
      final keys = (j['s'] as Map).keys.toSet();
      expect(keys.any((k) => '$k'.contains('image') || '$k'.contains('frame') || '$k'.contains('landmark')), isFalse);
    });

    test('en fazla 100 kayıt tutulur', () async {
      final h = CoachHistory(persist: false);
      for (var i = 0; i < 105; i++) {
        await h.add(CoachSessionRecord(exerciseId: 'e$i', at: DateTime(2026), summary: const {'reps': 1}));
      }
      expect(h.records.length, CoachHistory.maxRecords);
      expect(h.records.first.exerciseId, 'e104');
    });
  });
}

class _MemSink implements CoachRecordingSink {
  int frames = 0;
  final events = <String>[];
  final cameraStates = <String>[];
  @override
  void frame(int tMs, Float64List native) => frames++;
  @override
  void event(AnalysisEvent e) => events.add(e.type);
  @override
  void stats(int tMs, double fps, double inferenceMs) {}
  @override
  void camera(int tMs, String state) => cameraStates.add(state);
}
