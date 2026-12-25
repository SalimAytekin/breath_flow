import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/capacity.dart' show Tier;
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';

/// İlerleme önerisi: hesaplar gerçek kayıt türünden ([ExerciseLog]) çıkar,
/// örnek kullanıcının verisi elle yazılmıştır (onaylanana kadar uygulamada yok).

/// Ağırlık ve tekrarı tek ölçekte karşılaştırır (Epley); yalnız sıralama ve
/// grafik yüksekliği için, ekranda sayı olarak yazılmaz.
double power(SetResult s) => s.kg == null ? s.amount.toDouble() : s.kg! * (1 + s.amount / 30);

SetResult topSet(ExerciseLog l) => l.sets.reduce((a, b) => power(b) > power(a) ? b : a);

/// Tek hareketin gidişi: her antrenmanın en iyi seti, eskiden yeniye.
class MoveTrend {
  final Exercise exercise;
  final List<ExerciseLog> logs;
  MoveTrend(this.exercise, this.logs);

  List<SetResult> get tops => [for (final l in logs) topSet(l)];
  SetResult get first => tops.first;
  SetResult get last => tops.last;
  double get gain => power(last) / power(first) - 1;
  bool get timed => logs.last.timed;

  /// O gün bütün eski setleri geçti mi (ilk kayıt rekor sayılmaz).
  bool isRecord(int i) => i > 0 && tops.take(i).every((s) => power(s) < power(tops[i]));

  String unit(SetResult s) => timed ? '${s.amount} sn' : (s.kg == null ? '${s.amount} tekrar' : '${kgText(s.kg!)} kg × ${s.amount}');

  String get change {
    if (first.kg != null && last.kg != first.kg) return '+${kgText(last.kg! - first.kg!)} kg';
    final d = last.amount - first.amount;
    return '${d > 0 ? '+' : ''}$d ${timed ? 'sn' : 'tekrar'}';
  }

  /// Bir önceki sefere göre fark: "+2 kg", "+1 tekrar", "aynı".
  String versusLast(int i) {
    if (i == 0) return 'ilk kez';
    final a = tops[i - 1], b = tops[i];
    String signed(num v, String u) => '${v > 0 ? '+' : '−'}${kgText(v.abs().toDouble())} $u';
    if (a.kg != b.kg && a.kg != null && b.kg != null) return signed(b.kg! - a.kg!, 'kg');
    return b.amount == a.amount ? 'aynı' : signed(b.amount - a.amount, timed ? 'sn' : 'tekrar');
  }

  static List<MoveTrend> of(List<ExerciseLog> logs, Map<String, Exercise> ex) {
    final by = <String, List<ExerciseLog>>{};
    for (final l in logs) {
      if (l.sets.isNotEmpty && ex.containsKey(l.exerciseId)) (by[l.exerciseId] ??= []).add(l);
    }
    return [
      for (final e in by.entries) MoveTrend(ex[e.key]!, e.value..sort((a, b) => a.at.compareTo(b.at))),
    ];
  }
}

String kgText(double v) => (v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1)).replaceAll('.', ',');

/// Son [weeks] haftada kas grubuna düşen haftalık ortalama set ve motorun o kişi
/// için en az istediği set. İkisi de motorun kendi sayımı ([setShare], [volumeTarget]).
List<(String, double, double)> weeklySets(List<ExerciseLog> logs, Map<String, Exercise> ex, DateTime now, {int weeks = 4, Tier tier = Tier.c1, int phase = 1}) {
  const names = {
    'chest': 'Göğüs', 'back': 'Sırt', 'shoulders': 'Omuz', 'biceps': 'Pazı', 'triceps': 'Arka kol',
    'quads': 'Ön bacak', 'hamstrings': 'Arka bacak', 'glutes': 'Kalça', 'calves': 'Baldır', 'core': 'Karın',
  };
  final sum = <String, double>{};
  final from = now.subtract(Duration(days: 7 * weeks));
  for (final l in logs.where((l) => l.at.isAfter(from))) {
    setShare(ex[l.exerciseId]!).forEach((g, w) => sum[g] = (sum[g] ?? 0) + w * l.sets.length / weeks);
  }
  return [for (final e in names.entries) (e.value, sum[e.key] ?? 0, volumeTarget(e.key, tier, phase, 1).min)];
}

/// Kilonun gidişi: her gün için yakın tartılardan geçen doğru (yerel doğrusal
/// ortalama). Günlük oynama gider, çizgi gerçek kilonun gerisinde kalmaz.
List<double> weightTrend(List<WeightEntry> log, {double reach = 16}) {
  double at(DateTime d) {
    var sw = 0.0, sx = 0.0, sy = 0.0, sxx = 0.0, sxy = 0.0;
    for (final e in log) {
      final x = e.at.difference(d).inHours / 24;
      final u = x.abs() / reach;
      if (u >= 1) continue;
      final w = (1 - u * u * u) * (1 - u * u * u);
      sw += w;
      sx += w * x;
      sy += w * e.kg;
      sxx += w * x * x;
      sxy += w * x * e.kg;
    }
    final det = sw * sxx - sx * sx;
    return det.abs() < 1e-9 ? sy / sw : (sxx * sy - sx * sxy) / det;
  }

  return [for (final e in log) at(e.at)];
}

// ── Örnek kullanıcı: 10 haftadır evde dambılla çalışıyor ──

class SampleUser {
  final BodyProfile profile;
  final BodyProgress progress;
  final List<ExerciseLog> logs;
  const SampleUser(this.profile, this.progress, this.logs);
}

