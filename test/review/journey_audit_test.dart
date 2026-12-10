// Denetim (docs/review/evenly_exercise_journey_audit.md) için izole analiz.
// Uygulama koduna dokunmaz; gerçek üretim fonksiyonlarını (JourneyPlanner,
// JourneySessionBuilder, SessionBuilder, CoachMessages) profillerle çalıştırır
// ve ham çıktıyı docs/review/evenly_exercise_journey_audit_raw.txt'ye yazar.
//
// Çalıştırma: flutter test test/review/journey_audit_test.dart
import 'dart:io';

import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/coach_messages.dart';
import 'package:breathe_flow/features/body/domain/journey.dart';
import 'package:breathe_flow/features/body/domain/journey_session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

class Profile {
  final String id, who;
  final int age;
  final List<Goal> goals;
  final Experience exp;
  final int activeDays, minutes, days;
  final Set<Equipment> eq;
  final Set<MovementPreference> prefs;
  final double? kg, target;
  const Profile(this.id, this.who, this.age, this.goals, this.exp, this.activeDays, this.minutes, this.days, this.eq, this.prefs,
      {this.kg, this.target});

  Profile copy({List<Goal>? goals, Experience? exp, int? activeDays, int? minutes, int? days, Set<Equipment>? eq, Set<MovementPreference>? prefs, String? id}) =>
      Profile(id ?? this.id, who, age, goals ?? this.goals, exp ?? this.exp, activeDays ?? this.activeDays, minutes ?? this.minutes, days ?? this.days,
          eq ?? this.eq, prefs ?? this.prefs,
          kg: kg, target: target);
}

const _none = {Equipment.none};
const _mat = {Equipment.mat};
const _nj = MovementPreference.noJumping, _nf = MovementPreference.noFloor, _q = MovementPreference.quiet;
const _kf = MovementPreference.kneeFriendly, _bf = MovementPreference.backFriendly;

