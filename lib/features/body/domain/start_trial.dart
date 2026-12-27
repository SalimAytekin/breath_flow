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

  /// İlk denemenin ihtiyatlı referansı (tek dambıl, kg): yeni başlayan / düzenli çalışan.
  /// Kuvvet tahmini ya da hedef değildir; ağırlığı bilinen harekette kullanılmaz. Ara vermiş
  /// kişi yeni başlayanın değerini alır. Taşımalar süreli olduğu için denenmez, değerleri
  /// yalnız ağırlık penceresinin ilk adımıdır.
  static const _reference = <String, (double, double)>{
    'goblet_squat': (4, 8),
    'goblet_box_squat': (4, 8),
    'dumbbell_sumo_squat': (4, 8),
    'dumbbell_glute_bridge': (4, 8),
    'dumbbell_rdl': (3, 6),
    'dumbbell_row': (3, 6),
    'dumbbell_floor_press': (3, 6),
    'dumbbell_calf_raise': (4, 6),
    'dumbbell_reverse_lunge': (2, 4),
    'dumbbell_split_squat': (2, 4),
    'dumbbell_single_leg_rdl': (2, 4),
    'dumbbell_biceps_curl': (2, 4),
    'hammer_curl': (2, 4),
    'concentration_curl': (2, 4),
    'dumbbell_shoulder_press': (2, 4),
    'dumbbell_lateral_raise': (1, 2),
    'dumbbell_reverse_fly': (1, 2),
    'dumbbell_kickback': (1, 2),
    'dumbbell_lying_triceps_extension': (1, 2),
    'farmer_carry_march': (3, 6),
    'dumbbell_suitcase_carry': (3, 6),
    'dumbbell_thruster': (2, 4),
  };

  /// Hareketin deneme referansı; tabloda yoksa null (kişi seçer).
  static double? referenceKg(Exercise e, {bool trained = false}) {
    final r = _reference[e.id];
    return r == null ? null : (trained ? r.$2 : r.$1);
  }

  /// Hareket kişinin seviyesine uygun mu. Thruster yalnız düzenli çalışanda ya da kişisel plan
  /// verdiyse ([planned]; seviyeyi plan zaten denetler) denenir.
  static bool suits(Exercise e, {required bool trained, bool planned = false}) => e.id != 'dumbbell_thruster' || trained || planned;

  /// İlk denemenin ağırlığı: evdeki dambıllardan referansı aşmayan en ağırı. Evdekiler
  /// bilinmiyorsa ya da hepsi referanstan ağırsa null: hiçbiri önerilmez, kişi seçer.
  static double? startKg(Exercise e, List<double> owned, {bool trained = false}) {
    final most = referenceKg(e, trained: trained);
    if (most == null) return null;
    double? best;
    for (final x in owned) {
      if (x <= most + 0.01 && (best == null || x > best)) best = x;
    }
    return best;
  }

  /// "5+" cevabında artışın üst sınırı: alt vücut temel hareketinde %25, üst vücut temel
  /// hareketinde %20, izolasyonda %15. Yalnız denemede; ilerleme motorunun kuralı ayrıdır.
  static double raiseShare(Exercise e) => switch (e.family) {
    'squat' || 'hip_hinge' || 'bridge' || 'split_stance' || 'single_leg_hinge' => 0.25,
    'horizontal_push' || 'horizontal_pull' || 'vertical_push' || 'thruster' || 'carry' => 0.20,
    _ => 0.15,
  };

  /// Hiçbir harekette bundan büyük artış önerilmez (kg).
  static const maxRaise = 2.5;

  /// Uygun küçük artış: evdeki dambıllardan [raiseShare] ve [maxRaise] sınırını aşmayan ilk
  /// adım. Yoksa null.
  static double? heavier(Exercise e, double kg, List<double> owned) {
    final share = kg * raiseShare(e), limit = kg + (share > maxRaise ? maxRaise : share) + 0.001;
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
