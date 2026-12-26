import '../../../core/calendar.dart';
import 'body_state.dart';
import '../domain/body_models.dart';
import '../domain/checkpoint.dart';

/// "Neler kazanacaksın" aşamaları: düzenli devam eden çoğu kişinin fark
/// ettikleri. Sonuç garantisi değildir (iddia politikası).
enum GainStage { early, middle, late }

abstract final class Gains {
  /// Haftaya göre aşama: 0–1 erken, 2–5 orta, 6+ geç.
  static GainStage stageFor(int week) => week < 2 ? GainStage.early : (week < 6 ? GainStage.middle : GainStage.late);

  /// Metin anahtarı: `ev.gain.<goal>.<stage>`.
  static String key(Goal g, GainStage s) => 'ev.gain.${g.name}.${s.name}';
  static String stageLabel(GainStage s) => 'ev.gain.stage.${s.name}';

  /// Başlangıçtan beri en çok gelişen test (varsa).
  static CheckDelta? bestImprovement(List<CheckpointResult> results) {
    final base = Checkpoints.baseline(results);
    final last = Checkpoints.latest(results);
    if (base == null || last == null || identical(base, last) || !last.at.isAfter(base.at)) return null;
    final improved = Checkpoints.compare(base, last).where((d) => d.improved).toList()
      ..sort((a, b) => (b.percent ?? 0).compareTo(a.percent ?? 0));
    return improved.isEmpty ? null : improved.first;
  }
}

/// Rozetler: geçmişten hesaplanır, ayrıca saklanmaz.
enum Milestone { first, three, firstWeek, ten, minutes100, streak3, firstStop, checkpoint, improved, mind5, twentyFive, fifty }

class MilestoneState {
  final Milestone m;
  final int current;
  final int target;
  const MilestoneState(this.m, this.current, this.target);
  bool get done => current >= target;
  double get ratio => target == 0 ? 1 : (current / target).clamp(0, 1).toDouble();
}

abstract final class Milestones {
  static List<MilestoneState> evaluate(BodyProgress p, {required int weeklyGoal, required int journeyDays, DateTime? now}) {
    final t = now ?? DateTime.now();
    final body = p.history.where((r) => !r.isMind).toList();
    final mind = p.history.where((r) => r.isMind).length;
    // "100 dakika hareket": yalnız antrenman dakikası (nefes eklenmez, UX V2 · D6).
    final minutes = p.bodyMinutes;
    final goal = weeklyGoal.clamp(1, 7);
    // Hedefin tutturulduğu en az bir hafta var mı?
    final weeks = <DateTime, int>{};
    for (final r in body.where((r) => !r.isBreak)) {
      final w = BodyProgress.weekStart(r.at);
      weeks[w] = (weeks[w] ?? 0) + 1;
    }
    final bestWeek = weeks.values.fold<int>(0, (a, b) => a > b ? a : b);
    final journeyWeeks = p.onJourney && journeyDays > 0 ? p.journeyIndex ~/ journeyDays : 0;
    final improved = Gains.bestImprovement(p.checkpoints) != null;
    return [
      MilestoneState(Milestone.first, body.where((r) => r.full).length, 1), // "İlk seansını tamamla"
      MilestoneState(Milestone.three, body.length, 3),
      MilestoneState(Milestone.firstWeek, bestWeek.clamp(0, goal), goal),
      MilestoneState(Milestone.ten, body.length, 10),
      MilestoneState(Milestone.minutes100, minutes, 100),
      MilestoneState(Milestone.streak3, p.weeksStreak(goal, t), 3),
      MilestoneState(Milestone.firstStop, journeyWeeks, 4),
      MilestoneState(Milestone.checkpoint, p.checkpoints.isEmpty ? 0 : 1, 1),
      MilestoneState(Milestone.improved, improved ? 1 : 0, 1),
      MilestoneState(Milestone.mind5, mind, 5),
      MilestoneState(Milestone.twentyFive, body.length, 25),
      MilestoneState(Milestone.fifty, body.length, 50),
    ];
  }

  static Set<Milestone> earned(List<MilestoneState> s) => {for (final x in s) if (x.done) x.m};
}

/// Geçen haftanın özeti (Bugün'de hafta başında).
class WeekRecap {
  final int sessions;
  final int minutes;
  final int previousSessions;
  final bool goalMet;
  const WeekRecap({required this.sessions, required this.minutes, required this.previousSessions, required this.goalMet});

  /// Pazartesi–Çarşamba ve geçen hafta en az bir seans varsa.
  static WeekRecap? of(BodyProgress p, {required int weeklyGoal, DateTime? now}) {
    final t = now ?? DateTime.now();
    if (t.weekday > 3) return null;
    final last = addDays(BodyProgress.weekStart(t), -7);
    final rs = p.inWeek(last);
    if (rs.isEmpty) return null;
    final prev = p.inWeek(addDays(last, -7)).length;
    return WeekRecap(
      sessions: rs.length,
      minutes: (rs.fold<int>(0, (s, r) => s + r.seconds) / 60).round(),
      previousSessions: prev,
      goalMet: rs.length >= weeklyGoal && weeklyGoal > 0,
    );
  }
}