final profiles = <Profile>[
  // 18–24
  const Profile('P01', 'Üniversiteli, hiç spor yapmamış, kilo vermek istiyor', 19, [Goal.loseWeight], Experience.newcomer, 0, 20, 3, _none, {}, kg: 68, target: 60),
  const Profile('P02', 'Düzenli spor yapan, kas hedefli, dambıllı', 22, [Goal.buildMuscle], Experience.regular, 3, 45, 4, {Equipment.dumbbell, Equipment.mat}, {}),
  const Profile('P03', 'Esneklik + duruş, matı var, ara vermiş', 23, [Goal.flexibility, Goal.posture], Experience.returning, 1, 15, 3, _mat, {}),
  const Profile('P04', 'Kondisyon + kilo, deneyimli, ekipmansız, 5 gün', 24, [Goal.conditioning, Goal.loseWeight], Experience.regular, 3, 30, 5, _none, {}, kg: 80, target: 74),
  const Profile('P05', 'Yurtta kalan, sessiz olmalı, günde 10 dk', 21, [Goal.posture], Experience.newcomer, 0, 10, 2, _none, {_q}),
  // 25–34
  const Profile('P06', 'Masa başı, duruş + esneklik, sandalye, 10 dk × 5 gün', 27, [Goal.posture, Goal.flexibility], Experience.newcomer, 0, 10, 5, {Equipment.chair}, {}),
  const Profile('P07', 'Deneyimli, kas + kilo, dambıl + halter', 29, [Goal.buildMuscle, Goal.loseWeight], Experience.regular, 3, 30, 4, {Equipment.dumbbell, Equipment.barbell, Equipment.mat}, {}, kg: 72, target: 66),
  const Profile('P08', 'Yeniden başlayan, fazla kilolu, diz hassas, zıplamasız', 31, [Goal.loseWeight], Experience.returning, 1, 20, 3, _none, {_nj, _kf}, kg: 98, target: 85),
  const Profile('P09', 'Yeni başlayan, denge hedefi, ekipmansız', 33, [Goal.balance], Experience.newcomer, 0, 15, 3, _none, {}),
  const Profile('P10', 'Koşucu, kondisyon, 45 dk × 6 gün, mat + bant', 34, [Goal.conditioning], Experience.regular, 3, 45, 6, {Equipment.mat, Equipment.band}, {}),
  // 35–44
  const Profile('P11', 'Ara vermiş, kas hedefi, dambıl, bel hassas', 36, [Goal.buildMuscle], Experience.returning, 1, 20, 3, {Equipment.dumbbell}, {_bf}),
  const Profile('P12', 'Yeni başlayan, kilo + duruş, yere inmek istemiyor', 38, [Goal.loseWeight, Goal.posture], Experience.newcomer, 0, 10, 3, _none, {_nf}, kg: 82, target: 70),
  const Profile('P13', 'Deneyimli, 3 hedef, dambıl + mat + bant', 40, [Goal.buildMuscle, Goal.conditioning, Goal.flexibility], Experience.regular, 3, 30, 4, {Equipment.dumbbell, Equipment.mat, Equipment.band}, {}),
  const Profile('P14', 'Ara vermiş, esneklik, diz hassas, mat', 42, [Goal.flexibility], Experience.returning, 1, 15, 2, _mat, {_kf}),
  const Profile('P15', 'Masa başı, duruş, bel hassas, sandalye + mat', 44, [Goal.posture], Experience.newcomer, 0, 20, 4, {Equipment.chair, Equipment.mat}, {_bf}),
  // 45–50
  const Profile('P16', 'Yeni başlayan, denge + esneklik, yere inmez, zıplamaz', 46, [Goal.balance, Goal.flexibility], Experience.newcomer, 0, 10, 3, {Equipment.chair}, {_nf, _nj}),
  const Profile('P17', 'Yeniden başlayan, kilo + kas, diz ve bel hassas, dambıl', 48, [Goal.loseWeight, Goal.buildMuscle], Experience.returning, 1, 30, 4, {Equipment.dumbbell}, {_kf, _bf}, kg: 105, target: 90),
  const Profile('P18', 'Yeni başlayan, duruş + denge, yer/diz/zıplama yok', 50, [Goal.posture, Goal.balance], Experience.newcomer, 0, 15, 3, _none, {_nf, _kf, _nj}),
  const Profile('P19', 'Deneyimli, kondisyon, 10 dk × 6 gün, sessiz', 45, [Goal.conditioning], Experience.regular, 3, 10, 6, _none, {_q}),
  const Profile('P20', 'Ara vermiş, kas, halter + mat, haftada 2 × 45 dk', 49, [Goal.buildMuscle], Experience.returning, 1, 45, 2, {Equipment.barbell, Equipment.mat}, {}),
  // Sınır / çelişkili
  const Profile('P21', 'Yeni başlayan, 3 hedef, 10 dk × 6 gün, ekipmansız', 26, [Goal.loseWeight, Goal.conditioning, Goal.buildMuscle], Experience.newcomer, 0, 10, 6, _none, {}, kg: 70, target: 65),
  const Profile('P22', 'ÇELİŞKİ: "düzenli" ama hiç hareket etmiyor; tüm tercihler; kas; 10 dk × 2', 30, [Goal.buildMuscle], Experience.regular, 0, 10, 2, _none, {_nj, _nf, _q, _kf, _bf}),
  const Profile('P23', 'ÇELİŞKİ: "yeni" ama haftada 3+ aktif; tüm ekipman; 45 dk × 6', 35, [Goal.conditioning], Experience.newcomer, 3, 45, 6,
      {Equipment.mat, Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell}, {}),
];

late Map<String, Exercise> ex;
late JourneySessionBuilder gen;
final out = StringBuffer();
void w([String s = '']) => out.writeln(s);

JourneyPlan planOf(Profile p) =>
    JourneyPlanner.create(goals: p.goals, experience: p.exp, daysPerWeek: p.days, weightKg: p.kg, targetWeightKg: p.target);

BuildContextData ctxOf(Profile p, [int step = 0]) => BuildContextData(preferences: p.prefs, equipment: p.eq, intensityStep: step);

