import 'body_models.dart';
import 'journey_v2/performance.dart';
import 'journey_v2/volume.dart' show setShare;
import 'set_tracking.dart';

/// Hareketlerdeki gelişim: "kaçken kaç oldu". Yalnız kişinin kendi set
/// kayıtlarından hesaplanır; ekran ve depolama bilmez.

/// Ağırlık ve tekrarı tek ölçekte karşılaştırır (Epley: ağırlık × (1 + tekrar/30)).
/// Vücut ağırlığıyla yapılanda ağırlık 1 sayılır. Yalnız sıralama ve grafik içindir;
/// ekranda sayı olarak yazılmaz.
double strengthOf(SetResult s) => (s.kg ?? 1) * (1 + s.amount / 30);

/// Bir hareketin tek antrenmandaki setleri.
class MovePoint {
  final DateTime at;
  final List<SetResult> sets;
  final RepStyle style;
  final bool timed;

  /// O günün en iyi seti. Ağırlık yazılan setler varsa yalnız onların arasından.
  final SetResult top;

  /// O güne kadarki bütün setlerini geçti mi (ilk kayıt rekor sayılmaz).
  final bool record;
  const MovePoint({required this.at, required this.sets, required this.style, required this.timed, required this.top, required this.record});
}

/// Bir setten ötekine değişen şey: ağırlık değiştiyse kilo, değilse tekrar ya da saniye.
class SetChange {
  final double value;
  final bool isKg;
  const SetChange(this.value, {required this.isKg});

  factory SetChange.between(SetResult from, SetResult to) =>
      from.kg != null && to.kg != null && from.kg != to.kg
          ? SetChange(to.kg! - from.kg!, isKg: true)
          : SetChange((to.amount - from.amount).toDouble(), isKg: false);
}

/// "Geçmişteki sen": bugünkü setin yarıştığı sayılar. Yalnız aynı biçimde yapılmış
/// (yavaş ya da beklemeli tekrar normal tekrarla yarışmaz), ağırlığı da onun gibi
/// yazılmış ya da yazılmamış, dambıl sayısı farklı olmayan ve tekrarı bilinen setlere bakar.
class SetRace {
  /// Geçen seferki aynı set; o kadar set yapılmadıysa sonuncusu.
  final SetResult last;

  /// Geçen seferin en iyi seti ve bugüne kadarki en iyi set.
  final SetResult lastTop, best;
  final DateTime at;
  const SetRace({required this.last, required this.lastTop, required this.best, required this.at});

  /// [before]: bugünden önceki kayıtlar, eskiden yeniye.
  static SetRace? of(
    Iterable<ExerciseLog> before,
    String exerciseId, {
    int set = 0,
    required RepStyle style,
    required bool timed,
    required bool loaded,
    int? dumbbells,
  }) {
    ExerciseLog? log;
    SetResult? best;
    List<SetResult> comparable(ExerciseLog l) => [
      for (final s in l.sets)
        if (s.verified && (s.kg != null) == loaded && sameDumbbells(s.dumbbells, dumbbells)) s,
    ];
    for (final l in before) {
      if (l.exerciseId != exerciseId || l.skipped || l.discomfort || l.style != style || l.timed != timed) continue;
      final sets = comparable(l);
      if (sets.isEmpty) continue;
      log = l;
      best = strongest([if (best != null) best, ...sets]);
    }
    if (log == null) return null;
    final sets = comparable(log);
    return SetRace(last: sets[set.clamp(0, sets.length - 1)], lastTop: strongest(sets), best: best!, at: log.at);
  }

  /// En güçlü set; eşitse ilki.
  static SetResult strongest(List<SetResult> s) => s.reduce((a, b) => strengthOf(b) > strengthOf(a) ? b : a);

