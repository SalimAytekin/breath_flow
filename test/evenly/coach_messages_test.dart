import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/application/journey_reminder.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/coach_messages.dart';
import 'package:breathe_flow/features/body/domain/journey.dart';
import 'package:flutter_test/flutter_test.dart';

/// J4: kural tabanlı koç mesajları — her kuralın tetiklendiği durum ve öncelik.
void main() {
  // Kas hedefi, yeni başlayan, haftada 3 gün: Temel 0–3, Gelişim 4–9, Güç 10–15, Koruma 16+.
  final plan = JourneyPlanner.create(goals: const [Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3);
  final wed = DateTime(2026, 12, 9, 9); // Çarşamba
  final sun = DateTime(2026, 12, 13, 9); // Pazar

  JourneyCoachState st({
    DateTime? now,
    int week = 1,
    int day = 1,
    int? index,
    DateTime? last,
    DateTime? lastJourney,
    String? effort,
    int thisWeek = 1,
    int minutesThisWeek = 20,
    int streak = 0,
    bool due = false,
    CheckpointResult? baseline,
    CheckpointResult? latest,
  }) =>
      JourneyCoachState(
        now: now ?? wed,
        plan: plan,
        week: week,
        day: day,
        index: index ?? week * 3 + day,
        minutes: 20,
        lastSessionAt: last,
        lastJourneyAt: lastJourney ?? last,
        lastJourneyEffort: effort,
        sessionsThisWeek: thisWeek,
        minutesThisWeek: minutesThisWeek,
        weekGoal: 3,
        streakWeeks: streak,
        checkpointDue: due,
        baseline: baseline,
        latest: latest,
      );
  CoachMsg id(JourneyCoachState s) => CoachMessages.today(s).id;
  final yesterday = wed.subtract(const Duration(days: 1));

  group('Bugün mesajı', () {
    test('ilk gün: başlangıç testi varsa önce test', () {
      expect(id(st(week: 0, day: 0, index: 0, due: true, thisWeek: 0)), CoachMsg.welcomeTest);
      final m = CoachMessages.today(st(week: 0, day: 0, index: 0, thisWeek: 0));
      expect(m.id, CoachMsg.welcome);
      expect((m.args.first as FocusArg).focus, plan.week.first);
      expect((m.args[1] as NumArg).value, 20);
    });

    test('ara: 7+ gün hafif dönüş, 14+ gün yeniden başlangıç; testten önce gelir', () {
      expect(id(st(last: wed.subtract(const Duration(days: 8)), due: true, week: 4, day: 0)), CoachMsg.comeback);
      expect(id(st(last: wed.subtract(const Duration(days: 15)))), CoachMsg.comebackLong);
    });

    test('kontrol noktası: başlangıç değeriyle hatırlatır', () {
      final base = CheckpointResult(at: DateTime(2026, 11, 1), week: 0, values: const {CheckTest.pushUp: 6, CheckTest.sitToStand: 9});
      final m = CoachMessages.today(st(week: 4, day: 0, last: yesterday, due: true, baseline: base, latest: base));
      expect(m.id, CoachMsg.checkpointDueRef);
      expect((m.args[0] as NumArg).value, 5);
      expect((m.args[1] as TestArg).test, CheckTest.pushUp); // hedefin ilk testi
      expect((m.args[2] as TestValueArg).value, 6);
      expect(id(st(week: 4, day: 0, last: yesterday, due: true)), CoachMsg.checkpointDue);
    });

    test('kontrol sonrası 3 gün içinde en büyük iyileşme', () {
      final base = CheckpointResult(at: DateTime(2026, 11, 1), week: 0, values: const {CheckTest.pushUp: 10, CheckTest.sitToStand: 9});
      final latest = CheckpointResult(at: wed.subtract(const Duration(days: 1)), week: 4, values: const {CheckTest.pushUp: 11, CheckTest.sitToStand: 13});
      final m = CoachMessages.today(st(week: 4, day: 0, last: yesterday, baseline: base, latest: latest));
      expect(m.id, CoachMsg.improved);
      expect((m.args.first as TestArg).test, CheckTest.sitToStand);
      expect((m.args.last as NumArg).value, 44);
      final old = CheckpointResult(at: wed.subtract(const Duration(days: 6)), week: 4, values: const {CheckTest.sitToStand: 13});
      expect(id(st(week: 4, day: 1, last: yesterday, baseline: base, latest: old)), isNot(CoachMsg.improved));
      final zero = CheckpointResult(at: DateTime(2026, 11, 1), week: 0, values: const {CheckTest.plank: 0});
      final up = CheckpointResult(at: yesterday, week: 4, values: const {CheckTest.plank: 20});
      expect(id(st(week: 4, day: 1, last: yesterday, baseline: zero, latest: up)), CoachMsg.improvedNoPct);
    });

    test('faz başlangıcı ve koruma fazı', () {
      final m = CoachMessages.today(st(week: 4, day: 0, last: yesterday));
      expect(m.id, CoachMsg.phaseStart);
      expect((m.args.first as PhaseArg).phase, JourneyPhase.development);
      expect(id(st(week: 16, day: 0, last: yesterday)), CoachMsg.maintenanceStart);
    });

    test('bugün seans yapıldıysa: haftalık hedef doldu mu', () {
      expect(id(st(last: wed, thisWeek: 3)), CoachMsg.weekDoneToday);
      expect(id(st(last: wed, thisWeek: 1)), CoachMsg.doneToday);
    });

    test('efor geri bildirimi son 3 gün içindeyse', () {
      expect(id(st(last: yesterday, effort: 'hard')), CoachMsg.effortHard);
      expect(id(st(last: yesterday, effort: 'easy')), CoachMsg.effortEasy);
      expect(id(st(last: yesterday, effort: 'right')), CoachMsg.today);
    });

    test('toparlanma haftası, kaçırılan günler, pazar özeti, seri, varsayılan', () {
      expect(id(st(week: 3, day: 0, last: yesterday)), CoachMsg.recoveryWeek);
      final missed = CoachMessages.today(st(last: wed.subtract(const Duration(days: 4)), thisWeek: 0));
      expect(missed.id, CoachMsg.missed);
      expect((missed.args.first as NumArg).value, 4);
      expect(id(st(now: sun, last: sun.subtract(const Duration(days: 1)), thisWeek: 2)), CoachMsg.sundaySummary);
      expect(id(st(last: yesterday, streak: 3)), CoachMsg.streak);
      final d = CoachMessages.today(st(last: yesterday));
      expect(d.id, CoachMsg.today);
      expect((d.args[2] as NumArg).value, 2); // 2. hafta
      expect((d.args[3] as PhaseArg).phase, JourneyPhase.foundation);
    });
  });

  group('seans sonu', () {
    test('hafta içinde kalan seans ve sıradaki odak', () {
      final m = CoachMessages.afterSession(plan, 1);
      expect(m.id, CoachMsg.remaining);
      expect((m.args.first as NumArg).value, 2);
      expect((m.args.last as FocusArg).focus, plan.week[1]);
      expect(m.celebrate, isFalse);
    });

    test('takvim haftasında kalan: bir seans ve hedef tamam ayrı söylenir', () {
      expect(CoachMessages.afterSession(plan, 2).id, CoachMsg.remainingOne);
      expect(CoachMessages.afterSession(plan, 1, weekLeft: 1).id, CoachMsg.remainingOne);
      final done = CoachMessages.afterSession(plan, 1, weekLeft: 0);
      expect(done.id, CoachMsg.nextUp);
      expect((done.args.single as FocusArg).focus, plan.week[1]);
    });

    test('hafta bitişi: sıradaki hafta toparlanma / kontrol / normal', () {
      expect(CoachMessages.afterSession(plan, 3).id, CoachMsg.weekDone); // 2. hafta
      expect(CoachMessages.afterSession(plan, 9).id, CoachMsg.weekDoneRecovery); // 4. hafta = toparlanma
      expect(CoachMessages.afterSession(plan, 24).id, CoachMsg.weekDoneCheckpoint); // 9. hafta, Gelişim içinde
      expect(CoachMessages.afterSession(plan, 3).celebrate, isTrue);
    });

    test('faz ve yolculuk bitişi kutlanır', () {
      final p = CoachMessages.afterSession(plan, 12); // 4. hafta → Gelişim
      expect(p.id, CoachMsg.phaseDone);
      expect((p.args[0] as PhaseArg).phase, JourneyPhase.foundation);
      expect((p.args[1] as PhaseArg).phase, JourneyPhase.development);
      expect(CoachMessages.afterSession(plan, 48).id, CoachMsg.journeyDone);
      expect(CoachMessages.afterSession(plan, 48).celebrate, isTrue);
    });
  });

  group('aradan dönüş ve hatırlatma', () {
    test('bir haftadan uzun aradan sonra yoğunluk %20 düşer', () {
      final now = DateTime(2026, 12, 9);
      expect(CoachMessages.comebackStep(1, now.subtract(const Duration(days: 8)), now), -2);
      expect(CoachMessages.comebackStep(-2, now.subtract(const Duration(days: 8)), now), -2);
      expect(CoachMessages.comebackStep(1, now.subtract(const Duration(days: 3)), now), 1);
      expect(CoachMessages.comebackStep(0, null, now), 0);
    });

    test('hatırlatma zamanı: sıradaki seçilen gün ve saat', () {
      final mon = DateTime(2026, 12, 7, 8); // Pazartesi 08:00
      expect(JourneyReminderPrefs.nextFire(mon, DateTime.monday, 9, 0), DateTime(2026, 12, 7, 9));
      expect(JourneyReminderPrefs.nextFire(DateTime(2026, 12, 7, 10), DateTime.monday, 9, 0), DateTime(2026, 12, 14, 9));
      expect(JourneyReminderPrefs.nextFire(wed, DateTime.monday, 9, 30), DateTime(2026, 12, 14, 9, 30));
      expect(JourneyReminderPrefs.nextFire(wed, DateTime.friday, 18, 0), DateTime(2026, 12, 11, 18));
      final p = JourneyReminderPrefs.fromJson(const JourneyReminderPrefs(on: true, hour: 7, minute: 15).toJson());
      expect((p.on, p.weekday, p.hour, p.minute), (true, DateTime.monday, 7, 15));
      expect(p.days, [DateTime.monday]); // eski tek günlük ayar
      final t = JourneyReminderPrefs.fromJson(const JourneyReminderPrefs(on: true, weekdays: [1, 3, 5], hour: 19).toJson());
      expect(t.days, [1, 3, 5]);
      expect(JourneyReminderPrefs.fromJson(const {'on': true, 'weekdays': [0, 3, 9, 'x']}).days, [3]);
    });
  });

  test('her mesajın yer tutucu sayısı verilen değer sayısına eşit (tüm durumlar taranır)', () {
    final tr = (jsonDecode(File('assets/translations/tr-TR.json').readAsStringSync()) as Map)['ev']['coachMsg'] as Map;
    final seen = <CoachMsg>{};
    void check(CoachMessage m) {
      seen.add(m.id);
      expect('{}'.allMatches(tr[m.id.name] as String).length, m.args.length, reason: m.id.name);
    }

    final base = CheckpointResult(at: DateTime(2026, 11, 1), week: 0, values: const {CheckTest.pushUp: 6, CheckTest.plank: 0});
    final later = CheckpointResult(at: wed.subtract(const Duration(days: 1)), week: 4, values: const {CheckTest.pushUp: 9, CheckTest.plank: 20});
    final later2 = CheckpointResult(at: wed.subtract(const Duration(days: 1)), week: 4, values: const {CheckTest.plank: 20});
    for (final now in [wed, sun]) {
      for (var week = 0; week < 18; week++) {
        for (var day = 0; day < 3; day++) {
          for (final gap in [null, 0, 1, 4, 8, 20]) {
            for (final effort in [null, 'easy', 'hard']) {
              for (final due in [false, true]) {
                for (final r in [(null, null), (base, base), (base, later), (base, later2)]) {
                  check(CoachMessages.today(st(
                    now: now,
                    week: week,
                    day: day,
                    last: gap == null ? null : now.subtract(Duration(days: gap)),
                    effort: effort,
                    due: due,
                    thisWeek: gap == 0 ? 2 + week % 2 : day,
                    streak: week % 4,
                    baseline: r.$1,
                    latest: r.$2,
                  )));
                }
              }
            }
          }
        }
      }
    }
    for (var i = 0; i < 70; i++) {
      check(CoachMessages.afterSession(plan, i));
      check(CoachMessages.afterSession(plan, i, weekLeft: 0));
    }
    expect(seen, CoachMsg.values.toSet(), reason: 'her mesaj en az bir durumda seçilebilmeli');
  });
}
