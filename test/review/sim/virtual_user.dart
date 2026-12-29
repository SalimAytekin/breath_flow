// Sanal kullanıcı ve senaryolar (plan §7.3). SİMÜLASYONDUR: gerçek kullanıcı
// davranışını değil, sabit ve tohumsuz bir kapasite modelini temsil eder.
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/readiness.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';

import '../fixtures/audit_profiles.dart';

/// Senaryo: geri bildirim biçimi, aralar, kaçırılan günler, günlük uyarlama.
class Scenario {
  final String id, label;

  /// Zorla verilen seans/hareket zorluğu (null: kapasite modeli).
  final ItemEffort? forcedEffort;

  /// Hedefi hiç tamamlayamaz: her sette onda biri (en az bir tekrar) eksik kalır.
  final bool fallsShort;

  /// seans sırası → o seanstan önce eklenecek ara (gün).
  final Map<int, int> gaps;

  /// Planlanan günlerin yarısını kaçırır.
  final bool skipsHalf;

  /// seans sırası → günün uyarlaması.
  final Readiness Function(int index)? readiness;

  /// İlk seanstan sonra en sık gelen ana hareketi kalıcı olarak dışlar.
  final bool excludesTop;

  const Scenario(this.id, this.label, {this.forcedEffort, this.fallsShort = false, this.gaps = const {}, this.skipsHalf = false, this.readiness, this.excludesTop = false});
}

final scenarios = <Scenario>[
  const Scenario('S1', 'Sadık kullanıcı, kapasite modeline göre geri bildirim'),
  const Scenario('S2', 'Hep "kolay"', forcedEffort: ItemEffort.easy),
  const Scenario('S3', 'Hep "zor"', forcedEffort: ItemEffort.hard),
  const Scenario('S4', '10, 20 ve 35 günlük aralar', gaps: {6: 10, 14: 20, 22: 35}),
  const Scenario('S5', 'Planlı günlerin yarısını kaçırır', skipsHalf: true),
  const Scenario('S6', 'En sık hareketi kalıcı olarak dışlar', excludesTop: true),
  Scenario('S7', 'Haftada bir düşük enerji, bir kısa süre',
      readiness: (i) => i % 3 == 1 ? const Readiness(energy: Energy.low) : (i % 3 == 2 ? const Readiness(minutes: 10) : Readiness.normal)),
];

class VirtualUser {
  final Profile p;
  final Map<String, int> _exposures = {};
  VirtualUser(this.p);

  double get _fitness {
    final base = switch (p.exp) { Experience.newcomer => 0.8, Experience.returning => 1.0, Experience.regular => 1.3 };
    return base + 0.08 * p.activeDays;
  }

  /// Bir set için yapabileceği tekrar/saniye.
  double capacity(Exercise e) {
    final lf = const [1.35, 1.0, 0.75][e.level.clamp(1, 3) - 1];
    final n = _exposures[e.id] ?? 0;
    final growth = 1 + (0.02 * n).clamp(0, 0.6);
    return e.dosage.amount * _fitness * lf * growth;
  }

  ExerciseLog perform(BuiltItem it, int index, DateTime at, {ItemEffort? forced, bool short = false, bool lowEnergy = false, double? loadKg, String? family}) {
    final cap = capacity(it.exercise);
    final target = it.dosage.amount;
    // Zorla "kolay" denilen senaryoda hedef tamamlanır: yarım bırakıp kolay demek çelişkidir.
    final able = target <= cap || forced == ItemEffort.easy ? target : cap.floor().clamp(1, target);
    final done = short && able >= target ? (target * 0.9).floor().clamp(1, target) : able;
    final ratio = target / cap;
    final effort = forced ?? (ratio < 0.75 ? ItemEffort.easy : (ratio > 1.0 ? ItemEffort.hard : ItemEffort.right));
    _exposures[it.exercise.id] = (_exposures[it.exercise.id] ?? 0) + 1;
    return ExerciseLog(
      exerciseId: it.exercise.id,
      family: family,
      at: at,
      index: index,
      setsPlanned: it.sets,
      setsDone: it.sets,
      target: target,
      done: done,
      timed: it.dosage.type == DosageType.time,
      loadKg: loadKg,
      effort: effort,
      lowEnergy: lowEnergy,
    );
  }
}

class SimStep {
  final DateTime at;
  final int index;
  final JourneySession session;
  final List<ExerciseLog> logs;
  final ItemEffort effort;
  final Readiness today;
  const SimStep(this.at, this.index, this.session, this.logs, this.effort, this.today);
}

/// [weeks] haftalık simülasyon. Yolculuk 2026-01-05 Pazartesi başlar.
List<SimStep> simulate(JourneyEngine engine, Profile p, Scenario sc, {int weeks = 12}) {
  final vu = VirtualUser(p);
  final user = p.user;
  final days = JourneyPlanner.defaultWeekdays(p.days);
  var h = JourneyHistory(startedAt: DateTime(2026, 1, 5));
  final out = <SimStep>[];
  var date = DateTime(2026, 1, 5);
  var index = 0;
  var planned = 0;
  final total = weeks * days.length;
  final counts = <String, int>{};
  while (index < total && out.length < total * 2) {
    if (!days.contains(date.weekday)) {
      date = date.add(const Duration(days: 1));
      continue;
    }
    planned++;
    if (sc.skipsHalf && planned.isEven) {
      date = date.add(const Duration(days: 1));
      continue;
    }
    final gap = sc.gaps[index];
    if (gap != null && (out.isEmpty || out.last.index != index)) {
      date = date.add(Duration(days: gap));
      while (!days.contains(date.weekday)) {
        date = date.add(const Duration(days: 1));
      }
    }
    final today = sc.readiness?.call(index) ?? Readiness.normal;
    final s = engine.session(user, h, index, today: today, now: date);
    final logs = <ExerciseLog>[];
    for (final it in s.built.block(BlockKind.main)) {
      final info = s.infoFor(it.exercise.id);
      logs.add(vu.perform(it, index, date, forced: sc.forcedEffort, short: sc.fallsShort, lowEnergy: today.energy == Energy.low, loadKg: info?.loadKg, family: info?.family ?? it.exercise.family));
      counts[it.exercise.id] = (counts[it.exercise.id] ?? 0) + 1;
    }
    final effort = sc.forcedEffort ?? _sessionEffort(logs);
    out.add(SimStep(date, index, s, logs, effort, today));
    var prefs = h.prefs;
    if (sc.excludesTop && index == 0 && counts.isNotEmpty) {
      final top = (counts.entries.toList()..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key))).first.key;
      prefs = prefs.copyWith(excluded: {...prefs.excluded, top});
    }
    h = h.copyWith(
      sessions: [...h.sessions, SessionOutcome(at: date, index: index, effort: effort)],
      log: [...h.log, ...logs],
      prefs: prefs,
    );
    index++;
    date = date.add(const Duration(days: 1));
  }
  return out;
}

ItemEffort _sessionEffort(List<ExerciseLog> logs) {
  if (logs.any((l) => l.effort == ItemEffort.hard)) return ItemEffort.hard;
  final easy = logs.where((l) => l.effort == ItemEffort.easy).length;
  return logs.isNotEmpty && easy * 2 >= logs.length ? ItemEffort.easy : ItemEffort.right;
}