  /// [now] bir şeyi geçti mi: önce rekor ([earlier]: aynı antrenmanın önceki setleri de
  /// geçilmiş olmalı), değilse [from] (geçen seferin aynı seti). Geçmediyse null:
  /// kötü gün söylenmez.
  SetWin? win(SetResult now, {Iterable<SetResult> earlier = const [], SetResult? from}) {
    if (!now.verified) return null;
    final top = strongest([best, ...earlier.where((s) => s.verified && (s.kg != null) == (now.kg != null) && sameDumbbells(s.dumbbells, now.dumbbells))]);
    if (strengthOf(now) > strengthOf(top)) return SetWin(top, now, record: true);
    final rival = from ?? last;
    if (strengthOf(now) > strengthOf(rival) && SetChange.between(rival, now).value > 0) return SetWin(rival, now, record: false);
    return null;
  }
}

/// Geçilen sayı: [from] → [to].
class SetWin {
  final SetResult from, to;

  /// Bugüne kadarki bütün setlerini geçti.
  final bool record;
  const SetWin(this.from, this.to, {required this.record});

  /// Artan kilo ya da tekrar. Daha hafif ağırlıkla çok daha fazla tekrar da rekor
  /// olabilir; o zaman söylenecek tek bir artış yoktur (null).
  SetChange? get change {
    final c = SetChange.between(from, to);
    return c.value > 0 ? c : null;
  }
}

/// Antrenmanın geçtikleri: rekorlar önce, sonra geçen seferi geçenler; oranı büyük
/// olan önce. [logs] bugünün kayıtları, [before] ondan öncekiler.
List<(ExerciseLog, SetWin)> sessionWins(Iterable<ExerciseLog> logs, Iterable<ExerciseLog> before, Map<String, Exercise> library) {
  final out = <(ExerciseLog, SetWin)>[];
  for (final l in logs) {
    final e = library[l.exerciseId];
    final sets = l.sets.where((s) => s.verified).toList();
    if (e == null || sets.isEmpty || l.skipped || l.discomfort || isGuided(e)) continue;
    final withKg = sets.where((s) => s.kg != null).toList(), top = SetRace.strongest(withKg.isEmpty ? sets : withKg);
    final race = SetRace.of(before, l.exerciseId, style: l.style, timed: l.timed, loaded: top.kg != null, dumbbells: top.dumbbells);
    if (race?.win(top, from: race.lastTop) case final w?) out.add((l, w));
  }
  double gain(SetWin w) => strengthOf(w.to) / strengthOf(w.from);
  out.sort((a, b) => a.$2.record != b.$2.record ? (a.$2.record ? -1 : 1) : gain(b.$2).compareTo(gain(a.$2)));
  // Aynı hareket iki kez yapıldıysa yalnız iyisi.
  final seen = <String>{};
  return out.where((w) => seen.add(w.$1.exerciseId)).toList();
}

/// Tek hareketin gidişi.
class MoveTrend {
  final Exercise exercise;

  /// Bütün kayıtlar, eskiden yeniye.
  final List<MovePoint> all;

  /// Karşılaştırılabilen kayıtlar: bugünkü biçimde (yavaş ya da beklemeli tekrar normal
  /// tekrarla kıyaslanmaz), ağırlık yazılan harekette ağırlığı yazılmış ve dambıl
  /// sayısı farklı olmayanlar.
  final List<MovePoint> points;
  MoveTrend._(this.exercise, this.all, this.points);

  bool get loaded => points.last.top.kg != null;
  bool get timed => points.last.timed;
  RepStyle get style => points.last.style;

  /// Başladığı gün.
  SetResult get first => points.first.top;

  /// Bugünkü hali: son üç antrenmanın en iyisi. Tek kötü gün gelişimi silmez,
  /// aylar önceki tek iyi gün de bugün gibi görünmez.
  SetResult get now => _best(points.skip(points.length < 3 ? 0 : points.length - 3)).top;

  /// En iyi günü; eşitse ilki.
  MovePoint get best => _best(points);

