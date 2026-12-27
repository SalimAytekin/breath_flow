import 'body_models.dart';
import 'home_weights.dart';
import 'session_builder.dart';
import 'set_tracking.dart';

/// "Başlangıç ağırlıklarını bul": ağırlık geçmişi olmayan dambıllı hareket için, ısınmadan
/// sonra isteğe bağlı kısa deneme setleri.
///
/// Denemenin sonucu yalnız başlangıç referansıdır: harekete ait kayda ([ExerciseLog]),
/// rekora, haftalık hedefe ve ilerlemeye girmez. Hareket gerçekten yapılınca yerini
/// gerçek sonuç alır (bkz. [workingLoad]).

/// "Kaç tekrar daha yapabilirdin?": 5+, 2–4, 0–1, tamamlayamadım, emin değilim.
enum TrialAnswer { easy, right, hard, failed, unsure }

/// Tek deneme seti. [reps]: yalnız hedefe ulaştıysa ya da kamera saydıysa bilinir.
class TrialSet {
  final double kg;
  final int? reps;
  final TrialAnswer answer;
  const TrialSet(this.kg, this.answer, {this.reps});

  /// Gerçek bir çalışma seti kadar yordu mu.
  bool get tiring => answer == TrialAnswer.right || answer == TrialAnswer.hard || answer == TrialAnswer.failed;

  Map<String, dynamic> toJson() => {'kg': kg, 'a': answer.name, if (reps != null) 'r': reps};

  static TrialSet? fromJson(Object? j) {
    if (j is! Map || j['kg'] is! num) return null;
    final a = TrialAnswer.values.where((x) => x.name == j['a']).firstOrNull;
    return a == null ? null : TrialSet((j['kg'] as num).toDouble(), a, reps: (j['r'] as num?)?.toInt());
  }
}

/// Bir hareketin deneme kaydı; kişisel plan, hazır program ve kendi seansında ortaktır.
/// [sets] boşsa deneme yalnız önerildi (atlandı): bir daha kendiliğinden önerilmez.
class StartTrial {
  final DateTime at;

  /// Denemeden çıkan başlangıç ağırlığı.
  final double? kg;
  final List<TrialSet> sets;
  const StartTrial({required this.at, this.kg, this.sets = const []});

  bool get done => sets.isNotEmpty;

  Map<String, dynamic> toJson() => {'at': at.toIso8601String(), if (kg != null) 'kg': kg, if (done) 'sets': [for (final s in sets) s.toJson()]};

  static StartTrial? fromJson(Object? j) {
    final at = j is Map && j['at'] is String ? DateTime.tryParse(j['at'] as String) : null;
    if (at == null) return null;
    final kg = (j as Map)['kg'], sets = j['sets'];
    return StartTrial(
      at: at,
      kg: kg is num && kg >= minLoadKg && kg <= maxLoadKg ? kg.toDouble() : null,
      sets: [if (sets is List) for (final s in sets) if (TrialSet.fromJson(s) case final t?) t],
    );
  }
}

/// Denemeden çıkan sonuç. [lightest]: evdeki en hafif dambıl da ağır geldi.
enum TrialVerdict { fits, light, heavy, lightest, unsure }

class TrialAdvice {
  final TrialVerdict verdict;

  /// Bugün önerilen ağırlık. Kişi başkasını seçebilir.
  final double kg;

  /// İsteğe bağlı tek ek denemenin ağırlığı; yoksa null.
  final double? retry;

  /// Evde bir üst dambıl var ama farkı büyük.
  final bool gap;

  /// Daha hafifi gerekiyor ama evdeki dambıllar bilinmiyor: kişi seçer.
  final bool pick;
  const TrialAdvice(this.verdict, this.kg, {this.retry, this.gap = false, this.pick = false});
}

abstract final class TrialRules {
  /// Bir seansta en çok bu kadar harekette deneme.
  static const maxMoves = 2;

  /// İlk deneme ve en çok bir ek deneme.
  static const maxAttempts = 2;

  /// Ağırlığı alıp yerini almaya zaman.
  static const readySeconds = 30;

  /// Aynı hareketin iki denemesi arasında (ve denemeden sonra o hareketle başlarken) en az dinlenme.
  static const minRest = 60;

  /// Deneme yalnız tekrarla yapılan dambıllı ana harekette anlamlıdır (taşımalar süreli).
  static bool canTry(BuiltItem it) => usesDumbbells(it.exercise) && !usesBarbell(it.exercise) && userEndsSet(it);

