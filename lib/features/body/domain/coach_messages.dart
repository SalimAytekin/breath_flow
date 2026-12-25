/// Kişisel koç mesajları (docs/journey/JOURNEY_PROPOSAL.md §9).
///
/// Yapay zeka yok: duruma göre öncelik sırasıyla bir şablon seçilir, sayılarla
/// ve isimlerle kişiselleşir. İnternetsiz çalışır. Ton: suçlamayan, sayıyla
/// konuşan, kısa. Saf Dart; metinler `ev.coachMsg.<id>` anahtarlarında.
library;

import '../../../core/calendar.dart';
import 'checkpoint.dart';
import 'journey.dart';

enum CoachMsg {
  // Bugün sekmesi
  welcome,
  welcomeTest,
  comebackLong,
  comeback,
  checkpointDue,
  checkpointDueRef,
  improved,
  improvedNoPct,
  phaseStart,
  maintenanceStart,
  weekDoneToday,
  doneToday,
  effortHard,
  effortEasy,
  recoveryWeek,
  missed,
  sundaySummary,
  streak,
  today,
  // Seans özeti
  journeyDone,
  phaseDone,
  weekDoneCheckpoint,
  weekDoneRecovery,
  weekDone,
  remaining,
  remainingOne,
  nextUp,
}

/// Mesajdaki bir yer tutucu. Arayüz bunu dile göre metne çevirir.
sealed class CoachArg {
  const CoachArg();
}

class NumArg extends CoachArg {
  final int value;
  const NumArg(this.value);
}

class FocusArg extends CoachArg {
  final DayFocus focus;
  const FocusArg(this.focus);
}

class PhaseArg extends CoachArg {
  final JourneyPhase phase;
  const PhaseArg(this.phase);
}

class PhaseDescArg extends CoachArg {
  final JourneyPhase phase;
  const PhaseDescArg(this.phase);
}

class TestArg extends CoachArg {
  final CheckTest test;
  const TestArg(this.test);
}

class TestValueArg extends CoachArg {
  final CheckTest test;
  final int value;
  const TestValueArg(this.test, this.value);
}

class CoachMessage {
  final CoachMsg id;
  final List<CoachArg> args;
  const CoachMessage(this.id, [this.args = const []]);

  /// Seans sonunda kutlama gerektiren anlar.
  bool get celebrate => const {CoachMsg.journeyDone, CoachMsg.phaseDone, CoachMsg.weekDone, CoachMsg.weekDoneCheckpoint, CoachMsg.weekDoneRecovery}.contains(id);

  @override
  String toString() => 'CoachMessage(${id.name})';
}

/// Bugün mesajı için durum. Yolculuk konumu ve geçmişten hesaplanır.
class JourneyCoachState {
  final DateTime now;
  final JourneyPlan plan;

  /// Sıradaki yolculuk seansı: hafta, gün ve toplam sıra.
  final int week;
  final int day;
  final int index;

  /// Sıradaki seansın dakikası.
  final int minutes;

  /// Son Body seansı (yolculuk ya da kütüphane; Mind hariç).
  final DateTime? lastSessionAt;

  /// Son yolculuk seansının "Nasıl geçti?" cevabı ve zamanı.
  final String? lastJourneyEffort; // easy / right / hard
  final DateTime? lastJourneyAt;

  /// Takvim haftasındaki Body seansı ve dakikası; haftalık hedef ve seri.
  final int sessionsThisWeek;
  final int minutesThisWeek;
  final int weekGoal;
  final int streakWeeks;

  final bool checkpointDue;
  final CheckpointResult? baseline;
  final CheckpointResult? latest;

  const JourneyCoachState({
    required this.now,
    required this.plan,
    required this.week,
    required this.day,
    required this.index,
    required this.minutes,
    this.lastSessionAt,
    this.lastJourneyEffort,
    this.lastJourneyAt,
    this.sessionsThisWeek = 0,
    this.minutesThisWeek = 0,
    required this.weekGoal,
    this.streakWeeks = 0,
    this.checkpointDue = false,
    this.baseline,
    this.latest,
  });

  /// Son seanstan bu yana geçen takvim günü (hiç yoksa null).
  int? get daysSinceLast {
    final l = lastSessionAt;
    if (l == null) return null;
    return daysBetween(l, now);
  }

  bool get sessionToday => daysSinceLast == 0;
}

class CoachMessages {
  CoachMessages._();

  static const comebackDays = 7;
  static const longComebackDays = 14;

  /// Bir haftadan uzun aradan sonraki ilk seans %20 hafif (yoğunluk adımı −2).
  static int comebackStep(int step, DateTime? lastJourneyAt, DateTime now) {
    if (lastJourneyAt == null) return step;
    final gap = daysBetween(lastJourneyAt, now);
    return gap >= comebackDays && step > -2 ? -2 : step;
  }

