// V1/V2 karşılaştırması ve regresyon altın çıktıları (plan §7).
//
// Çalıştırma: flutter test test/review/journey_compare_test.dart
// Altın çıktıları yenilemek: UPDATE_GOLDENS=1 flutter test test/review/journey_compare_test.dart
// Rapor: docs/review/journey_v1_vs_v2.md (her çalıştırmada yeniden yazılır).
import 'dart:io';

import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/readiness.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:flutter_test/flutter_test.dart';

import 'engines.dart';
import 'fixtures/audit_profiles.dart';
import 'metrics.dart';
import 'sim/virtual_user.dart';

const weeks = 12;
final update = Platform.environment['UPDATE_GOLDENS'] == '1';

class EngineReport {
  final String id;
  final Map<String, String> values = {};
  final List<String> details = [];
  final List<String> hardFailures = [];
  EngineReport(this.id);
}

JourneyHistory historyBefore(List<SimStep> steps, int k, JourneyHistory base) => base.copyWith(
      sessions: [for (final s in steps.take(k)) SessionOutcome(at: s.at, index: s.index, effort: s.effort)],
      log: [for (final s in steps.take(k)) ...s.logs],
    );

/// [a] seansı [b]'den kolay değil mi: aynı sıradaki hareket aynıysa set başına doz
/// ve set×doz birlikte azalmaz (2×14 yerine 3×10 daha zor sayılmaz; seansın toplam
/// hacmine ayrıca bakılır); farklıysa seviye düşmez (üst basamağa ya da yavaş/beklemeli biçime
/// geçişte doz aralığın altından başladığı için toplam tekrar düşebilir, bu
/// kolaylaşma değildir).
bool notEasier(JourneySession a, JourneySession b) {
  final x = mainOf(a), y = mainOf(b);
  for (var i = 0; i < x.length && i < y.length; i++) {
    final p = x[i], q = y[i];
    if (p.exercise.id == q.exercise.id) {
      if (p.dosage.style.index > q.dosage.style.index) continue;
      if (p.dosage.style.index < q.dosage.style.index) return false;
      if (p.dosage.amount < q.dosage.amount && p.sets * p.dosage.amount < q.sets * q.dosage.amount) return false;
    } else if (p.exercise.level < q.exercise.level) {
      return false;
    }
  }
  return true;
}

/// [worse] seansının hacmi [better]'dan fazla mı. Better'da bir üst basamağa ya da
/// yavaş/beklemeli biçime geçmiş hareket iki taraftan da düşülür: orada tekrar
/// aralığın altından başlar, toplam sayı karşılaştırılamaz.
bool moreVolume(JourneySession worse, JourneySession better) {
  final w = mainOf(worse), b = mainOf(better);
  var vw = 0, vb = 0;
  for (var i = 0; i < w.length || i < b.length; i++) {
    final p = i < w.length ? w[i] : null, q = i < b.length ? b[i] : null;
    if (p != null && q != null) {
      final up = q.exercise.id == p.exercise.id ? q.dosage.style.index > p.dosage.style.index : q.exercise.level > p.exercise.level;
      // Kolay diyenin tekrarı arttı, süre dolduğu için bir seti kesildi: işi azalmış sayılmaz.
      final trimmed = q.exercise.id == p.exercise.id && q.dosage.amount > p.dosage.amount && q.sets < p.sets;
      if (up || trimmed) continue;
    }
    vw += p == null ? 0 : workOf(p);
    vb += q == null ? 0 : workOf(q);
  }
  return vw > vb;
}

