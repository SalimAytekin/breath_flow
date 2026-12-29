import 'body_models.dart';
import 'journey_v2/performance.dart';
import 'set_tracking.dart';

/// Yeni bir hareketin çalışma ağırlığı antrenmanın içinde bulunur: ilk set ihtiyatlı bir
/// kiloyla yapılır, dinlenirken "6 kg nasıl geldi?" diye sorulur, cevaba göre sıradaki setin
/// kilosu ayarlanır. "Tam" denince soru biter ve hareket bir dahaki sefere o kiloyla başlar.
///
/// Bu setler gerçek settir ve kendi ağırlığıyla kaydedilir. Kurallar yalnız kilo bulunana
/// kadar geçerlidir; sonrası ilerleme motorunundur.

/// Biten setten sonra kaç tekrar daha yapılabilirdi: 10+, 5–9, 2–4, zor bitti.
enum LoadFeel { veryLight, light, right, heavy }

/// Cevabı verilmiş bir set.
class FeltSet {
  final double kg;
  final LoadFeel feel;
  const FeltSet(this.kg, this.feel);

  Map<String, dynamic> toJson() => {'kg': kg, 'a': feel.name};

  static FeltSet? fromJson(Object? j) {
    if (j is! Map || j['kg'] is! num) return null;
    final feel = switch (j['a']) {
      'easy' => LoadFeel.light, // eski deneme setlerinin cevapları
      'hard' || 'failed' => LoadFeel.heavy,
      final a => LoadFeel.values.where((x) => x.name == a).firstOrNull,
    };
    return feel == null ? null : FeltSet((j['kg'] as num).toDouble(), feel);
  }
}

/// Hareketin bulunan (ya da aranmakta olan) ağırlığı; kişisel plan, hazır program ve kendi
/// seansında ortaktır.
class StartLoad {
  /// Son cevabın anı.
  final DateTime at;

  /// Sıradaki setin ağırlığı; antrenman bittiyse bir dahaki seferin.
  final double? kg;

  /// Arama bitti: soru bir daha gelmez.
  final bool found;
  final List<FeltSet> sets;
  const StartLoad({required this.at, this.kg, this.found = false, this.sets = const []});

  /// Cevabın verildiği antrenmanın kaydı en geç bu kadar sonra yazılmıştır.
  static const span = Duration(hours: 6);

  /// Son kayıt cevabın verildiği antrenmana aitse sıradaki kiloyu bu cevap belirler.
  bool holds(ExerciseLog? last) => kg != null && (last == null || last.at.isBefore(at.add(span)));

  /// Kişi − ve + ile ya da pencereden başka bir kilo seçti: denenmemiş kilo bir sonraki
  /// setten sonra yeniden sorulur.
  StartLoad withKg(double v) =>
      StartLoad(at: at, kg: v, found: v == kg ? found : sets.isNotEmpty && sets.last.kg == v && sets.last.feel == LoadFeel.right, sets: sets);

  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    if (kg != null) 'kg': kg,
    'found': found,
    if (sets.isNotEmpty) 'sets': [for (final s in sets) s.toJson()],
  };

  static StartLoad? fromJson(Object? j) {
    final at = j is Map && j['at'] is String ? DateTime.tryParse(j['at'] as String) : null;
    if (at == null) return null;
    final v = (j as Map)['kg'], sets = j['sets'];
    final kg = v is num && v >= minLoadKg && v <= maxLoadKg ? v.toDouble() : null;
    return StartLoad(
      at: at,
      kg: kg,
      // Eski kayıtta kilo varsa deneme bitmiştir.
      found: j['found'] is bool ? j['found'] as bool : kg != null,
      sets: [if (sets is List) for (final s in sets) if (FeltSet.fromJson(s) case final t?) t],
    );
  }
}

/// Cevaptan sonra ne oldu.
enum StartMove {
  /// Kilo arttı.
  up,

  /// Kilo azaldı.
  down,

  /// "Tam": aynı kilo.
  right,

  /// Hafif geldi ama bir üst ağırlık büyük bir adım: aynı kiloyla tekrar artar.
  bigStep,

  /// Hafif geldi ama evde daha ağırı yok.
  heaviest,

  /// Ağır geldi ama evde daha hafifi yok.
  lightest,

  /// Evdeki ağırlıklar bilinmiyor: yenisini kişi seçer.
  pickUp,
  pickDown,
}

abstract final class StartRules {
  /// Bu kadar antrenmandan sonra soru bitmese de gelmez: gerisini ilerleme motoru yapar.
  static const maxWorkouts = 3;

  /// İlk setin ihtiyatlı referansı (tek dambıl, kg): yeni başlayan / düzenli çalışan. Kuvvet
  /// tahmini ya da hedef değildir; ağırlığı bilinen harekette kullanılmaz. Ara vermiş kişi
  /// yeni başlayanın değerini alır.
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

  /// Hareketin referansı; tabloda yoksa (halter dahil) null.
  static double? referenceKg(Exercise e, {bool trained = false}) {
    final r = _reference[e.id];
    return r == null ? null : (trained ? r.$2 : r.$1);
  }

  /// Hareket kişinin seviyesine uygun mu. Thruster'a kilo yalnız düzenli çalışanda ya da
  /// seansı motor kurduysa ([planned]; seviyeyi o zaten denetler) önerilir.
  static bool suits(Exercise e, {required bool trained, bool planned = false}) => e.id != 'dumbbell_thruster' || trained || planned;

