import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/coach/application/coach_catalog.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final exercises = (jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
  Map<String, dynamic>? cam(String id) => exercises.firstWhere((e) => e['id'] == id)['camera'] as Map<String, dynamic>?;

  test('küçük ve güvenilir ölçülemeyen hareketler Guided', () {
    for (final id in ['ankle_circles', 'quad_set', 'chin_tuck', 'pelvic_tilt', 'standing_pelvic_tilt']) {
      expect(coachModeFor(id, CoachSpecs.byAnalyzerKey(cam(id)?['analyzer'] as String?)), CoachMode.guided, reason: id);
    }
  });

  test('kamera tanımı olan diğer hareketler kalıcı olarak Guided değil', () {
    expect(coachModeFor('squat', CoachSpecs.squat), CoachMode.repTracking);
    expect(coachModeFor('neck_side_bend', CoachSpecs.neckSideBend), CoachMode.repTracking);
    final modes = <CoachMode>{};
    for (final e in exercises) {
      final key = (e['camera'] as Map?)?['analyzer'] as String?;
      final spec = CoachSpecs.byAnalyzerKey(key);
      if (spec != null) modes.add(coachModeFor(e['id'] as String, spec));
    }
    expect(modes, containsAll([CoachMode.repTracking, CoachMode.holdTracking, CoachMode.positionTracking]));
  });

  test('ölçülenler abartılmaz: tekrar ölçmeyen desen "tekrar" demez, form beta olarak belirtilir', () {
    expect(coachMeasures(CoachSpecs.squat), containsAll(['reps', 'range', 'formBeta']));
    for (final s in CoachSpecs.all.values) {
      final m = coachMeasures(s);
      expect(m, isNotEmpty, reason: s.id);
      if (m.contains('movement')) expect(m, isNot(contains('reps')), reason: s.id);
      expect(m, isNot(contains('form')), reason: 'form uyarıları yalnız "formBeta" olarak sunulur');
    }
  });

  test('doğrulanmış statüsü yalnız çok kullanıcılı doğrulamayla verilebilir', () {
    for (final e in exercises) {
      if ((e['camera'] as Map?)?['status'] == 'validated') {
        expect(coachValidationOf(e['id'] as String), CoachValidationLevel.multiUser, reason: e['id'] as String);
      }
    }
    expect(coachValidationOf('neck_side_bend'), CoachValidationLevel.firstDeviceRun);
    expect(coachValidationOf('squat'), CoachValidationLevel.synthetic);
  });
}