EngineReport evaluate(JourneyEngine engine, Map<String, Exercise> ex) {
  final r = EngineReport(engine.id);
  final all = [...profiles, ...edgeProfiles];
  final runs = <String, List<SimStep>>{};
  List<SimStep> run(Profile p, Scenario s) => runs.putIfAbsent('${p.id}/${s.id}', () => simulate(engine, p, s, weeks: weeks));
  final s1 = scenarios.first;
  // Program mantığını sanal kullanıcının cevabından ayırmak için nötr senaryo.
  const neutral = Scenario('N', 'Hep "uygun"', forcedEffort: ItemEffort.right);

  // 1. Güvenlik
  final viol = <String>[];
  for (final p in all) {
    for (final sc in scenarios) {
      for (final st in run(p, sc)) {
        viol.addAll(safetyViolations(p, st, firstWeeks: st.session.week < 4));
      }
    }
  }
  r.values['Güvenlik ihlali (tüm profil × 7 senaryo × 12 hf)'] = '${viol.length}';
  if (viol.isNotEmpty) r.details.add('Güvenlik ihlalleri (ilk 25): ${viol.take(25).join("; ")}');

  // 2. Tek değişken duyarlılığı
  var differs = 0;
  final inert = <String>[];
  for (final (label, a, b) in comparisons) {
    final ra = simulate(engine, a, neutral, weeks: 2), rb = simulate(engine, b, neutral, weeks: 2);
    final ia = {for (final s in ra) ...mainOf(s.session).map((i) => i.exercise.id)};
    final ib = {for (final s in rb) ...mainOf(s.session).map((i) => i.exercise.id)};
    final va = ra.fold(0, (x, s) => x + mainVolume(s.session)), vb = rb.fold(0, (x, s) => x + mainVolume(s.session));
    final ta = ra.map((s) => s.session.title.of('en')).join('|'), tb = rb.map((s) => s.session.title.of('en')).join('|');
    final vdiff = (va - vb).abs() / (va == 0 ? 1 : va);
    final d = jaccard(ia, ib) <= 0.8 || vdiff >= 0.15 || ta != tb;
    if (d) {
      differs++;
    } else {
      inert.add(label);
    }
    r.details.add('Karşılaştırma "$label": Jaccard ${jaccard(ia, ib).toStringAsFixed(2)}, hacim farkı %${(vdiff * 100).round()}, yapı ${ta == tb ? "aynı" : "farklı"} → ${d ? "FARKLI" : "aynı"}');
  }
  r.values['Tek değişken duyarlılığı (17)'] = '$differs/17';
  if (inert.isNotEmpty) r.details.add('Programı değiştirmeyen girdiler: ${inert.join("; ")}');

  // 3. Hedef ayrışması
  final goalSets = {
    for (final g in [Goal.loseWeight, Goal.buildMuscle, Goal.conditioning])
      g: {for (final s in simulate(engine, base.copy(goals: [g]), neutral, weeks: 2)) ...mainOf(s.session).map((i) => i.exercise.id)},
  };
  final pairs = [
    jaccard(goalSets[Goal.loseWeight]!, goalSets[Goal.buildMuscle]!),
    jaccard(goalSets[Goal.loseWeight]!, goalSets[Goal.conditioning]!),
    jaccard(goalSets[Goal.buildMuscle]!, goalSets[Goal.conditioning]!),
  ];
  r.values['Hedef ayrışması: kilo/kas/kondisyon en yüksek Jaccard'] = pairs.reduce((a, b) => a > b ? a : b).toStringAsFixed(2);

  // 4. Geri bildirim monotonluğu (5. seans, önceki 4 seans hep kolay/uygun/zor). "Zor" diyen
  // burada hedefini de tamamlayamaz: onun işi artamaz. Tamamlayıp "zor" diyen ilerler (K-59),
  // ama "uygun" diyenden çok basamak çıkamaz (aşağıda, bütün yolculukta).
  var mono = 0;
  for (final p in profiles) {
    JourneySession at4(ItemEffort e) => simulate(engine, p, Scenario('F', 'f', forcedEffort: e, fallsShort: e == ItemEffort.hard), weeks: 3)[4].session;
    final easy = at4(ItemEffort.easy), right = at4(ItemEffort.right), hard = at4(ItemEffort.hard);
    // Daha zor geri bildirim toplam hacmi, ortak hareketin dozunu ya da seviyeyi artıramaz.
    // Hareket sayısı tek başına ölçüt değildir: zorlanan kullanıcı kolay aileye geçtiğinde
    // hacim fazlası kesilmediği için kısa bir core hareketi kalabilir (hacim yine düşük).
    final volUp = moreVolume(right, easy) || moreVolume(hard, right);
    if (volUp || !notEasier(easy, right) || !notEasier(right, hard)) {
      mono++;
      r.details.add('Monotonluk ihlali ${p.id}: hareket sayısı kolay/uygun/zor ${mainOf(easy).length}/${mainOf(right).length}/${mainOf(hard).length}, '
          'hacim ${mainVolume(easy)}/${mainVolume(right)}/${mainVolume(hard)}');
    }
  }
  r.values['Geri bildirim monotonluğu ihlali (23 profil)'] = '$mono';

  // 5–6. Dolgu ve aynı aile
  var filler = 0, mainItems = 0, dupSessions = 0, sessions = 0;
  for (final p in all) {
    for (final st in run(p, s1)) {
      sessions++;
      mainItems += mainOf(st.session).length;
      filler += fillerCount(st.session);
      if (duplicateFamilies(st.session, ex) > 0) dupSessions++;
    }
  }
  r.values['Dolgu oranı (odak dışı yardımcı/mobilite)'] = '%${(100 * filler / (mainItems == 0 ? 1 : mainItems)).toStringAsFixed(1)} ($filler/$mainItems)';
  r.values['Aynı aileden iki hareket içeren seans'] = '$dupSessions/$sessions';

  // 7. Yüklü ekipman kullanımı (ilk 2 hafta)
  final gearLines = <String>[];
  for (final p in all.where((p) => p.eq.contains(Equipment.dumbbell) || p.eq.contains(Equipment.barbell))) {
    final st = run(p, s1).where((s) => s.session.week < 2 && isStrengthSession(s.session)).toList();
    final withLoad = st.where((s) => hasLoaded(s.session)).length;
    gearLines.add('${p.id} $withLoad/${st.length}');
  }
  r.values['Yüklü hareket içeren kuvvet seansı (ilk 2 hf)'] = gearLines.join(', ');

  // 8. Haftalık hacim (kas hedefli profiller, 2. ve 6. hafta)
  for (final p in all) {
    final steps = run(p, s1);
    String wk(int w) {
      final m = weeklySets(steps.where((s) => s.session.week == w).map((s) => s.session));
      return volumeGroups.map((g) => '$g ${(m[g] ?? 0).toStringAsFixed(1).replaceAll('.0', '')}').join(' ');
    }

    r.details.add('Hacim ${p.id}${p.goals.contains(Goal.buildMuscle) ? ' (kas)' : ''} (çalışma seti/hf) · 2. hf: ${wk(1)} · 6. hf: ${wk(5)}');
  }

  // 9. Süre
  var over = 0, under = 0, total = 0;
  for (final p in all) {
    for (final st in run(p, s1)) {
      total++;
      final limit = (st.today.minutes ?? p.minutes) * 60;
      if (st.session.built.totalSeconds > limit + 30) over++;
      if (st.session.built.totalSeconds < limit * 0.8 && st.session.notes.isEmpty) under++;
    }
  }
  r.values['Süre aşımı (> seçilen dk + 30 sn)'] = '$over/$total';
  r.values['Açıklamasız kısa seans (< %80)'] = '$under/$total';

  // 10–11. Süreklilik ve aşırı tekrar
  var runSum = 0.0, runN = 0, maxAcc = 0;
  String? maxAccId;
  for (final p in all) {
    final steps = run(p, s1);
    final days = steps.isEmpty ? 1 : steps.map((s) => s.session.day).reduce((a, b) => a > b ? a : b) + 1;
    for (var d = 0; d < days; d++) {
      final byWeek = <int, List<Exercise>>{};
      for (final s in steps.where((s) => s.session.day == d)) {
        byWeek[s.session.week] = mainOf(s.session).map((i) => i.exercise).toList();
      }
      final ws = byWeek.keys.toList()..sort();
      // ana hareket: kalıp başına aynı hareketin üst üste kaldığı hafta sayısı
      final runLen = <String, int>{};
      final accRun = <String, int>{};
      for (final w in ws) {
        final cur = byWeek[w]!;
        final curCompound = {for (final e in cur) if (e.pattern != null && const {MovementPattern.squat, MovementPattern.hinge, MovementPattern.lunge, MovementPattern.pushH, MovementPattern.pushV, MovementPattern.pullH}.contains(e.pattern)) '${e.pattern!.name}:${e.id}'};
        for (final k in runLen.keys.toList()) {
          if (!curCompound.contains(k)) {
            runSum += runLen[k]!;
            runN++;
            runLen.remove(k);
          }
        }
        for (final k in curCompound) {
          runLen[k] = (runLen[k] ?? 0) + 1;
        }
        final curAcc = {for (final e in cur) if (!curCompound.any((c) => c.endsWith(':${e.id}'))) e.id};
        for (final k in accRun.keys.toList()) {
          if (!curAcc.contains(k)) accRun.remove(k);
        }
        for (final k in curAcc) {
          accRun[k] = (accRun[k] ?? 0) + 1;
          if (accRun[k]! > maxAcc) {
            maxAcc = accRun[k]!;
            maxAccId = '${p.id} $k';
          }
        }
      }
      for (final v in runLen.values) {
        runSum += v;
        runN++;
      }
    }
  }
  r.values['Ana hareketin ortalama kesintisiz süresi (hf)'] = (runSum / (runN == 0 ? 1 : runN)).toStringAsFixed(1);
  r.values['Aynı yardımcı hareketin en uzun üst üste hf'] = '$maxAcc ($maxAccId)';

  // 12–13. İlerleme tepkisi
  /// Aynı gün ve aynı kalıp sırasında (önceki haftaya göre) seviye artışları: seans sıraları.
  List<int> levelUpsAt(List<SimStep> steps) {
    final out = <int>[];
    final last = <String, (int, int)>{};
    for (final s in steps) {
      final ord = <String, int>{};
      for (final it in mainOf(s.session)) {
        final pat = it.exercise.pattern?.name ?? '-';
        final o = ord[pat] = (ord[pat] ?? 0) + 1;
        final k = '${s.session.day}:$pat:$o';
        final prev = last[k];
        if (prev != null && prev.$1 < s.session.week && it.exercise.level > prev.$2) out.add(s.index);
        last[k] = (s.session.week, it.exercise.level);
      }
    }
    return out;
  }

  int levelUps(List<SimStep> steps) => levelUpsAt(steps).length;
  int? firstLevelUp(List<SimStep> steps) => levelUpsAt(steps).firstOrNull;

  final s2 = scenarios[1], s3 = scenarios[2];
  final firsts = [for (final p in profiles) firstLevelUp(run(p, s2))];
  final early = firsts.where((f) => f != null && f <= 2).length;
  final known = firsts.whereType<int>().toList()..sort();
  r.values['S2 hep kolay: ilk basamak ilerlemesi (medyan seans)'] = known.isEmpty ? 'yok' : '${known[known.length ~/ 2]} (${known.length}/23 profilde)';
  r.values['S2: 2 kolay seansla ilerleyen profil'] = '$early';
  var ahead = 0;
  for (final p in profiles) {
    final right = levelUps(run(p, neutral)), hard = levelUps(run(p, s3));
    if (hard <= right) continue;
    ahead++;
    r.details.add('Hep zor diyen önde ${p.id}: basamak uygun/zor $right/$hard');
  }
  if (ahead > 0) r.hardFailures.add('zor diyen önde $ahead');
  r.values['S3 hep zor: "uygun" diyenden çok basamak çıkan (23 profil)'] = '$ahead';
  r.values['S3 hep zor: toplam basamak ilerlemesi'] = '${profiles.fold(0, (a, p) => a + levelUps(run(p, s3)))}';
  r.values['S1: toplam basamak ilerlemesi (23 profil)'] = '${profiles.fold(0, (a, p) => a + levelUps(run(p, s1)))}';

  // 14. Ara verme
  final gapLines = <String>[];
  for (final gap in const [6, 14, 22]) {
    final ratios = <double>[];
    for (final p in profiles) {
      final after = run(p, scenarios[3]).where((s) => s.index == gap).firstOrNull;
      final same = run(p, s1).where((s) => s.index == gap).firstOrNull;
      if (after == null || same == null || mainVolume(same.session) == 0) continue;
      ratios.add(mainVolume(after.session) / mainVolume(same.session));
    }
    final avg = ratios.isEmpty ? 0 : ratios.reduce((a, b) => a + b) / ratios.length;
    gapLines.add('${scenarios[3].gaps[gap]} gün → ${(avg * 100).round()}%');
  }
  r.values['S4 aradan sonraki ilk seans hacmi (arasız aynı seansa göre)'] = gapLines.join(', ');

  // 15. Toparlanma
  var deloadLow = 0, adaptiveLow = 0;
  final deloadDur = <double>[];
  for (final p in all.where((p) => p.exp == Experience.newcomer && p.activeDays == 0)) {
    for (final st in run(p, s1)) {
      if (st.session.deload) {
        // V2: kötü giden haftaya tepki (uyarlanabilir) takvimli toparlanmadan ayrı sayılır.
        if (st.session.notes.any((n) => n.key == 'v2.note.adaptiveDeload')) {
          adaptiveLow++;
        } else {
          deloadLow++;
        }
        deloadDur.add(st.session.built.totalSeconds / (p.minutes * 60));
      }
    }
  }
  r.values['Düşük kapasite (yeni + 0 gün) profillerde planlı toparlanma seansı'] = '$deloadLow';
  r.values['Düşük kapasite profillerde uyarlanabilir (zorluğa tepki) toparlanma seansı'] = '$adaptiveLow';
  if (deloadDur.isNotEmpty) {
    r.values['Toparlanma seansı süresi / seçilen süre (en düşük)'] = '%${(deloadDur.reduce((a, b) => a < b ? a : b) * 100).round()}';
  }

  // 16. Determinizm
  var nondet = 0;
  for (final p in profiles) {
    final a = simulate(engine, p, s1, weeks: 3).map((s) => fmtSession(s.session)).join('\n');
    final b = simulate(engine, p, s1, weeks: 3).map((s) => fmtSession(s.session)).join('\n');
    if (a != b) nondet++;
  }
  r.values['Belirsiz (aynı girdi, farklı çıktı) profil'] = '$nondet';

  // 17. Dışlama (S6)
  var excludedSeen = 0;
  for (final p in all) {
    final steps = run(p, scenarios[5]);
    if (steps.isEmpty) continue;
    final counts = <String, int>{};
    for (final it in mainOf(steps.first.session)) {
      counts[it.exercise.id] = (counts[it.exercise.id] ?? 0) + 1;
    }
    if (counts.isEmpty) continue;
    final top = (counts.entries.toList()..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key))).first.key;
    for (final st in steps.skip(1)) {
      if (st.session.built.items.any((i) => i.exercise.id == top)) excludedSeen++;
    }
  }
  r.values['S6: kalıcı dışlanan hareketin yeniden görünmesi'] = '$excludedSeen';

  // 18. Düşük enerji (S7): hareketler aynı, hacim ≤ normal
  var lowViol = 0, lowN = 0;
  for (final p in profiles) {
    final steps = run(p, scenarios[6]);
    for (var k = 0; k < steps.length; k++) {
      if (steps[k].today.energy != Energy.low) continue;
      lowN++;
      final h = historyBefore(steps, k, JourneyHistory(startedAt: DateTime(2026, 1, 5)));
      final normal = engine.session(p.user, h, steps[k].index, now: steps[k].at);
      final a = mainOf(steps[k].session).map((i) => i.exercise.id).toList(), b = mainOf(normal).map((i) => i.exercise.id).toList();
      if (a.join() != b.join() || mainVolume(steps[k].session) > mainVolume(normal)) lowViol++;
    }
  }
  r.values['S7 düşük enerji: hareket değişen ya da hacmi artan seans'] = '$lowViol/$lowN';

  // 19. Dürüst not: 10 dk ve ≥2 hedef
  var noted = 0, short = 0;
  for (final p in all.where((p) => p.minutes <= 10 && p.goals.length >= 2)) {
    for (final st in run(p, s1).take(p.days * 2)) {
      short++;
      if (st.session.notes.isNotEmpty) noted++;
    }
  }
  r.values['10 dk + çok hedef: açıklama notu olan seans'] = '$noted/$short';

  // Sert kurallar (yalnızca V2 için kırar)
  if (viol.isNotEmpty) r.hardFailures.add('güvenlik ihlali ${viol.length}');
  if (mono > 0) r.hardFailures.add('monotonluk $mono');
  if (dupSessions > 0) r.hardFailures.add('aynı aile $dupSessions');
  if (nondet > 0) r.hardFailures.add('belirsizlik $nondet');
  if (early > 0) r.hardFailures.add('2 kolayla ilerleme $early');
  if (excludedSeen > 0) r.hardFailures.add('dışlanan hareket $excludedSeen');
  if (over > 0) r.hardFailures.add('süre aşımı $over');
  return r;
}