BuiltSession sessionAt(Profile p, int index, {int step = 0, int? minutes}) {
  final plan = planOf(p);
  return gen.build(plan, index ~/ plan.week.length, index % plan.week.length, ctxOf(p, step), minutes: minutes ?? p.minutes);
}

String dose(BuiltItem i) {
  final d = i.dosage;
  final u = d.type == DosageType.time ? 'sn' : 'tk';
  return '${i.sets}x${d.amount}$u${d.perSide ? "/taraf" : ""}';
}

String fmt(BuiltSession s) {
  String blk(BlockKind k) => s.block(k).map((i) => '${i.exercise.id}(L${i.exercise.level} ${dose(i)}${i.adaptedFrom != null ? " ←${i.adaptedFrom!.id}" : ""})').join(', ');
  final rest = s.block(BlockKind.main).isEmpty ? 0 : s.block(BlockKind.main).first.restSeconds;
  return '    ısınma: ${blk(BlockKind.warmup)}\n    ana (dinlenme ${rest}s): ${blk(BlockKind.main)}\n    soğuma: ${blk(BlockKind.cooldown)}\n    süre ≈ ${(s.totalSeconds / 60).toStringAsFixed(1)} dk';
}

/// Seçimle çelişen ya da şüpheli öğeler.
List<String> violations(Profile p, BuiltSession s, JourneyPlan plan, int week) {
  final v = <String>[];
  for (final i in s.items) {
    final e = i.exercise;
    if (!SessionBuilder.hasEquipment(e, p.eq)) v.add('EKİPMAN YOK: ${e.id}');
    if (e.avoidFor.any(p.prefs.contains)) v.add('TERCİHE AYKIRI: ${e.id}');
    if (e.highImpact && (p.prefs.contains(_nj) || p.prefs.contains(_q))) v.add('ZIPLAMA: ${e.id}');
    if (e.position == Position.floor && p.prefs.contains(_nf)) v.add('YER: ${e.id}');
    if (e.highImpact && plan.phaseAt(week).phase == JourneyPhase.foundation && p.exp != Experience.regular) v.add('TEMEL FAZDA ZIPLAMA: ${e.id}');
  }
  return v;
}

/// Takvim günü (1 = yolculuğun ilk Pazartesi'si) için sıradaki seans sırası; o gün antrenman günü mü?
(int, bool) indexOnDay(Profile p, int day) {
  final wd = JourneyPlanner.defaultWeekdays(p.days);
  var count = 0;
  for (var d = 1; d < day; d++) {
    if (wd.contains(((d - 1) % 7) + 1)) count++;
  }
  return (count, wd.contains(((day - 1) % 7) + 1));
}

Set<String> mainIds(Profile p, int from, int to) => {
      for (var i = from; i < to; i++) ...sessionAt(p, i).block(BlockKind.main).map((e) => e.exercise.id),
    };

double jaccard(Set<String> a, Set<String> b) => a.isEmpty && b.isEmpty ? 1 : a.intersection(b).length / a.union(b).length;

