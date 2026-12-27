import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/coach/application/coach_catalog.dart';
import 'package:breathe_flow/features/coach/application/coach_support.dart';
import 'package:breathe_flow/features/coach/engine/coach_trial.dart';
import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:flutter_test/flutter_test.dart';

/// UX V2 · D1/D2: kamera uygunluğu tek kaynaktan; her hareket yalnız
/// ölçebildiğini vaat eder.
void main() {
  late BodyContent content;
  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
  });
  setUp(() => CoachLauncher.debugPlatform = 'android');
  tearDown(() {
    CoachLauncher.debugPlatform = null;
    CoachTrial.debugOverride = null;
  });

  Exercise ex(String id) => content.exercise(id)!;

  test('Guided istisnalar (chin tuck dahil) kamera vaadi taşımaz', () {
    for (final id in coachGuidedOverrides) {
      final e = content.exercise(id);
      if (e == null) continue;
      expect(coachSupportOf(e), CoachSupport.none, reason: id);
      expect(CoachLauncher.isAvailable(e), isFalse, reason: id);
      expect(coachMeasuresOf(e), isEmpty, reason: id);
    }
    expect(coachSupportOf(ex('chin_tuck')), CoachSupport.none);
  });

  test('squat ve plank kullanılabilir; ana ölçüm tekrar / tutuş', () {
    expect(coachSupportOf(ex('squat')), CoachSupport.available);
    expect(coachPrimaryMeasure(ex('squat')), 'reps');
    expect(coachSupportOf(ex('plank')), CoachSupport.available);
    expect(coachPrimaryMeasure(ex('plank')), 'hold');
  });

  test('kol çevirme yalnız hareket süresi; tekrar sayımı vaat edilmez', () {
    final e = ex('arm_circles');
    expect(coachSupportOf(e), CoachSupport.available);
    expect(coachPrimaryMeasure(e), 'movement');
    expect(coachMeasuresOf(e), isNot(contains('reps')));
  });

  test('etiket, filtre ve oynatıcı aynı kaynağı kullanır', () {
    for (final e in content.exerciseList) {
      final s = coachSupportOf(e);
      expect(CoachLauncher.isAvailable(e), s == CoachSupport.available, reason: e.id);
      if (s == CoachSupport.none) {
        expect(coachPrimaryMeasure(e), isNull, reason: e.id);
      } else {
        expect(CoachSpecs.byAnalyzerKey(e.camera.analyzerKey), isNotNull, reason: e.id);
        expect(coachModeOf(e), isNot(CoachMode.guided), reason: e.id);
      }
    }
  });

  test('durumu "none" olan hareket kamera etiketi almaz', () {
    final none = content.exerciseList.where((e) => e.camera.status == CameraStatus.none);
    expect(none, isNotEmpty);
    for (final e in none) {
      expect(coachSupportOf(e), CoachSupport.none, reason: e.id);
    }
  });

  test('doğrulanmamış altı hareket yalnız test sürümünde kamerayla açılır', () {
    const ids = {'pick_up_hinge', 'ytw_raise', 'standing_bird_dog', 'plank_to_push_up', 'dumbbell_thruster', 'wall_sit'};
    expect(content.exerciseList.where((e) => e.camera.status == CameraStatus.inDevelopment).map((e) => e.id).toSet(), ids);
    for (final id in ids) {
      CoachTrial.debugOverride = false;
      expect(coachSupportOf(ex(id)), CoachSupport.none, reason: id);
      expect(coachMeasuresOf(ex(id)), isEmpty, reason: id);
      CoachTrial.debugOverride = true;
      expect(coachSupportOf(ex(id)), CoachSupport.available, reason: id);
    }
  });

  test('kameranın işe yarar bir şey ölçmediği dokuz harekette kamera yok', () {
    for (final id in ['seated_towel_row', 'towel_pull_apart', 'floor_to_stand', 'heel_toe_walk', 'clock_reach', 'scapular_retraction', 'shoulder_roll', 'thoracic_extension_chair', 'wrist_mobility']) {
      expect(ex(id).camera.status, CameraStatus.none, reason: id);
    }
  });

  test('Wall Sit: 150 derece yalnız test sürümünde; "daha in" uyarısı hiçbirinde yok', () {
    double max() => (CoachSpecs.byAnalyzerKey('wall_sit')!.pattern as HoldPattern).max;
    CoachTrial.debugOverride = false;
    expect(max(), 125);
    expect(CoachSpecs.byAnalyzerKey('wall_sit')!.faults, isEmpty);
    CoachTrial.debugOverride = true;
    expect(max(), 150);
    expect(CoachSpecs.byAnalyzerKey('wall_sit')!.faults, isEmpty);
  });

  test('platform desteği üyelikten bağımsız: platform yoksa otherPlatform', () {
    CoachLauncher.debugPlatform = 'web';
    expect(coachSupportOf(ex('squat')), CoachSupport.otherPlatform);
    expect(CoachLauncher.isAvailable(ex('squat')), isFalse);
    expect(coachSupportOf(ex('chin_tuck')), CoachSupport.none);
  });

  test('seanstaki kameralı hareket sayısı tekrar eden hareketleri bir kez sayar', () {
    final list = [ex('squat'), ex('squat'), ex('plank'), ex('chin_tuck')];
    expect(coachMovesIn(list), 2);
  });
}