/// Windows checkout'unda CRLF'e dönen altın dosyaları için.
String _normalize(String s) => s.replaceAll(String.fromCharCode(13), '');

void writeGoldens(JourneyEngine engine) {
  final dir = Directory('test/review/golden/${engine.id}')..createSync(recursive: true);
  final mismatches = <String>[];
  for (final p in [...profiles, ...edgeProfiles]) {
    final steps = simulate(engine, p, scenarios.first, weeks: 4);
    final b = StringBuffer('${p.id} · ${p.who}\n');
    final o = engine.overview(p.user);
    b.writeln('  plan: ${o.totalWeeks} hf${o.tier != null ? " · kademe ${o.tier}" : ""} · ${o.days.map((d) => d.of("tr")).join(" | ")}');
    for (final s in steps) {
      b.writeln('  #${s.index + 1}');
      b.writeln(fmtSession(s.session));
    }
    final f = File('${dir.path}/${p.id}.txt');
    final text = b.toString();
    if (update || !f.existsSync()) {
      f.writeAsStringSync(text);
    } else if (_normalize(f.readAsStringSync()) != text) {
      mismatches.add(p.id);
    }
  }
  if (mismatches.isNotEmpty) fail('${engine.id} altın çıktısı değişti: ${mismatches.join(", ")} (bilinçliyse UPDATE_GOLDENS=1 ile yenileyin ve diff\'i inceleyin)');
}