  /// Kendiliğinden önerilecek hareketler: ağırlığı bilinmeyen ([known] değil) ve daha önce
  /// hiç sorulmamış ilk [maxMoves] hareket.
  static List<Exercise> offer(Iterable<BuiltItem> items, {required bool Function(Exercise e) known, required Map<String, StartTrial> asked}) {
    final out = <Exercise>[];
    for (final it in items) {
      final e = it.exercise;
      if (out.length >= maxMoves) break;
      if (canTry(it) && !asked.containsKey(e.id) && !known(e) && out.every((x) => x.id != e.id)) out.add(e);
    }
    return out;
  }

  static bool _legs(Exercise e) => const {'squat', 'hip_hinge', 'bridge', 'calf_raise', 'split_stance', 'single_leg_hinge'}.contains(e.family);

  /// İlk deneme için hafif sayılan kilo (tek dambıl). Hedef ağırlık değildir; kişi dilerse
  /// değiştirir. Düzenli çalışan biraz daha yukarıdan başlar.
  static double lightKg(Exercise e, {bool trained = false}) =>
      (trained ? 1.6 : 1) *
      switch (e.family) {
        'squat' || 'hip_hinge' || 'bridge' || 'calf_raise' || 'horizontal_pull' => 5,
        'split_stance' || 'single_leg_hinge' || 'horizontal_push' => 4,
        'scapular_pull' || 'shoulder_abduction' || 'elbow_extension' => 2,
        _ => 3,
      };

  /// İlk denemenin ağırlığı: evdeki dambıllardan hafif sayılanı aşmayan en ağırı, yoksa en
  /// hafifi. Evdekiler bilinmiyorsa null: kişi seçer.
  static double? startKg(Exercise e, List<double> owned, {bool trained = false}) {
    if (owned.isEmpty) return null;
    final want = lightKg(e, trained: trained) + 0.01;
    double? best;
    for (final x in owned) {
      if (x <= want && (best == null || x > best)) best = x;
    }
    return best ?? owned.reduce((a, b) => a < b ? a : b);
  }

  /// Evdeki en hafif dambıl da bu hareket için ağır olabilir.
  static bool mayBeHeavy(Exercise e, double kg, {bool trained = false}) => kg > lightKg(e, trained: trained) * 1.3;

  /// Uygun küçük artış: evdeki dambıllardan, bacakta yarısını, üst vücutta üçte birini ve
  /// hiçbirinde 2,5 kiloyu aşmayan (en az bir kiloluk) ilk adım. Yoksa null.
  static double? heavier(Exercise e, double kg, List<double> owned) {
    final share = kg * (_legs(e) ? 0.5 : 0.34);
    final limit = kg + (share < 1 ? 1 : (share > 2.5 ? 2.5 : share)) + 0.01;
    final fit = [for (final x in owned) if (x > kg + 0.01 && x <= limit) x]..sort();
    return fit.where((x) => x >= kg + 0.9).firstOrNull ?? fit.lastOrNull;
  }

  /// Bir hafif dambıl: en az bir kilo (ağırda onda bir) daha hafif; o yoksa bir önceki.
  static double? lighter(double kg, List<double> owned) {
    final most = kg - (kg > 10 ? kg * 0.1 : 1) + 0.01;
    double? best;
    for (final x in owned) {
      if (x <= most && (best == null || x > best)) best = x;
    }
    return best ?? prevDumbbell(owned, kg);
  }

  /// [sets]: bu harekette bugün yapılan denemeler (sonuncusu az önceki).
  static TrialAdvice advise(Exercise e, List<TrialSet> sets, List<double> owned) {
    final now = sets.last, kg = now.kg, again = sets.length < maxAttempts;
    switch (now.answer) {
      case TrialAnswer.right:
        return TrialAdvice(TrialVerdict.fits, kg);
      case TrialAnswer.unsure:
        return TrialAdvice(TrialVerdict.unsure, kg);
      case TrialAnswer.easy:
        final up = again ? heavier(e, kg, owned) : null;
        return TrialAdvice(TrialVerdict.light, kg, retry: up, gap: again && up == null && nextDumbbell(owned, kg) != null);
      case TrialAnswer.hard:
      case TrialAnswer.failed:
        // İlk denemede kolay gelen ağırlık biliniyorsa ona dönülür.
        final known = [for (final s in sets) if (s.answer == TrialAnswer.easy && s.kg < kg) s.kg].lastOrNull;
        final down = known ?? lighter(kg, owned);
        if (down != null) return TrialAdvice(TrialVerdict.heavy, down, retry: again ? down : null);
        return owned.isEmpty && kg > minLoadKg ? TrialAdvice(TrialVerdict.heavy, kg, pick: true) : TrialAdvice(TrialVerdict.lightest, kg);
    }
  }

  /// Yoran bir deneme bugünkü setlerden birinin yerine geçer (en az iki set kalır).
  static bool replacesSet(int planned, List<TrialSet> sets) => planned >= 3 && sets.any((s) => s.tiring);
}
