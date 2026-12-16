import 'package:breathe_flow/core/analytics/analytics_privacy.dart';
import 'package:breathe_flow/features/coach/application/coach_telemetry.dart';
import 'package:breathe_flow/features/coach/application/live_coach_controller.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/platform/pose_stream.dart';
import 'package:flutter_test/flutter_test.dart';

import 'live_controller_test.dart' show FakeSource;
import 'synthetic_pose.dart';

void main() {
  final events = <(String, Map<String, Object?>)>[];
  final errors = <String>[];

  setUp(() {
    events.clear();
    errors.clear();
    CoachTelemetry.eventSink = (n, p) => events.add((n, p));
    CoachTelemetry.errorSink = (e, st, reason) => errors.add(reason);
  });
  tearDown(() {
    CoachTelemetry.eventSink = null;
    CoachTelemetry.errorSink = null;
  });

  Iterable<Map<String, Object?>> named(String n) => events.where((e) => e.$1 == n).map((e) => e.$2);

  test('başlangıç bir kez, bitişte seans özeti gönderilir', () async {
    final c = LiveCoachController(spec: CoachSpecs.squat, source: FakeSource());
    await c.start();
    var t = 0;
    for (var i = 0; i < 45; i++) {
      t += 66;
      c.handle(PoseFrameEvent(sideBody(t), t));
    }
    await c.finish();
    c.dispose();

    expect(named('coach_start'), hasLength(1));
    expect(named('coach_start').single['exercise'], CoachSpecs.squat.id);
    final end = named('coach_exercise_end').single;
    expect(end['outcome'], 'finish');
    expect(end['exercise'], CoachSpecs.squat.id);
    expect(end.containsKey('tracking_pct'), isTrue);
    expect(end['rom_metric'], isNotNull);
  });

  test('seansta hareket değişince önceki hareketin özeti, kapanınca sonuncusu gider', () async {
    final c = LiveCoachController(spec: CoachSpecs.squat, source: FakeSource());
    await c.start();
    c.handle(PoseFrameEvent(sideBody(66), 66));
    c.switchSpec(CoachSpecs.neckSideBend);
    c.dispose();
    final ends = named('coach_exercise_end').toList();
    expect(ends.map((e) => e['outcome']), ['next', 'close']);
    expect(ends.map((e) => e['exercise']), [CoachSpecs.squat.id, CoachSpecs.neckSideBend.id]);
  });

  test('kamera açılamazsa hata kodu ve Crashlytics kaydı', () async {
    final c = LiveCoachController(spec: CoachSpecs.squat, source: FakeSource()..fail = true);
    await c.start();
    c.dispose();
    expect(named('coach_start_failed').single['code'], 'CAMERA_START');
    expect(errors, ['coach_start']);
    // Kamera hiç açılmadı: özet gönderilmez.
    expect(named('coach_exercise_end'), isEmpty);
  });

  test('yardım gerektiğinde ve kesintide olay gönderilir', () async {
    final c = LiveCoachController(spec: CoachSpecs.squat, source: FakeSource(), troubleAfterMs: 2000);
    await c.start();
    for (var t = 0; t < 2500; t += 66) {
      c.handle(PoseFrameEvent(null, t));
    }
    c.handle(const CameraStateEvent('interrupted', 'systemPressure'));
    c.dispose();
    expect(named('coach_needs_help'), hasLength(1));
    expect(named('coach_camera_interrupted').single['reason'], 'systemPressure');
    final end = named('coach_exercise_end').single;
    expect(end['help_shown'], 1);
    expect(end['interruptions'], 1);
  });

  test('gönderilen hiçbir parametre gizlilik filtresine takılmaz (yanlışlıkla düşmez)', () async {
    final c = LiveCoachController(spec: CoachSpecs.squat, source: FakeSource(), troubleAfterMs: 1000);
    await c.start();
    for (var t = 0; t < 1500; t += 66) {
      c.handle(PoseFrameEvent(null, t));
    }
    c.handle(const CameraStateEvent('interrupted', 'x'));
    c.dispose();
    for (final (_, p) in events) {
      for (final k in p.keys) {
        expect(AnalyticsPrivacy.isBlockedKey(k), isFalse, reason: k);
      }
    }
  });
}