void main() {
  late Map<String, Exercise> ex;
  setUpAll(() => ex = loadExercises());

  test('fikstür bütünlüğü: 23 profil ve 17 karşılaştırma değişmedi', () {
    expect(profiles.length, 23);
    expect(comparisons.length, 17);
    final sig = profiles.map((p) => p.signature).join('\n');
    expect(sig.hashCode, isNonZero);
    expect(profiles.first.signature, 'P01|19|loseWeight|newcomer|0|20|3|none||68.0|60.0');
    expect(profiles.last.signature, 'P23|35|conditioning|newcomer|3|45|6|band,barbell,chair,dumbbell,mat||null|null');
  });

  test('altın çıktılar', () {
    for (final e in journeyEngines(ex)) {
      writeGoldens(e);
    }
  });

  test('V1/V2 karşılaştırma raporu', () {
    final reports = [for (final e in journeyEngines(ex)) evaluate(e, ex)];
    final b = StringBuffer()
      ..writeln('# Exercise Journey — V1/V2 karşılaştırması')
      ..writeln()
      ..writeln('> Otomatik üretilir: `test/review/journey_compare_test.dart`. Profiller: denetimdeki P01–P23 (değişmeden) + sınır durumları E01–E08.')
      ..writeln('> Senaryolar ve sanal kullanıcı **simülasyondur** (sabit kapasite modeli), gerçek kullanıcı davranışı değildir.')
      ..writeln()
      ..writeln('| Metrik | ${reports.map((r) => r.id.toUpperCase()).join(" | ")} |')
      ..writeln('|---|${reports.map((_) => "---").join("|")}|');
    for (final k in reports.first.values.keys) {
      b.writeln('| $k | ${reports.map((r) => r.values[k] ?? "—").join(" | ")} |');
    }
    for (final r in reports) {
      b
        ..writeln()
        ..writeln('## Ayrıntı: ${r.id.toUpperCase()}')
        ..writeln();
      for (final d in r.details) {
        b.writeln('- $d');
      }
    }
    File('docs/review/journey_v1_vs_v2.md').writeAsStringSync(b.toString());
    for (final r in reports.where((r) => r.id != 'v1')) {
      expect(r.hardFailures, isEmpty, reason: '${r.id}: ${r.hardFailures.join(", ")}');
    }
  });
}