SampleUser sampleUser(Map<String, Exercise> ex, {bool beginner = false}) {
  final now = DateTime.now();
  final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
  final perWeek = beginner ? const [2] : const [3, 2, 3, 3, 1, 3, 3, 3, 3, 2]; // eskiden yeniye
  const days = [0, 2, 4];
  const plans = [
    ('Üst vücut', ['push', 'dumbbell_row', 'dumbbell_shoulder_press', 'hammer_curl', 'plank']),
    ('Alt vücut', ['goblet_squat', 'dumbbell_rdl', 'reverse_lunge', 'glute_bridge', 'dead_bug']),
    ('Tüm vücut', ['goblet_squat', 'push', 'dumbbell_row', 'dumbbell_rdl', 'plank']),
  ];
  // Hareketin n. antrenmanındaki en iyi set.
  const kg = {
    'goblet_squat': [(8, 10), (8, 12), (10, 10), (10, 10), (10, 9), (10, 12), (10, 12), (12, 9), (12, 10), (12, 10), (12, 9), (12, 11), (12, 12), (12, 12), (14, 9), (14, 9), (14, 10), (14, 10)],
    'dumbbell_row': [(8, 10), (8, 11), (8, 11), (8, 12), (10, 9), (10, 8), (10, 10), (10, 10), (10, 11), (10, 12), (10, 11), (12, 9), (12, 9), (12, 10), (12, 10), (12, 11), (12, 11)],
    'dumbbell_shoulder_press': [(6, 8), (6, 9), (6, 10), (6, 10), (6, 12), (8, 8), (8, 8), (8, 9), (8, 10), (8, 10)],
    'hammer_curl': [(6, 10), (6, 11), (6, 12), (8, 8), (8, 9), (8, 9), (8, 10), (8, 11), (8, 12), (8, 12)],
    'dumbbell_rdl': [(10, 10), (10, 12), (12, 10), (12, 10), (12, 9), (12, 12), (12, 12), (14, 10), (14, 9), (14, 11), (14, 12), (14, 12), (16, 9), (16, 10), (16, 10), (16, 11), (16, 11)],
  };
  const reps = {
    'knee_push_up': [8, 9, 10, 11, 12],
    'push_up': [5, 6, 6, 5, 7, 8, 8, 8, 9, 10, 9, 11, 12],
    'reverse_lunge': [8, 8, 9, 10, 10, 10, 11, 12, 12],
    'glute_bridge': [12, 12, 14, 14, 15, 15, 16, 16, 18],
    'dead_bug': [8, 8, 9, 10, 10, 10, 11, 12, 12],
    'plank': [25, 28, 30, 28, 30, 35, 35, 32, 38, 40, 42, 40, 45, 45, 45, 50, 50],
  };
  final count = <String, int>{};
  final logs = <ExerciseLog>[];
  final p = BodyProgress(persist: false)..activeProgramId = BodyProgress.journeyId;
  var n = 0;
  for (final (w, sessions) in perWeek.indexed) {
    for (var i = 0; i < sessions; i++) {
      final last = w == perWeek.length - 1;
      final offset = last ? [0, 2][i].clamp(0, now.weekday - 1) : days[i];
      final at = DateTime(monday.year, monday.month, monday.day - 7 * (perWeek.length - 1 - w) + offset, 18, 40);
      final (title, moves) = plans[n % 3];
      for (final (k, m) in moves.indexed) {
        var id = m;
        if (m == 'push') id = (count['push_up'] ?? 0) > 0 || (count['knee_push_up'] ?? 0) >= 5 ? 'push_up' : 'knee_push_up';
        final c = count[id] = (count[id] ?? 0) + 1;
        final timed = id == 'plank';
        List<SetResult> sets;
        if (kg[id] != null) {
          final (load, r) = kg[id]![(c - 1).clamp(0, kg[id]!.length - 1)];
          sets = [for (final d in const [0, 1, 1]) SetResult(r - d, kg: load.toDouble())];
        } else {
          final r = reps[id]![(c - 1).clamp(0, reps[id]!.length - 1)];
          sets = [for (final d in const [0, 1, 2]) SetResult(r - d * (timed ? 5 : 1))];
        }
        logs.add(ExerciseLog(
          exerciseId: id, family: ex[id]!.family, at: at.add(Duration(minutes: 5 * k)), index: n, setsPlanned: 3, setsDone: 3,
          target: sets.first.amount, done: ExerciseLog.averageOf(sets), timed: timed, loadKg: mainLoad(sets), sets: sets,
        ));
      }
      p.history.add(SessionRecord(at: at, title: title, programId: BodyProgress.journeyId, sessionIndex: n, seconds: (24 + (n * 5) % 9) * 60, exercises: 5));
      n++;
    }
  }
  p.history.sort((a, b) => b.at.compareTo(a.at));
  if (beginner) p.checkpoints.clear();
  p
    ..journeyAt = monday.subtract(const Duration(days: 63))
    ..completed[BodyProgress.journeyId] = n;
  final profile = BodyProfile()
    ..goals = [Goal.buildMuscle, Goal.loseWeight]
    ..onboardingDone = true
    ..daysPerWeek = 3
    ..targetWeightKg = 78;
  const noise = [0.0, 0.7, -0.4, 0.5, -0.6, 0.2, 0.8, -0.3, -0.7, 0.4, 0.1, -0.5, 0.6, -0.2];
  for (var i = beginner ? 27 : 0; i < 28; i++) {
    final kg = 85.6 - i * 0.15 + noise[i % noise.length] * 0.8;
    profile.weightLog.add(WeightEntry(now.subtract(Duration(days: ((27 - i) * 2.45).round(), hours: 10)), (kg * 10).round() / 10));
  }
  return SampleUser(profile, p, logs);
}
