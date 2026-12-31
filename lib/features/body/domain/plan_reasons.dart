import 'body_models.dart';
import 'journey_v2/engine.dart';
import 'session_builder.dart';

/// "Cevapların planını böyle şekillendirdi" satırının türü.
enum PlanWhy { goal, focus, time, days, experience, careful, noGear, gear, preference }

/// Kullanıcının bir cevabı ve bunun plandaki GERÇEK karşılığı. Metin değil
/// veri taşır; ekrana yazılan her sayı motorun kurduğu seanstan hesaplanır.
class PlanReason {
  final PlanWhy why;

  /// Hareket sayısı (ekipman, tercih) ya da hafta / dakika.
  final int count;
  final Equipment? gear;
  final MovementPreference? pref;
  const PlanReason(this.why, {this.count = 0, this.gear, this.pref});

  @override
  String toString() => 'PlanReason(${why.name}, $count, ${gear?.name ?? pref?.name ?? ''})';
}

/// Cevaplardan plana giden satırlar. [build], aynı kullanıcı için ilk seansı
/// kurar; bir tercihin etkisi, o tercih olmadan kurulan seansla karşılaştırılarak
/// bulunur (tahmin edilmez). Planda karşılığı olmayan ekipman için satır yazılmaz.
List<PlanReason> planReasons({
  required JourneyUser user,
  required BuiltSession first,
  required BuiltSession Function(JourneyUser) build,
  required int foundationWeeks,
  required bool careful,
}) {
  final moves = {for (final i in first.items) i.exercise.id: i.exercise};
  final out = <PlanReason>[
    const PlanReason(PlanWhy.goal),
    if (user.focus.isNotEmpty) PlanReason(PlanWhy.focus, count: user.focus.length),
    PlanReason(PlanWhy.time, count: first.totalMinutes),
    PlanReason(PlanWhy.days, count: user.daysPerWeek),
    if (foundationWeeks > 0) PlanReason(PlanWhy.experience, count: foundationWeeks),
    if (careful) const PlanReason(PlanWhy.careful),
  ];

  final owned = user.equipment.where((e) => e != Equipment.none).toList();
  if (owned.isEmpty) {
    if (moves.values.every((e) => e.equipment.every((q) => q == Equipment.none || q == Equipment.wall))) {
      out.add(const PlanReason(PlanWhy.noGear));
    }
  } else {
    for (final g in owned) {
      final n = moves.values.where((e) => e.equipment.contains(g)).length;
      if (n > 0) out.add(PlanReason(PlanWhy.gear, count: n, gear: g));
    }
  }

  for (final p in user.preferences) {
    final without = build(user.without(p));
    final ids = without.items.map((i) => i.exercise.id).toSet();
    final changed = moves.keys.where((id) => !ids.contains(id)).length;
    if (changed > 0) {
      out.add(PlanReason(PlanWhy.preference, count: changed, pref: p));
    } else if (moves.values.every((e) => !e.avoidFor.contains(p))) {
      out.add(PlanReason(PlanWhy.preference, pref: p));
    }
  }
  return out;
}

extension on JourneyUser {
  JourneyUser without(MovementPreference p) => JourneyUser(
    goals: goals,
    experience: experience,
    activeDays: activeDays,
    minutes: minutes,
    daysPerWeek: daysPerWeek,
    equipment: equipment,
    preferences: {...preferences}..remove(p),
    weightKg: weightKg,
    targetWeightKg: targetWeightKg,
    focus: focus,
  );
}
