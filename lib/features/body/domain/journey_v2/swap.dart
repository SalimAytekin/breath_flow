/// Hareket değiştirme: seçenek, kapsam ve seansa uygulama (plan §4.13).
///
/// Değiştirilen hareketin dozu eskisinden kopyalanmaz: [SwapOption.dose] yeni
/// hareket ve yuvanın rolüne göre motor tarafından yeniden hesaplanır. Seçilen
/// süre aşılırsa önce hedef aralığın altına, sonra set azalır; hareket sayısı
/// değişmez. Güvenli seçenek yoksa yuva zorla doldurulmaz (atlanır).
library;

import '../body_models.dart';
import '../session_builder.dart';
import 'day_types.dart';
import 'dose.dart';
import 'engine.dart';
import 'performance.dart';

class SwapOption {
  final Exercise exercise;
  final double score;
  final Dose dose;
  final Role role;

  /// Neden önerildi: muscles, pattern, family, moreOften.
  final List<String> reasons;
  const SwapOption(this.exercise, this.score, this.dose, this.role, this.reasons);
}

/// Kullanıcının seçtiği kapsam.
enum SwapScope {
  /// Yalnızca bu seans.
  today,

  /// Bundan sonra bu hareketin yerine yenisi.
  prefer,

  /// Yeni hareketi daha sık göster (bugün de kullan).
  moreOften,

  /// Eski hareketi gelecek programlardan kaldır (bugün yenisiyle).
  remove,
}

/// Önerilen ilk seçenek sayısı ("Tüm uygun hareketleri gör" hepsini gösterir).
const swapTopCount = 5;

/// [s] içinde [fromId]'yi [o] ile değiştirir. [limitSeconds] aşılırsa doz kısılır.
JourneySession applySwap(JourneySession s, String fromId, SwapOption o, {required int limitSeconds}) {
  final items = List.of(s.built.items);
  final i = items.indexWhere((x) => x.exercise.id == fromId);
  if (i < 0) return s;
  final old = items[i];
  // Orijinal harekete geri dönülürse "yerine" notu kalkar.
  final origin = old.adaptedFrom ?? old.exercise;
  final from = origin.id == o.exercise.id ? null : origin;
  var dose = o.dose;
  BuiltItem make(Dose d) => BuiltItem(
        exercise: o.exercise,
        block: old.block,
        sets: d.sets,
        dosage: d.dosageOf(o.exercise),
        restSeconds: d.rest,
        adaptedFrom: from,
      );
  items[i] = make(dose);
  if (SessionBuilder.durationOf(items) > limitSeconds && dose.target > dose.lo) {
    dose = dose.copyWith(target: dose.lo);
    items[i] = make(dose);
  }
  while (SessionBuilder.durationOf(items) > limitSeconds && dose.sets > 1) {
    dose = Dose(sets: dose.sets - 1, lo: dose.lo, hi: dose.hi, target: dose.target, timed: dose.timed, rest: dose.rest);
    items[i] = make(dose);
  }
  final oldInfo = s.infoFor(fromId);
  final info = [
    for (final x in s.info)
      if (x.exerciseId == fromId)
        ItemInfo(
          exerciseId: o.exercise.id,
          role: o.role.name,
          family: o.exercise.family,
          goal: oldInfo?.goal,
          min: dose.lo,
          max: dose.hi,
          slot: x.slot,
        )
      else
        x,
  ];
  return _withItems(s, items, info);
}

/// Hareketi bu seanstan çıkarır (atla / güvenli seçenek yok).
JourneySession removeFromSession(JourneySession s, String id) => _withItems(
      s,
      [for (final x in s.built.items) if (x.exercise.id != id) x],
      [for (final x in s.info) if (x.exerciseId != id) x],
    );

JourneySession _withItems(JourneySession s, List<BuiltItem> items, List<ItemInfo> info) => JourneySession(
      built: BuiltSession(
          programId: s.built.programId,
          sessionIndex: s.built.sessionIndex,
          title: s.built.title,
          items: items,
          removedCount: s.built.removedCount),
      week: s.week,
      day: s.day,
      title: s.title,
      info: info,
      notes: s.notes,
      deload: s.deload,
      countsForProgression: s.countsForProgression,
      blockedReason: s.blockedReason,
    );

/// Kapsamın kalıcı tercihlere etkisi ([SwapScope.today] değiştirmez).
ExercisePrefs prefsAfterSwap(ExercisePrefs p, Exercise from, Exercise to, SwapScope scope, DateTime now) => switch (scope) {
      SwapScope.today => p,
      SwapScope.prefer => p.copyWith(
          preferred: {...p.preferred, if (from.family != null) from.family!: to.id},
          excluded: {...p.excluded}..remove(to.id),
          at: now),
      SwapScope.moreOften => p.copyWith(moreOften: {...p.moreOften, to.id}, excluded: {...p.excluded}..remove(to.id), at: now),
      SwapScope.remove => p.copyWith(
          excluded: {...p.excluded, from.id},
          preferred: {
            for (final e in p.preferred.entries)
              if (e.value != from.id) e.key: e.value
          },
          moreOften: {...p.moreOften}..remove(from.id),
          at: now),
    };

/// "Tercihlerimi sıfırla".
ExercisePrefs resetPrefs(DateTime now) => ExercisePrefs(at: now);
