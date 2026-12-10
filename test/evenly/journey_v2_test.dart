// Exercise Journey V2 motoru: güvenlik, süre, tercih ve geri bildirim kuralları.
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/readiness.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/screening.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../review/fixtures/audit_profiles.dart';
import '../review/metrics.dart';

void main() {
  final ex = loadExercises();
  final eng = V2JourneyEngine(ex);
  final start = DateTime(2026, 1, 5);
  const newcomer = JourneyUser(goals: [Goal.buildMuscle], experience: Experience.newcomer, minutes: 20, daysPerWeek: 3);

  List<String> mainIds(JourneySession s) => s.built.block(BlockKind.main).map((i) => i.exercise.id).toList();

  ExerciseLog log(String id, int i, {ItemEffort effort = ItemEffort.right, bool discomfort = false, DateTime? at}) => ExerciseLog(
        exerciseId: id,
        family: ex[id]!.family,
        at: at ?? start.add(Duration(days: i)),
        index: i,
        setsPlanned: 2,
        setsDone: 2,
        target: ex[id]!.dosage.amount,
        done: ex[id]!.dosage.amount,
        timed: ex[id]!.dosage.type == DosageType.time,
        effort: effort,
        discomfort: discomfort,
      );

  test('aynı girdi her zaman aynı seansı verir', () {
    final a = eng.session(newcomer, JourneyHistory.empty, 4, now: start);
    final b = eng.session(newcomer, JourneyHistory.empty, 4, now: start);
    expect(fmtSession(a), fmtSession(b));
  });

  test('ciddi tarama cevabı seans üretmez; onay beyanı muhafazakâr modla açar', () {
    final blocked = eng.session(newcomer, JourneyHistory(screening: ScreeningResult.needsClearance.name), 0, now: start);
    expect(blocked.blockedReason, 'screening');
    expect(blocked.built.items, isEmpty);
    final cleared = eng.session(newcomer, JourneyHistory(screening: ScreeningResult.cleared.name), 0, now: start);
    expect(cleared.blockedReason, isNull);
    expect(cleared.built.items, isNotEmpty);
    expect(cleared.notes.map((n) => n.key), contains('v2.note.conservative'));
    for (final it in cleared.built.items) {
      expect(it.exercise.highImpact, isFalse, reason: it.exercise.id);
      expect(it.exercise.level, 1, reason: it.exercise.id);
    }
  });

  test('tarama değerlendirmesi: ciddi → onay gerekir, diğer evet → muhafazakâr', () {
    expect(evaluateScreening({}), ScreeningResult.clear);
    expect(evaluateScreening({ScreeningQ.boneJoint}), ScreeningResult.conservative);
    expect(evaluateScreening({ScreeningQ.chestPain, ScreeningQ.boneJoint}), ScreeningResult.needsClearance);
  });

  test('diz hassasiyeti: ilk 4 haftada derin squat, lunge, skater ve zıplama yok; diz dostu seçenekler var', () {
    const knee = JourneyUser(
        goals: [Goal.loseWeight],
        experience: Experience.regular,
        activeDays: 3,
        minutes: 30,
        daysPerWeek: 4,
        preferences: {MovementPreference.kneeFriendly});
    final seen = <String>{};
    for (var i = 0; i < 16; i++) {
      final s = eng.session(knee, JourneyHistory.empty, i, now: start);
      for (final it in s.built.items) {
        expect(kneeStartBanned.contains(it.exercise.id), isFalse, reason: '#$i ${it.exercise.id}');
        expect(it.exercise.knee, isNot(Suitability.avoid));
        seen.add(it.exercise.id);
      }
    }
    expect(seen.intersection({'quad_set', 'short_arc_quad', 'seated_knee_extension', 'straight_leg_raise', 'glute_bridge', 'standing_hip_abduction', 'side_lying_hip_abduction', 'supported_partial_squat'}), isNotEmpty);
  });

  test('bel hassasiyeti: ağır/zorlayıcı hareketler hiç gelmez', () {
    const back = JourneyUser(
        goals: [Goal.buildMuscle],
        experience: Experience.regular,
        activeDays: 3,
        minutes: 45,
        daysPerWeek: 4,
        equipment: {Equipment.dumbbell, Equipment.barbell},
        preferences: {MovementPreference.backFriendly});
    for (var i = 0; i < 48; i++) {
      for (final it in eng.session(back, JourneyHistory.empty, i, now: start).built.items) {
        expect(backBanned.contains(it.exercise.id), isFalse, reason: '#$i ${it.exercise.id}');
        expect(it.exercise.back, isNot(Suitability.avoid));
      }
    }
  });

  test('süre seçilen dakikayı (+30 sn geçiş payı) asla aşmaz; kısa kalırsa not vardır', () {
    for (final m in const [5, 10, 15, 20, 30, 45, 60]) {
      for (final g in Goal.values) {
        final u = JourneyUser(goals: [g, Goal.flexibility], experience: Experience.returning, activeDays: 1, minutes: m, daysPerWeek: 3);
        for (var i = 0; i < 6; i++) {
          final s = eng.session(u, JourneyHistory.empty, i, now: start);
          expect(s.built.totalSeconds, lessThanOrEqualTo(m * 60 + 30), reason: '$g $m dk #$i');
          if (s.built.totalSeconds < m * 60 * 0.8) expect(s.notes, isNotEmpty, reason: '$g $m dk #$i');
        }
      }
    }
  });

  test('düşük enerji: aynı hareketler, daha az set, ilerlemeye sayılmaz', () {
    final n = eng.session(newcomer, JourneyHistory.empty, 2, now: start);
    final l = eng.session(newcomer, JourneyHistory.empty, 2, now: start, today: const Readiness(energy: Energy.low));
    expect(mainIds(l), mainIds(n));
    expect(mainVolume(l), lessThanOrEqualTo(mainVolume(n)));
    expect(l.countsForProgression, isFalse);
  });

  test('bugün eksik ekipman: o ekipmanı isteyen hareket gelmez', () {
    const u = JourneyUser(goals: [Goal.buildMuscle], experience: Experience.regular, activeDays: 3, minutes: 30, daysPerWeek: 3, equipment: {Equipment.dumbbell});
    final s = eng.session(u, JourneyHistory.empty, 0, now: start, today: const Readiness(missing: {Equipment.dumbbell}));
    for (final it in s.built.items) {
      expect(it.exercise.equipment.contains(Equipment.dumbbell), isFalse, reason: it.exercise.id);
    }
  });

  test('kaldırılan hareket hiçbir blokta gelmez; tercih edilen hareket ailesinde kullanılır', () {
    final first = eng.session(newcomer, JourneyHistory.empty, 0, now: start);
    final top = mainIds(first).first;
    final h = JourneyHistory(prefs: ExercisePrefs(excluded: {top}));
    for (var i = 0; i < 12; i++) {
      expect(eng.session(newcomer, h, i, now: start).built.items.any((it) => it.exercise.id == top), isFalse);
    }
    final pushFam = ex['incline_push_up']!.family!;
    final pref = JourneyHistory(prefs: ExercisePrefs(preferred: {pushFam: 'incline_push_up'}));
    final withChair = JourneyUser(goals: newcomer.goals, experience: newcomer.experience, minutes: 20, daysPerWeek: 3, equipment: const {Equipment.chair});
    expect(mainIds(eng.session(withChair, pref, 0, now: start)), contains('incline_push_up'));
  });

  test('iki kolay seans basamak atlatmaz; yeterli başarılı maruziyet atlatır', () {
    final s0 = eng.session(newcomer, JourneyHistory.empty, 0, now: start);
    final push = s0.built.block(BlockKind.main).firstWhere((i) => i.exercise.pattern == MovementPattern.pushH);
    final info = s0.infoFor(push.exercise.id)!;
    ExerciseLog easy(int i) => ExerciseLog(
          exerciseId: push.exercise.id,
          family: info.family,
          at: start.add(Duration(days: i * 2)),
          index: i,
          setsPlanned: 2,
          setsDone: 2,
          target: info.max,
          done: info.max,
          timed: false,
          effort: ItemEffort.easy,
        );
    List<SessionOutcome> outs(int n) => [for (var i = 0; i < n; i++) SessionOutcome(at: start.add(Duration(days: i * 2)), index: i * 3, effort: ItemEffort.easy)];
    JourneySession after(int n) => eng.session(
        newcomer, JourneyHistory(sessions: outs(n), log: [for (var i = 0; i < n; i++) easy(i)]), 12, now: start.add(Duration(days: n * 2)));
    String pushOf(JourneySession s) => s.built.block(BlockKind.main).firstWhere((i) => i.exercise.family == info.family).exercise.id;
    expect(pushOf(after(2)), push.exercise.id);
    expect(pushOf(after(5)), isNot(push.exercise.id));
  });

  test('aynı ailede iki kez rahatsızlık: aile 2 hafta dinlenir', () {
    final s0 = eng.session(newcomer, JourneyHistory.empty, 0, now: start);
    final id = mainIds(s0).first;
    final fam = ex[id]!.family;
    final h = JourneyHistory(
      sessions: [SessionOutcome(at: start, index: 0), SessionOutcome(at: start.add(const Duration(days: 2)), index: 1)],
      log: [log(id, 0, discomfort: true, at: start), log(id, 1, discomfort: true, at: start.add(const Duration(days: 2)))],
    );
    final s = eng.session(newcomer, h, 3, now: start.add(const Duration(days: 4)));
    expect(s.built.items.any((it) => it.exercise.family == fam), isFalse);
    final later = eng.session(newcomer, h, 3, now: start.add(const Duration(days: 20)));
    expect(later.built.items.any((it) => it.exercise.family == fam), isTrue);
  });

  test('aynı ailenin iki hareketi aynı seansta yok', () {
    for (final p in [...profiles, ...edgeProfiles]) {
      for (var i = 0; i < 8; i++) {
        final s = eng.session(p.user, JourneyHistory.empty, i, now: start);
        final fams = [for (final it in s.built.items) if (it.exercise.family != null) it.exercise.family!];
        expect(fams.toSet().length, fams.length, reason: '${p.id} #$i $fams');
      }
    }
  });

  test('her ana hareketin motor bilgisi var (rol, aile, aralık)', () {
    final s = eng.session(newcomer, JourneyHistory.empty, 0, now: start);
    for (final it in s.built.block(BlockKind.main)) {
      final i = s.infoFor(it.exercise.id);
      expect(i, isNotNull);
      expect(i!.min, lessThanOrEqualTo(i.max));
      expect(SessionBuilder.hasEquipment(it.exercise, newcomer.equipment), isTrue);
    }
  });
}