  /// İlk setin ağırlığı. Dambılda evdekilerden referansı aşmayan en ağırı, hepsi daha ağırsa
  /// en hafifi (K-59); evdekiler bilinmiyorsa null, kişi seçer.
  /// Halterde boş barın kilosu ([bar]); bilinmiyorsa null.
  static double? startKg(Exercise e, List<double> owned, {double? bar, bool trained = false, bool planned = false}) {
    if (usesBarbell(e)) return bar;
    final most = referenceKg(e, trained: trained);
    if (most == null || !suits(e, trained: trained, planned: planned)) return null;
    double? best, least;
    for (final x in owned) {
      if (x <= most + 0.01 && (best == null || x > best)) best = x;
      if (least == null || x < least) least = x;
    }
    return best ?? least;
  }

  /// Kol, omuz yanı ve omuz arkası gibi küçük kaslar.
  static bool small(Exercise e) => const {'elbow_flexion', 'elbow_extension', 'shoulder_abduction', 'scapular_pull'}.contains(e.family);

  /// "Çok hafif": büyük kaslarda en çok %50, küçük kaslarda bir kilo (halterde bir adım).
  static const veryLightShare = 0.5;

  /// "Biraz hafif" cevabında artışın üst sınırı: alt vücut temel hareketinde %25, üst vücut
  /// temel hareketinde %20, izolasyonda %15; hiçbirinde [maxRaise] kilodan çok değil.
  static double raiseShare(Exercise e) => switch (e.family) {
    'squat' || 'hip_hinge' || 'bridge' || 'split_stance' || 'single_leg_hinge' => 0.25,
    'horizontal_push' || 'horizontal_pull' || 'vertical_push' || 'thruster' || 'carry' => 0.20,
    _ => 0.15,
  };
  static const maxRaise = 2.5;

  /// Halterde bir adım (iki yana eşit plaka).
  static const barStep = 2.5;

  static double raiseLimit(Exercise e, double kg, LoadFeel feel) {
    if (feel == LoadFeel.veryLight) return small(e) ? kg + (usesBarbell(e) ? barStep : 1) : kg * (1 + veryLightShare);
    final share = kg * raiseShare(e);
    return kg + (share > maxRaise ? maxRaise : share);
  }

  /// Sınırı aşmayan en ağır ağırlık. [below]: bu harekette ağır gelen kilo; ona yeniden
  /// çıkılmaz, aradaki kilolar ortadan denenir. Yoksa null.
  static double? heavier(Exercise e, double kg, LoadFeel feel, List<double> owned, {double? below}) {
    final limit = raiseLimit(e, kg, feel) + 0.001;
    final all = usesBarbell(e) ? [for (var x = kg + barStep; x <= limit; x += barStep) x] : owned;
    final ups = [for (final x in all) if (x > kg + 0.01 && x <= limit && (below == null || x < below - 0.01)) x]..sort();
    if (ups.isEmpty) return null;
    return below == null ? ups.last : ups.lastWhere((x) => x <= (kg + below) / 2 + 0.01, orElse: () => ups.first);
  }

  /// Bir hafif dambıl: en az bir kilo (ağırda onda bir) daha hafif; o yoksa bir önceki.
  /// Halterde bir adım az; boş barın altına inilmez.
  static double? lighter(Exercise e, double kg, List<double> owned, {double? bar}) {
    if (usesBarbell(e)) return kg - barStep >= (bar ?? barStep) - 0.01 ? kg - barStep : null;
    final most = kg - (kg > 10 ? kg * 0.1 : 1) + 0.01;
    double? best;
    for (final x in owned) {
      if (x <= most && (best == null || x > best)) best = x;
    }
    return best ?? prevDumbbell(owned, kg);
  }

  /// [kg] ile yapılan setin cevabı. [before]: aramanın önceki setleri.
  static (StartMove, StartLoad) answer(
    Exercise e,
    double kg,
    LoadFeel feel, {
    List<FeltSet> before = const [],
    required List<double> owned,
    double? bar,
    required DateTime at,
  }) {
    final sets = [...before, FeltSet(kg, feel)], known = usesBarbell(e) || owned.isNotEmpty;
    (StartMove, StartLoad) to(StartMove m, double next, {bool found = true}) => (m, StartLoad(at: at, kg: next, found: found, sets: sets));
    final tooHeavy = sets.where((s) => s.feel == LoadFeel.heavy).map((s) => s.kg).fold<double?>(null, (m, x) => m == null || x < m ? x : m);
    switch (feel) {
      case LoadFeel.right:
        return to(StartMove.right, kg);
      case LoadFeel.veryLight:
      case LoadFeel.light:
        if (!known) return to(StartMove.pickUp, kg, found: false);
        final up = heavier(e, kg, feel, owned, below: tooHeavy);
        if (up != null) return to(StartMove.up, up, found: false);
        final more = usesBarbell(e) || nextDumbbell(owned, kg) != null;
        return to(more ? StartMove.bigStep : StartMove.heaviest, kg);
      case LoadFeel.heavy:
        // Daha önce hafif gelen ağırlık biliniyorsa ona dönülür; arada denenmemiş bir kilo
        // yoksa arama biter.
        final easy = [for (final s in before) if (s.kg < kg - 0.01 && s.feel != LoadFeel.heavy) s];
        if (easy.isNotEmpty) {
          final back = easy.reduce((a, b) => b.kg >= a.kg ? b : a);
          return to(StartMove.down, back.kg, found: back.feel == LoadFeel.right || heavier(e, back.kg, back.feel, owned, below: tooHeavy) == null);
        }
        final down = lighter(e, kg, owned, bar: bar);
        if (down != null) return to(StartMove.down, down, found: false);
        return !known && kg > minLoadKg ? to(StartMove.pickDown, kg, found: false) : to(StartMove.lightest, kg);
    }
  }
}
