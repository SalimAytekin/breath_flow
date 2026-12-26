// Kurulumda ne seçilirse seçilsin plan uygun mu? Cevapların bütün değerleri,
// birleşimleri rastgele ama sabit tohumla örneklenerek; ilk haftadan 12. haftaya.
import 'dart:math';

import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/capacity.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../review/fixtures/audit_profiles.dart';

void main() {
  final ex = loadExercises();
  final eng = V2JourneyEngine(ex);
  final start = DateTime(2026, 1, 5);
  final rnd = Random(7);
  T pick<T>(List<T> v) => v[rnd.nextInt(v.length)];
  Set<T> some<T>(List<T> v, double p) => {for (final x in v) if (rnd.nextDouble() < p) x};

  JourneyUser user() {
    final goals = [...Goal.values]..shuffle(rnd);
    final gear = some(const [Equipment.mat, Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell], 0.35);
    return JourneyUser(
      goals: goals.take(1 + rnd.nextInt(3)).toList(),
      experience: pick(Experience.values),
      activeDays: pick(const [0, 1, 3]),
      minutes: pick(const [10, 15, 20, 30, 45]),
      daysPerWeek: 2 + rnd.nextInt(5),
      equipment: gear.isEmpty ? const {Equipment.none} : gear,
      preferences: some(MovementPreference.values, 0.2),
      dumbbells: gear.contains(Equipment.dumbbell) ? pick(const <List<double>>[[], [4], [5, 10, 15]]) : const [],
    );
  }

  String say(JourneyUser u) =>
      '${u.goals.map((g) => g.name).join('>')} ${u.experience.name}/${u.activeDays} ${u.minutes}dk x${u.daysPerWeek} ${u.equipment.map((e) => e.name).join('+')} [${u.preferences.map((e) => e.name).join(',')}] ${u.dumbbells ?? ''}';

  // Kilo ve kondisyon hedefinde büyük kasları çalıştıran her hareket hedefe hizmet eder.
  bool serves(Exercise e, Goal g) =>
      e.goals.contains(g) || ((g == Goal.loseWeight || g == Goal.conditioning) && (compoundPatterns.contains(e.pattern) || e.pattern == MovementPattern.cardio));

  test('1500 farklı kurulum: ekipman, tercih, düzey, süre ve hedef her seansta tutuyor', () {
    final bad = <String, List<String>>{};
    var shortByYtw = 0;
    for (var n = 0; n < 1500; n++) {
      final u = user();
      final per = u.daysPerWeek, cap = Capacity.of(u.experience, u.activeDays);
      final seen = <String>{};
      for (final week in const [0, 1, 3, 6, 11]) {
        var onGoal = 0;
        for (var d = 0; d < per; d++) {
          final i = week * per + d;
          final s = eng.session(u, JourneyHistory(startedAt: start), i, now: start.add(Duration(days: week * 7 + d)));
          void fail(String k, String v) => (bad[k] ??= []).add('$v · ${say(u)} · hafta ${week + 1} gün ${d + 1}');
          final main = s.built.block(BlockKind.main).map((x) => x.exercise).toList();
          if (main.length < (u.minutes >= 20 ? 3 : 2)) {
            // Bilinen ve karar bekleyen durum (docs/review/EGZERSIZ_KUTUPHANESI_SON.md, bölüm 2):
            // Y-T-W gerçek süresiyle sayılınca 20 dakikalık ekipmansız üst vücut gününde
            // üçüncü harekete yer kalmayabiliyor. Süre yine doluyor.
            final ytw = u.minutes == 20 && main.length == 2 && main.any((e) => e.id == 'ytw_raise') && s.built.totalSeconds >= u.minutes * 60 * 0.8;
            ytw ? shortByYtw++ : fail('ana bölüm kısa', '${main.map((e) => e.id)} ${s.notes}');
          }
          if (s.built.block(BlockKind.warmup).isEmpty) fail('ısınma yok', '${main.length}');
          if (main.map((e) => e.id).toSet().length != main.length) fail('aynı hareket iki kez', '${main.map((e) => e.id)}');
          if (s.built.totalSeconds > u.minutes * 60 + 30) fail('süre aşıldı', '${s.built.totalSeconds}');
          // Üst sınır haftalık kas hacmidir: süre dolsun diye güvenli set sayısı aşılmaz (K-43).
          if (s.built.totalSeconds < u.minutes * 60 * (cap.tier.index < Tier.c2.index ? 0.38 : 0.45)) fail('süre çok kısa', '${s.built.totalSeconds ~/ 60} dk ${s.notes}');
          if (main.any((e) => serves(e, u.goals.first))) onGoal++;
          for (final it in s.built.items) {
            final e = it.exercise;
            final missing = e.equipment.where((q) => q != Equipment.none && q != Equipment.wall && !u.equipment.contains(q));
            if (missing.isNotEmpty) fail('olmayan ekipman', '${e.id} ${missing.map((q) => q.name)}');
            if (e.position == Position.floor && u.preferences.contains(MovementPreference.noFloor)) fail('yerde', e.id);
            if (e.highImpact && (u.preferences.contains(MovementPreference.noJumping) || u.preferences.contains(MovementPreference.quiet))) fail('zıplama', e.id);
            if (u.preferences.contains(MovementPreference.kneeFriendly) && e.knee == Suitability.avoid) fail('dize uygunsuz', e.id);
            if (u.preferences.contains(MovementPreference.backFriendly) && e.back == Suitability.avoid) fail('bele uygunsuz', e.id);
            if (week == 0 && it.block == BlockKind.main && e.level > cap.startLevel) fail('ilk hafta düzeyin üstünde', '${e.id} ${e.level}>${cap.startLevel}');
            if (it.sets < 1 || it.dosage.amount < 1) fail('boş set', e.id);
          }
          seen.add(s.built.items.map((x) => x.exercise.id).join());
        }
        // Toparlanma ve ikincil hedef günleri dışında her gün ana hedefe çalışır.
        if (onGoal * 2 < per - 1) (bad['hedefe yeterince çalışılmıyor'] ??= []).add('$onGoal/$per · ${say(u)} · hafta ${week + 1}');
      }
      if (seen.length < 4) (bad['hep aynı seans'] ??= []).add('${seen.length} · ${say(u)}');
    }
    bad.forEach((k, v) => print('$k: ${v.length}\n   ${v.take(6).join('\n   ')}'));
    expect(shortByYtw, lessThanOrEqualTo(3), reason: 'Y-T-W yüzünden iki harekete düşen seanslar arttı');
    expect(bad.keys, isEmpty);
  });
}
