/// Journey dışında gerçekten yapılan çalışmanın plana etkisi (K-54): Body seansları, hazır
/// programlar ve tek hareketler.
///
/// Yalnız kayıttan okunur, ayrıca saklanmaz: düzeltilen kayıt yeni hâliyle, silinen kayıt hiç
/// sayılmaz. Isınma, deneme seti, mola ve nefes zaten çalışma seti değildir ([setShare]).
library;

import '../../../../core/calendar.dart';
import '../body_models.dart';
import 'clinical_rules.dart';
import 'engine.dart';
import 'performance.dart';
import 'recovery.dart';
import 'volume.dart';

class OtherWork {
  final JourneyHistory _h;
  final DateTime _now;

  /// Plan dışındaki gerçek kuvvet çalışması, eskiden yeniye.
  final List<(ExerciseLog, Exercise)> _off;

  /// Grup → son 7 günde yapılan çalışma seti: bütün akışlar ([week]) ve yalnız plan dışı ([extra]).
  final Map<String, double> week, extra;

  const OtherWork._(this._h, this._now, this._off, this.week, this.extra);

  /// Haftalık üst sınırın baktığı takvim günü sayısı (bugün dahil).
  static const loadDays = 7;

  /// Bir günün kuvvet çalışması sayılması için gereken gerçek set.
  static const minSets = 2;

  /// Plan dışında kuvvet çalışması yoksa null: plan bugüne kadarki gibi kurulur.
  static OtherWork? of(JourneyHistory h, Map<String, Exercise> exercises, DateTime now) {
    if (!h.sharedLoad || h.elsewhere.isEmpty) return null;
    final off = <(ExerciseLog, Exercise)>[], seen = <String>{};
    final week = <String, double>{}, extra = <String, double>{};
    void add(ExerciseLog l, Exercise e) {
      final ago = daysBetween(l.at, now);
      if (ago < 0 || ago >= loadDays) return;
      setShare(e).forEach((g, w) {
        week[g] = (week[g] ?? 0) + w * setsOf(l);
        if (l.offPlan) extra[g] = (extra[g] ?? 0) + w * setsOf(l);
      });
    }

    for (final l in h.elsewhere.values.expand((x) => x)) {
      final e = exercises[l.exerciseId];
      if (e == null || l.at.isAfter(now) || setsOf(l) == 0 || setShare(e).isEmpty || !seen.add(l.key)) continue;
      off.add((l, e));
      add(l, e);
    }
    if (off.isEmpty) return null;
    for (final l in h.log) {
      final e = exercises[l.exerciseId];
      if (e != null && !l.at.isAfter(now) && seen.add(l.key)) add(l, e);
    }
    off.sort((a, b) => a.$1.at.compareTo(b.$1.at));
    return OtherWork._(h, now, off, week, extra);
  }

  /// Gerçekten yapılan set. Tekrarı bilinmeyen set sayılmaz; planın kendi seansında tempoyla akan
  /// hareketin setleri tek tek yazılmaz, orada yapılan set sayısı kullanılır.
  static int setsOf(ExerciseLog l) => l.sets.isEmpty ? (l.offPlan ? 0 : l.setsDone) : l.sets.where((s) => s.verified).length;

  /// Kuvvet çalışılan günler; [of] verilirse yalnız ona uyan hareketlerle.
  List<DateTime> days([bool Function(ExerciseLog l, Exercise e)? of]) {
    final sets = <DateTime, int>{};
    for (final (l, e) in _off) {
      if (of == null || of(l, e)) sets.update(dayOf(l.at), (n) => n + setsOf(l), ifAbsent: () => setsOf(l));
    }
    return [for (final d in sets.entries) if (d.value >= minSets) d.key];
  }

  /// [e] için ara sonrası hafifletme. İki haftadan kısa arayı aynı bölgenin çalışılması kapatır;
  /// daha uzun arada yalnız o hareketin kendisi (aynısı ya da ailedeki daha zoru) sayılır: kol
  /// çalışan kişi, uzun süredir yapmadığı squat'a yine hafif döner.
  Comeback comebackFor(Exercise e) {
    final own = comebackOf(_h.sessions, _now);
    if (own.gap == 0) return own;
    final same = comebackOf(_h.sessions, _now, days((l, x) => _comparable(l, x, e)));
    if (same.gap >= ClinicalRules.gapMedium) return same;
    final main = mainGroups(e);
    return comebackOf(_h.sessions, _now, days(main.isEmpty ? null : (l, x) => mainGroups(x).any(main.contains)));
  }

  /// Plandakinden daha hafif ya da daha kolay yapılan çalışma o harekete dönüş sayılmaz.
  bool _comparable(ExerciseLog l, Exercise x, Exercise e) {
    if (l.discomfort) return false;
    if (x.id != e.id) return x.family != null && x.family == e.family && x.level > e.level;
    final kg = [for (final p in _h.log) if (p.exerciseId == e.id) p.workKg].nonNulls.lastOrNull;
    return kg == null || (l.workKg ?? 0) >= kg - 0.01;
  }
}