  static MovePoint _best(Iterable<MovePoint> p) => p.reduce((a, b) => strengthOf(b.top) > strengthOf(a.top) ? b : a);

  SetChange get change => SetChange.between(first, now);

  /// Başlangıca göre gelişim oranı (0,2: beşte bir daha güçlü).
  double get gain => strengthOf(now) / strengthOf(first) - 1;

  /// Gerçek bir gelişim mi: en az üç kayıt, ilk kayıtla son kayıt arasında bir hafta,
  /// daha iyi bir set ve düşmemiş ağırlık. Bir iki günlük oynama gelişim sayılmaz.
  bool get improved =>
      points.length >= 3 &&
      points.last.at.difference(points.first.at).inDays >= 7 &&
      gain > 0 &&
      change.value > 0;

  /// Son üç haftada yapıldı mı (bugünkü programın parçası).
  bool isCurrent(DateTime now) => now.difference(all.last.at).inDays < currentDays;
  static const currentDays = 21;

  /// Gerçek seti yazılmış her hareketin gidişi; en çok gelişen önce, sonra en son yapılan.
  static List<MoveTrend> of(Iterable<ExerciseLog> logs, Map<String, Exercise> library) {
    final by = <String, List<ExerciseLog>>{};
    for (final l in logs) {
      final e = library[l.exerciseId];
      if (e == null || !l.sets.any((s) => s.verified) || l.skipped || l.discomfort || isGuided(e)) continue;
      (by[l.exerciseId] ??= []).add(l);
    }
    final out = [for (final e in by.entries) _build(library[e.key]!, e.value..sort((a, b) => a.at.compareTo(b.at)))];
    return out..sort((a, b) {
      if (a.improved != b.improved) return a.improved ? -1 : 1;
      final d = a.improved ? b.gain.compareTo(a.gain) : 0;
      return d != 0 ? d : b.all.last.at.compareTo(a.all.last.at);
    });
  }

  /// Yarım kalıp aynı gün sürdürülen seansın iki parçası tek antrenman sayılır.
  static const _sameSession = Duration(hours: 3);

  static MoveTrend _build(Exercise e, List<ExerciseLog> logs) {
    final days = <({DateTime at, List<SetResult> sets, RepStyle style, bool timed})>[];
    for (final l in logs) {
      final old = days.lastOrNull;
      final joins = old != null && old.style == l.style && old.timed == l.timed && l.at.difference(old.at) < _sameSession;
      if (joins) days.removeLast();
      days.add((at: joins ? old.at : l.at, sets: [if (joins) ...old.sets, ...l.sets], style: l.style, timed: l.timed));
    }
    final all = <MovePoint>[];
    for (final d in days) {
      final known = d.sets.where((s) => s.verified), withKg = known.where((s) => s.kg != null);
      final top = (withKg.isEmpty ? known : withKg).reduce((a, b) => strengthOf(b) > strengthOf(a) ? b : a);
      final old = [for (final p in all) if (_comparable(p, d.style, d.timed, top.kg != null, top.dumbbells)) strengthOf(p.top)];
      all.add(
        MovePoint(at: d.at, sets: d.sets, style: d.style, timed: d.timed, top: top, record: old.isNotEmpty && old.every((v) => strengthOf(top) > v)),
      );
    }
    final last = all.last;
    // Ağırlık bir kez bile yazıldıysa gidiş ağırlıklı setlerden çizilir.
    final heavy = all.lastWhere((p) => p.top.kg != null && p.style == last.style && p.timed == last.timed, orElse: () => last);
    return MoveTrend._(e, all, [
      for (final p in all)
        if (_comparable(p, last.style, last.timed, heavy.top.kg != null, heavy.top.dumbbells)) p,
    ]);
  }