void main() {
  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    ex = BodyContent.fromData(p.$1, p.$2).exercises;
    gen = JourneySessionBuilder(ex);
  });

  test('denetim çıktısı', () {
    w('# Evenly yolculuk denetimi — ham çıktı (${DateTime.now().toIso8601String().substring(0, 10)})');
    w('Kaynak: test/review/journey_audit_test.dart. Gerçek JourneyPlanner + JourneySessionBuilder çıktısı.');
    w('Takvim: yolculuk Pazartesi başlar, kullanıcı planlı her günü yapar (aksi belirtilmedikçe).');
    w();

    final allViol = <String>[];
    final summary = <String>[];
    for (final p in profiles) {
      final plan = planOf(p);
      w('════════ ${p.id} · ${p.age} yaş · ${p.who}');
      w('  seçimler: hedefler=${p.goals.map((g) => g.name).join(">")} deneyim=${p.exp.name} şu an aktif gün=${p.activeDays} '
          'dk=${p.minutes} gün=${p.days} ekipman=${p.eq.map((e) => e.name).join(",")} tercih=${p.prefs.map((e) => e.name).join(",")}'
          '${p.kg != null ? " kilo=${p.kg}→${p.target}" : ""}');
      w('  plan: toplam ${plan.totalWeeks} hf · fazlar ${plan.phases.map((f) => "${f.phase.name}@${f.startWeek}+${f.weeks}").join(" ")} '
          '· hafta: ${plan.week.map((f) => f.name).join(" | ")}${plan.weight != null ? " · kilo ${plan.weight!.minWeeks}-${plan.weight!.maxWeeks} hf" : ""}');
      final ids30 = <String, int>{};
      var sessions30 = 0;
      for (final day in const [1, 3, 7, 14, 21, 30]) {
        final (idx, training) = indexOnDay(p, day);
        final week = idx ~/ plan.week.length, d = idx % plan.week.length;
        final s = sessionAt(p, idx);
        w('  ── Gün $day: ${training ? "antrenman" : "dinlenme günü (sıradaki seans gösteriliyor)"} · seans #${idx + 1} '
            '· hafta ${week + 1} · ${plan.week[d].name} · faz ${plan.phaseAt(week).phase.name}'
            '${plan.isRecoveryWeek(week) ? " · TOPARLANMA" : ""}${plan.isCheckpointWeek(week) && d == 0 ? " · KONTROL TESTİ" : ""}');
        w(fmt(s));
        final v = violations(p, s, plan, week);
        if (v.isNotEmpty) {
          w('    !! ${v.join("; ")}');
          allViol.addAll(v.map((x) => '${p.id} gün $day: $x'));
        }
        if (s.removedCount > 0) w('    !! ${s.removedCount} hareket uygun alternatif bulunamadığı için çıkarıldı');
      }
      final (last, _) = indexOnDay(p, 31);
      final setsByPattern = <String, int>{};
      for (var i = 0; i < last; i++) {
        final s = sessionAt(p, i);
        sessions30++;
        for (final it in s.block(BlockKind.main)) {
          ids30[it.exercise.id] = (ids30[it.exercise.id] ?? 0) + 1;
          if (i < plan.week.length) {
            final k = it.exercise.pattern?.name ?? '-';
            setsByPattern[k] = (setsByPattern[k] ?? 0) + it.sets;
          }
        }
      }
      final top = (ids30.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(4).map((e) => '${e.key}×${e.value}').join(', ');
      w('  30 gün: $sessions30 seans · ${ids30.length} farklı ana hareket · en sık: $top');
      w('  1. hafta kalıp başına set: ${(setsByPattern.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => "${e.key} ${e.value}").join(", ")}');
      final first = sessionAt(p, 0);
      summary.add('| ${p.id} | ${p.age} | ${p.goals.map((g) => g.name).join(">")} | ${p.exp.name} | ${p.minutes}×${p.days} | '
          '${plan.totalWeeks} | ${(first.totalSeconds / 60).toStringAsFixed(1)} | ${first.block(BlockKind.main).length} | ${ids30.length} |');
      w();
    }

    w('════════ ÖZET TABLO (seans 1)');
    w('| profil | yaş | hedefler | deneyim | dk×gün | plan hf | 1. seans dk | ana hareket | 30 günde farklı ana hareket |');
    w('|---|---|---|---|---|---|---|---|---|');
    summary.forEach(w);
    w();
    w('════════ TERCİH/EKİPMAN İHLALLERİ (${allViol.length})');
    allViol.forEach(w);
    w();

    // ── Tek değişken karşılaştırmaları ──
    w('════════ TEK DEĞİŞKEN KARŞILAŞTIRMALARI (ilk 2 haftanın ana hareketleri, Jaccard benzerliği; 1 = aynı)');
    const base = Profile('B', 'taban', 30, [Goal.loseWeight], Experience.newcomer, 0, 20, 3, _none, {}, kg: 80, target: 72);
    void cmp(String label, Profile a, Profile b) {
      final pa = planOf(a), pb = planOf(b);
      final n = 2 * (pa.week.length > pb.week.length ? pa.week.length : pb.week.length);
      final sa = mainIds(a, 0, 2 * pa.week.length), sb = mainIds(b, 0, 2 * pb.week.length);
      final s0a = sessionAt(a, 0), s0b = sessionAt(b, 0);
      final same0 = s0a.items.map((i) => '${i.exercise.id}${dose(i)}').join() == s0b.items.map((i) => '${i.exercise.id}${dose(i)}').join();
      w('- $label: Jaccard=${jaccard(sa, sb).toStringAsFixed(2)} · plan ${pa.totalWeeks}hf vs ${pb.totalWeeks}hf · '
          'seans1 ${same0 ? "BİREBİR AYNI" : "farklı"} · seans1 süre ${(s0a.totalSeconds / 60).toStringAsFixed(1)} vs ${(s0b.totalSeconds / 60).toStringAsFixed(1)} dk (n=$n)');
      if (!same0) {
        w('    A: ${s0a.block(BlockKind.main).map((i) => "${i.exercise.id} ${dose(i)}").join(", ")}');
        w('    B: ${s0b.block(BlockKind.main).map((i) => "${i.exercise.id} ${dose(i)}").join(", ")}');
      }
    }

    cmp('deneyim newcomer → returning', base, base.copy(exp: Experience.returning));
    cmp('deneyim newcomer → regular', base, base.copy(exp: Experience.regular));
    cmp('şu an aktif gün 0 → 3', base, base.copy(activeDays: 3));
    cmp('hedef loseWeight → conditioning', base, base.copy(goals: [Goal.conditioning]));
    cmp('hedef loseWeight → buildMuscle', base, base.copy(goals: [Goal.buildMuscle]));
    cmp('ikinci hedef ekle: loseWeight → loseWeight+flexibility', base, base.copy(goals: [Goal.loseWeight, Goal.flexibility]));
    cmp('ikinci hedef ekle: loseWeight → loseWeight+posture', base, base.copy(goals: [Goal.loseWeight, Goal.posture]));
    cmp('hedef sırası: posture>flexibility → flexibility>posture', base.copy(goals: [Goal.posture, Goal.flexibility]), base.copy(goals: [Goal.flexibility, Goal.posture]));
    cmp('ekipman none → mat', base, base.copy(eq: _mat));
    cmp('ekipman none → dumbbell', base, base.copy(eq: {Equipment.dumbbell}));
    cmp('ekipman mat → mat+dumbbell', base.copy(eq: _mat), base.copy(eq: {Equipment.mat, Equipment.dumbbell}));
    cmp('süre 20 → 10 dk', base, base.copy(minutes: 10));
    cmp('süre 20 → 45 dk', base, base.copy(minutes: 45));
    cmp('gün 3 → 4', base, base.copy(days: 4));
    cmp('tercih yok → kneeFriendly', base, base.copy(prefs: {_kf}));
    cmp('tercih yok → noFloor', base.copy(eq: _mat), base.copy(eq: _mat, prefs: {_nf}));
    cmp('posture: newcomer → regular', base.copy(goals: [Goal.posture]), base.copy(goals: [Goal.posture], exp: Experience.regular));
    w('- yaş: JourneyPlanner.create yaş/boy/cinsiyet parametresi almaz → 19 ve 50 yaş için aynı girdiyle plan birebir aynı (yaş yalnızca kalori tahmininde).');
    w();

    // ── Ekipmansız kullanıcı: zemin hareketleri ──
    w('════════ EKİPMAN "none" İLE ERİŞİLEMEYEN OTOMATİK HAREKETLER');
    final auto = ex.values.where((e) => !e.manualOnly && e.pattern != null).toList();
    final blocked = auto.where((e) => !SessionBuilder.hasEquipment(e, _none)).toList();
    final matOnly = blocked.where((e) => e.equipment.every((q) => q == Equipment.mat || q == Equipment.none || q == Equipment.wall)).map((e) => e.id).toList();
    w('- ${blocked.length}/${auto.length} hareket "none" kullanıcısına kapalı; yalnızca MAT gerektirenler (${matOnly.length}): ${matOnly.join(", ")}');
    final chairOnly = blocked.where((e) => e.equipment.contains(Equipment.chair) && e.equipment.length == 1).map((e) => e.id).toList();
    w('- yalnızca SANDALYE gerektirenler (${chairOnly.length}): ${chairOnly.join(", ")}');
    w();

    // ── Kalıp × seviye kapsamı (none ekipman) ──
    w('════════ KALIP × SEVİYE HAVUZU (ekipman none / none+mat)');
    for (final pat in MovementPattern.values) {
      String pool(Set<Equipment> e) => [1, 2, 3].map((l) => auto.where((x) => x.pattern == pat && x.level == l && SessionBuilder.hasEquipment(x, e)).length).join('/');
      w('- ${pat.name.padRight(12)} none L1/L2/L3: ${pool(_none)} · none+mat: ${pool({Equipment.none, Equipment.mat})}');
    }
    w();

    // ── Adaptasyon ──
    w('════════ ADAPTASYON');
    final pa = profiles[0];
    for (final st in [-2, -1, 0, 1, 2]) {
      final s = sessionAt(pa, 3, step: st);
      w('- P01 seans 4, yoğunluk adımı $st: ${s.block(BlockKind.main).map((i) => "${i.exercise.id} ${dose(i)}").join(", ")} · ${(s.totalSeconds / 60).toStringAsFixed(1)} dk');
    }
    final prog = BodyProgress(persist: false);
    for (var i = 0; i < 5; i++) {
      prog.applyEffort('journey', Effort.easy);
    }
    w('- 5 kez "kolay": intensity=${prog.intensityFor("journey")} (üst sınır +2 → tekrar/süre ×1,2), easyStreak=${prog.easyStreak["journey"]} (kodda başka yerde okunmuyor)');
    for (var i = 0; i < 5; i++) {
      prog.applyEffort('journey', Effort.hard);
    }
    w('- ardından 5 kez "zor": intensity=${prog.intensityFor("journey")} (alt sınır −2 → ×0,8); hareket/seviye değişmez, set sayısı değişmez');
    final now = DateTime(2026, 3, 20);
    for (final gap in [3, 6, 7, 14, 30]) {
      w('- son seanstan $gap gün sonra comebackStep(0) = ${CoachMessages.comebackStep(0, now.subtract(Duration(days: gap)), now)} · comebackStep(+2) = ${CoachMessages.comebackStep(2, now.subtract(Duration(days: gap)), now)}');
    }
    w('- kaçırılan günler: sıradaki seans = tamamlanan seans sayısı (journeyIndex); takvim ilerlemez, faz/hafta kaymaz.');
    w();

    // ── Seans içi "daha kolay" ve ilerleme seçenekleri ──
    final chosen = <String>{};
    for (final p in profiles) {
      final (last, _) = indexOnDay(p, 31);
      chosen.addAll(mainIds(p, 0, last));
    }
    final noEasy = chosen.where((id) => ex[id]!.easier == null).toList()..sort();
    final noHard = chosen.where((id) => ex[id]!.harder == null).toList()..sort();
    w('════════ ALTERNATİFLER');
    w('- 23 profilin 30 gününde seçilen ${chosen.length} farklı ana hareketin ${noEasy.length} tanesinde "daha kolay" yok: ${noEasy.join(", ")}');
    w('- ${noHard.length} tanesinde "daha zor" yok; "harder" alanı yalnızca detay ekranında gösteriliyor, seçimde kullanılmıyor.');
    w();

    // ── 10 dk kullanıcıda süre uyumu ──
    w('════════ SÜRE UYUMU (seans 1..12, hedef dk / gerçekleşen dk aralığı)');
    for (final p in profiles) {
      var lo = 999.0, hi = 0.0;
      for (var i = 0; i < 12; i++) {
        final m = sessionAt(p, i).totalSeconds / 60;
        if (m < lo) lo = m;
        if (m > hi) hi = m;
      }
      w('- ${p.id}: hedef ${p.minutes} dk → ${lo.toStringAsFixed(1)}–${hi.toStringAsFixed(1)} dk');
    }

    final f = File('docs/review/evenly_exercise_journey_audit_raw.txt')..createSync(recursive: true);
    f.writeAsStringSync(out.toString());
    expect(out.isNotEmpty, true);
  });
}
