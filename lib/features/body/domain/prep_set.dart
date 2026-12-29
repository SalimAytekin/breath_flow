import 'dart:math' as math;

import 'body_models.dart';
import 'session_builder.dart';
import 'set_tracking.dart';
import 'start_load.dart';

/// Hazırlık seti: ısınmayı kapatan ya da atlayan kişi ilk büyük ağırlıklı hareketi önce hafif
/// yapar. Çalışma seti değildir: kayda, rekora, ilerlemeye ve kilo sorusuna girmez (K-61).
class PrepSet {
  /// Hafif ağırlık; null: ağırlıksız.
  final double? kg;
  final int reps;
  const PrepSet({this.kg, required this.reps});

  static const maxReps = 8;

  /// Hazırlıktan sonra asıl ağırlığa geçme süresi; barda plaka takılır.
  static int rest(Exercise e) => usesBarbell(e) ? 60 : 30;

  static const _groups = <Set<String>>[
    {'squat', 'hip_hinge', 'bridge', 'split_stance', 'single_leg_hinge', 'thruster'},
    {'horizontal_push', 'vertical_push'},
    {'horizontal_pull'},
  ];

  /// Büyük hareketin bölgesi (bacak, itiş, çekiş); küçük kas ve taşıma hareketlerinde -1.
  static int groupOf(Exercise e) => _groups.indexWhere((g) => g.contains(e.family));

  static bool isHeavy(BuiltItem it) => tracksLoad(it.exercise) && userEndsSet(it) && groupOf(it.exercise) >= 0;

  /// [kg] ile çalışılacak hareketin hazırlığı; gerekmiyorsa ya da hafif seçenek yoksa null.
  static PrepSet? of(BuiltItem it, double? kg, {required List<double> owned, double? bar, bool trained = false}) {
    final e = it.exercise, light = usesBarbell(e) ? bar : StartRules.referenceKg(e, trained: trained);
    // Çalışma ağırlığı zaten ihtiyatlı ilk set kadar hafif.
    if (!isHeavy(it) || kg == null || (light != null && kg <= light + 0.01)) return null;
    final reps = math.min(maxReps, it.dosage.amount), half = _half(e, kg, owned, bar);
    // Hafifi yoksa bacak hareketi ağırlıksız yapılır; itiş ve çekişte ağırlıksız set bir işe yaramaz.
    return half == null && groupOf(e) != 0 ? null : PrepSet(kg: half, reps: reps);
  }

  /// Yarıya en yakın ağırlık (dörtte bir ile üçte iki arası). Barda önce boş bar: plaka sökülmez.
  static double? _half(Exercise e, double kg, List<double> owned, double? bar) {
    bool fits(double x) => x >= kg / 4 - 0.01 && x <= kg * 2 / 3 + 0.01;
    if (usesBarbell(e)) {
      if (bar == null) return null;
      if (fits(bar)) return bar;
      final x = (kg / 2 / StartRules.barStep).floor() * StartRules.barStep;
      return x > bar && fits(x) ? x : null;
    }
    double? best;
    for (final x in owned.where(fits)) {
      final d = (x - kg / 2).abs(), b = best == null ? null : (best - kg / 2).abs();
      if (b == null || d < b - 0.001 || (d < b + 0.001 && x < best!)) best = x;
    }
    return best;
  }

  /// Seansın hazırlık istenen hareketi: ilk büyük ağırlıklı hareket. Aynı bölge öncesinde
  /// çalıştıysa kaslar hazırdır, hazırlık yoktur.
  static PrepSet? find(List<BuiltItem> items, double? Function(Exercise e) load, {required List<double> owned, double? bar, bool trained = false}) {
    final main = [for (final it in items) if (it.block == BlockKind.main) it];
    final at = main.indexWhere(isHeavy);
    if (at < 0 || main.take(at).any((x) => groupOf(x.exercise) == groupOf(main[at].exercise))) return null;
    return of(main[at], load(main[at].exercise), owned: owned, bar: bar, trained: trained);
  }
}