  static bool _comparable(MovePoint p, RepStyle style, bool timed, bool loaded, int? dumbbells) =>
      p.style == style && p.timed == timed && (p.top.kg != null) == loaded && sameDumbbells(p.top.dumbbells, dumbbells);

  /// [i]. kaydın kendinden önceki karşılaştırılabilir kayda göre farkı; yoksa null.
  SetChange? versusLast(MovePoint p) {
    final i = all.indexOf(p);
    for (final o in all.take(i < 0 ? 0 : i).toList().reversed) {
      if (_comparable(o, p.style, p.timed, p.top.kg != null, p.top.dumbbells)) return SetChange.between(o.top, p.top);
    }
    return null;
  }
}

/// En çok gelişilen hareket: bugün hâlâ yapılan ([MoveTrend.isCurrent]) ve gerçekten
/// gelişenler ([MoveTrend.improved]) arasında oranı en büyük olan. Süre tutulan
/// hareketler (plank) yalnız başka aday yoksa öne çıkar: saniye, güçten çok
/// alışmayla artar. Aday yoksa null.
MoveTrend? mostImproved(List<MoveTrend> moves, DateTime now) {
  final ok = moves.where((m) => m.improved && m.isCurrent(now)).toList();
  return ok.where((m) => !m.timed).firstOrNull ?? ok.firstOrNull;
}

/// Bir antrenmanın hareket kayıtları. Kayıtlarda seans kimliği yok; hareketler seans
/// biterken, seansın kendisi birkaç saniye sonra yazılır. Yarım kalıp aynı gün
/// sürdürülen seansta ise ikinci bölümün hareketleri seans kaydından sonradır.
class SessionLogs {
  final Map<DateTime, List<ExerciseLog>> _of = {};

  /// [sessions]: (an, yolculuk seansı mı) çiftleri; nefes seansları verilmez.
  SessionLogs(Iterable<(DateTime at, bool journey)> sessions, Iterable<ExerciseLog> logs) {
    final done = logs.where((l) => !l.skipped && l.setsDone > 0).toList()..sort((a, b) => a.at.compareTo(b.at));
    for (final journey in const [true, false]) {
      final list = [for (final (at, j) in sessions) if (j == journey) at]..sort();
      var i = 0;
      for (final l in done.where((l) => l.offPlan != journey)) {
        while (i < list.length && list[i].isBefore(l.at.subtract(const Duration(seconds: 2)))) {
          i++;
        }
        final after = i < list.length ? list[i] : null, before = i > 0 ? list[i - 1] : null;
        bool sameDay(DateTime? s) => s != null && s.year == l.at.year && s.month == l.at.month && s.day == l.at.day;
        final at =
            after != null && after.difference(l.at) < const Duration(minutes: 2)
                ? after
                : (sameDay(before) ? before : (sameDay(after) ? after : null));
        if (at != null) (_of[at] ??= []).add(l);
      }
    }
  }

  List<ExerciseLog> of(DateTime session) => _of[session] ?? const [];
}

/// Kas gruplarının seti: haftalık ortalama ve kaç haftanın ortalaması; ilk hafta dolmadıysa
/// [weeks] 0'dır ve sayılar o güne kadarki toplamdır.
typedef MuscleSets = ({Map<String, double> sets, int weeks});

/// İlerleme'deki vücudun ışığı ve bölge kartının sayısı ([weeklyMuscleSets], ilk haftada toplam).
MuscleSets muscleSetsOf(Iterable<ExerciseLog> logs, Map<String, Exercise> library, DateTime now) {
  if (weeklyMuscleSets(logs, library, now) case final w?) return w;
  final sum = <String, double>{};
  for (final l in logs) {
    final e = library[l.exerciseId];
    if (e == null || l.skipped || now.difference(l.at).inDays >= 7) continue;
    setShare(e).forEach((g, w) => l.setsDone > 0 ? sum[g] = (sum[g] ?? 0) + w * l.setsDone : null);
  }
  return (sets: sum, weeks: 0);
}