  /// Bugün sekmesinin mesajı: ilk uyan kural kazanır.
  static CoachMessage today(JourneyCoachState s) {
    final focus = FocusArg(s.plan.week[s.day % s.plan.week.length]);
    final phase = s.plan.phaseAt(s.week).phase;
    final gap = s.daysSinceLast;

    if (s.index == 0 && s.lastJourneyAt == null) {
      return s.checkpointDue ? CoachMessage(CoachMsg.welcomeTest, [focus]) : CoachMessage(CoachMsg.welcome, [focus, NumArg(s.minutes)]);
    }
    if (gap != null && gap >= longComebackDays) return const CoachMessage(CoachMsg.comebackLong);
    if (gap != null && gap >= comebackDays) return CoachMessage(CoachMsg.comeback, [focus]);

    if (s.checkpointDue && s.week > 0) {
      final b = s.baseline;
      final ref = b == null ? null : testsFor(s.plan.primary).where((t) => b.values.containsKey(t)).firstOrNull;
      if (ref != null) return CoachMessage(CoachMsg.checkpointDueRef, [NumArg(s.week + 1), TestArg(ref), TestValueArg(ref, b!.values[ref]!)]);
      return CoachMessage(CoachMsg.checkpointDue, [NumArg(s.week + 1)]);
    }

    final improved = _bestImprovement(s);
    if (improved != null) {
      final d = improved;
      return d.percent != null
          ? CoachMessage(CoachMsg.improved, [TestArg(d.test), TestValueArg(d.test, d.from), TestValueArg(d.test, d.to), NumArg(d.percent!)])
          : CoachMessage(CoachMsg.improvedNoPct, [TestArg(d.test), TestValueArg(d.test, d.from), TestValueArg(d.test, d.to)]);
    }

    if (s.day == 0 && s.week > 0 && !s.sessionToday) {
      final span = s.plan.phaseAt(s.week);
      if (span.startWeek == s.week) {
        return span.phase == JourneyPhase.maintenance
            ? const CoachMessage(CoachMsg.maintenanceStart)
            : CoachMessage(CoachMsg.phaseStart, [PhaseArg(span.phase), PhaseDescArg(span.phase)]);
      }
    }

    if (s.sessionToday) {
      return s.sessionsThisWeek >= s.weekGoal && s.weekGoal > 0
          ? CoachMessage(CoachMsg.weekDoneToday, [NumArg(s.sessionsThisWeek), NumArg(s.weekGoal)])
          : const CoachMessage(CoachMsg.doneToday);
    }

    final lastJ = s.lastJourneyAt;
    final recentJourney = lastJ != null && daysBetween(lastJ, s.now) <= 3;
    if (recentJourney && s.lastJourneyEffort == 'hard') return CoachMessage(CoachMsg.effortHard, [focus]);
    if (recentJourney && s.lastJourneyEffort == 'easy') return CoachMessage(CoachMsg.effortEasy, [focus]);

    if (s.plan.isRecoveryWeek(s.week) && s.day == 0) return const CoachMessage(CoachMsg.recoveryWeek);

    if (gap != null && gap >= 3 && s.sessionsThisWeek < s.weekGoal) return CoachMessage(CoachMsg.missed, [NumArg(gap), focus]);

    if (s.now.weekday == DateTime.sunday && s.sessionsThisWeek > 0) {
      return CoachMessage(CoachMsg.sundaySummary, [NumArg(s.sessionsThisWeek), NumArg(s.minutesThisWeek), NumArg(s.week + 1)]);
    }

    if (s.plan.isRecoveryWeek(s.week)) return const CoachMessage(CoachMsg.recoveryWeek);

    if (s.streakWeeks >= 2) return CoachMessage(CoachMsg.streak, [NumArg(s.streakWeeks), focus]);

    return CoachMessage(CoachMsg.today, [focus, NumArg(s.minutes), NumArg(s.week + 1), PhaseArg(phase)]);
  }

  /// Son kontrol noktası 3 gün içindeyse başlangıca göre en büyük iyileşme.
  static CheckDelta? _bestImprovement(JourneyCoachState s) {
    final b = s.baseline;
    final l = s.latest;
    if (b == null || l == null || identical(b, l) || l.at == b.at) return null;
    if (s.now.difference(l.at).inDays > 3) return null;
    final ds = Checkpoints.compare(b, l).where((d) => d.improved).toList();
    if (ds.isEmpty) return null;
    ds.sort((x, y) => (y.percent ?? 0).compareTo(x.percent ?? 0));
    return ds.first;
  }

  /// Yolculuk seansı bittiğinde: [newIndex] bu seanstan sonraki sıradaki seans.
  /// [weekLeft]: takvim haftasında hedefe kalan seans; verilmezse plan haftasından sayılır.
  static CoachMessage afterSession(JourneyPlan plan, int newIndex, {int? weekLeft}) {
    final days = plan.week.length;
    final week = newIndex ~/ days;
    final day = newIndex % days;
    if (day == 0 && week > 0) {
      final prev = plan.phaseAt(week - 1).phase;
      final next = plan.phaseAt(week).phase;
      if (prev != next) {
        if (next == JourneyPhase.maintenance) return const CoachMessage(CoachMsg.journeyDone);
        return CoachMessage(CoachMsg.phaseDone, [PhaseArg(prev), PhaseArg(next), PhaseDescArg(next)]);
      }
      if (plan.isCheckpointWeek(week)) return CoachMessage(CoachMsg.weekDoneCheckpoint, [NumArg(week), NumArg(week + 1)]);
      if (plan.isRecoveryWeek(week)) return CoachMessage(CoachMsg.weekDoneRecovery, [NumArg(week), NumArg(week + 1)]);
      return CoachMessage(CoachMsg.weekDone, [NumArg(week), NumArg(week + 1)]);
    }
    final left = weekLeft ?? days - day, next = FocusArg(plan.week[day]);
    if (left <= 0) return CoachMessage(CoachMsg.nextUp, [next]);
    return left == 1 ? CoachMessage(CoachMsg.remainingOne, [next]) : CoachMessage(CoachMsg.remaining, [NumArg(left), next]);
  }
}