/// Kas gruplarına düşen haftalık ortalama set, son [weeks] haftada (motorun kendi
/// sayımı: [setShare]). İlk kayıttan bu yana bir hafta dolmadıysa null.
({Map<String, double> sets, int weeks})? weeklyMuscleSets(Iterable<ExerciseLog> logs, Map<String, Exercise> library, DateTime now, {int maxWeeks = 4}) {
  final done = [
    for (final l in logs)
      if (!l.skipped && l.setsDone > 0 && library[l.exerciseId] != null && setShare(library[l.exerciseId]!).isNotEmpty) l,
  ];
  if (done.isEmpty) return null;
  final first = done.map((l) => l.at).reduce((a, b) => a.isBefore(b) ? a : b);
  final days = now.difference(first).inDays;
  if (days < 7) return null;
  final weeks = (days / 7).round().clamp(1, maxWeeks);
  final from = now.subtract(Duration(days: 7 * weeks));
  final sum = <String, double>{};
  for (final l in done.where((l) => l.at.isAfter(from))) {
    setShare(library[l.exerciseId]!).forEach((g, w) => sum[g] = (sum[g] ?? 0) + w * l.setsDone / weeks);
  }
  return sum.isEmpty ? null : (sets: sum, weeks: weeks);
}

/// Kilonun asıl gidişi: her tartı günü için yakın tartılardan geçen doğru (yerel
/// doğrusal ortalama). Günlük oynama gider, çizgi gerçek kilonun gerisinde kalmaz.
List<double> weightTrend(List<(DateTime, double)> log, {double reachDays = 16}) {
  double at(DateTime d, double raw) {
    var sw = 0.0, sx = 0.0, sy = 0.0, sxx = 0.0, sxy = 0.0;
    for (final (t, kg) in log) {
      final x = t.difference(d).inMinutes / (24 * 60);
      final u = x.abs() / reachDays;
      if (u >= 1) continue;
      final k = 1 - u * u * u, w = k * k * k;
      sw += w;
      sx += w * x;
      sy += w * kg;
      sxx += w * x * x;
      sxy += w * x * kg;
    }
    if (sw < 1e-9) return raw;
    final det = sw * sxx - sx * sx;
    return det < 1e-6 ? sy / sw : (sxx * sy - sx * sxy) / det;
  }

  return [for (final (t, kg) in log) at(t, kg)];
}

/// Haftalık kilo değişimi: gidiş çizgisinin son dört haftadaki eğimi. İki haftadan
/// kısa ya da dörtten az tartıda yanıltıcı olur, null döner.
double? weeklyWeightChange(List<(DateTime, double)> log, List<double> trend) {
  if (log.length < 4) return null;
  final last = log.last.$1;
  var i = log.lastIndexWhere((e) => last.difference(e.$1).inDays >= 28);
  if (i < 0) i = 0;
  final days = last.difference(log[i].$1).inHours / 24;
  return days < 13.5 ? null : (trend.last - trend[i]) / days * 7;
}

/// Kayıt sınırı aşılınca en eskiler gider; her hareketin gerçek setli ilk kaydı kalır:
/// "başladığın gün" kaybolursa gelişim hesaplanamaz. [log] eskiden yeniye sıralıdır.
/// Cihaz ve hesap birleştirmesi aynı kuralı kullanır.
List<T> trimLogs<T>(List<T> log, int cap, {required String Function(T) exercise, required bool Function(T) hasSets}) {
  if (log.length <= cap) return log;
  final seen = <String>{}, keep = <int>{};
  for (var i = 0; i < log.length; i++) {
    if (hasSets(log[i]) && seen.add(exercise(log[i]))) keep.add(i);
  }
  var drop = log.length - cap;
  return [
    for (var i = 0; i < log.length; i++)
      if (drop <= 0 || keep.contains(i) || drop-- <= 0) log[i],
  ];
}
