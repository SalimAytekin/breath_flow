// Haftalık kas grubu hacmi (çalışma seti) ve hedefleri.
//
// Sayım kuralı (V2_DECISIONS, hacim):
//  - Birincil kas grubu: 1 set.
//  - Anlamlı çalışan ikincil (sinerjist) grup: 0,5 set. Hangi grubun o kalıpta sinerjist
//    olduğu kalıba göre sınırlıdır; gövde/kavrama sabitlemesi sayılmaz.
//  - Isınma, soğuma, mobilite, esneme, kondisyon ve hafif aktivasyon hareketleri
//    çalışma seti değildir.
//
// Hedefler hipertrofi doz-yanıt literatürüne (haftada kas başına ~10+ set; yeni
// başlayanlarda daha azıyla anlamlı kazanım) ve ACSM'nin her büyük kas grubunu haftada
// en az 2 gün çalıştırma önerisine dayanır; kademe (C0–C3) ve faza göre ölçeklenir.
// Üst sınır gereksiz hacmi ve toparlanma riskini sınırlar.
import 'dart:math' as math;

import '../body_models.dart';
import 'capacity.dart';
import 'day_types.dart';

/// Raporlanan kas grupları.
const volumeGroups = ['chest', 'back', 'shoulders', 'biceps', 'triceps', 'quads', 'hamstrings', 'glutes', 'calves', 'core'];

/// Büyük gruplar (hedefi tam uygulanır); küçükler (kol, baldır, core) yarı hedefle.
const majorGroups = {'chest', 'back', 'shoulders', 'quads', 'hamstrings', 'glutes'};

/// Kas → grup. Ön kol, kalça fleksörü, adduktor ve ayak bileği raporlanmaz.
String? volumeGroup(String m) => switch (m) {
      'chest' => 'chest',
      // Arka omuz çekiş/kürek hareketleriyle çalışır: sırt grubunda sayılır.
      'lats' || 'upper_back' || 'rear_delts' => 'back',
      'front_delts' || 'side_delts' => 'shoulders',
      'biceps' => 'biceps',
      'triceps' => 'triceps',
      'quads' => 'quads',
      'hamstrings' => 'hamstrings',
      'glutes' || 'glute_med' => 'glutes',
      'calves' => 'calves',
      'abs' || 'obliques' || 'lower_back' => 'core',
      _ => null,
    };

/// Kalıba göre anlamlı sinerjistler (ikincil sayımda yalnız bunlar 0,5 sayılır).
Set<String> _synergists(MovementPattern p) => switch (p) {
      MovementPattern.pushH => const {'triceps', 'shoulders'},
      MovementPattern.pushV => const {'triceps', 'shoulders', 'chest'},
      MovementPattern.pullH => const {'biceps', 'shoulders', 'back'},
      MovementPattern.squat || MovementPattern.lunge => const {'glutes', 'quads'},
      MovementPattern.hinge => const {'hamstrings', 'glutes', 'quads', 'back'},
      MovementPattern.coreAntiExt || MovementPattern.coreAntiRot || MovementPattern.coreAntiLat || MovementPattern.coreFlex => const {'core'},
      _ => const {},
    };

/// Hipertrofi seti sayılmayan hafif aktivasyon hareketleri (izometrik ya da çok düşük yük).
const activationIds = {'quad_set', 'short_arc_quad', 'straight_leg_raise', 'seated_march'};

bool isWorkPattern(MovementPattern p) => switch (p) {
      MovementPattern.pushH ||
      MovementPattern.pushV ||
      MovementPattern.pullH ||
      MovementPattern.squat ||
      MovementPattern.lunge ||
      MovementPattern.hinge ||
      MovementPattern.carry ||
      MovementPattern.accessory ||
      MovementPattern.coreAntiExt ||
      MovementPattern.coreAntiRot ||
      MovementPattern.coreAntiLat ||
      MovementPattern.coreFlex =>
        true,
      _ => false,
    };

/// Bir hareketin bir setinin gruplara katkısı (birincil 1, sinerjist 0,5).
Map<String, double> setShare(Exercise e) {
  final pat = e.pattern;
  if (pat == null || !isWorkPattern(pat) || activationIds.contains(e.id)) return const {};
  final out = <String, double>{};
  final prim = {for (final m in e.primaryMuscles) volumeGroup(m)}.whereType<String>().toSet();
  for (final g in prim) {
    out[g] = 1;
  }
  final syn = _synergists(pat);
  for (final m in e.secondaryMuscles) {
    final g = volumeGroup(m);
    if (g == null || prim.contains(g) || !syn.contains(g)) continue;
    out[g] = 0.5;
  }
  return out;
}

/// Hareketin asıl çalıştırdığı gruplar.
Set<String> mainGroups(Exercise e) => {for (final x in setShare(e).entries) if (x.value == 1) x.key};

/// Çalışma rolü mü (ısınma/soğuma blokları zaten dışarıda; ana bloktaki mobilite,
/// esneme, kondisyon ve beceri yuvaları da sayılmaz).
bool isWorkRole(String role) => role == Role.primary.name || role == Role.secondary.name || role == Role.accessory.name || role == Role.core.name;

/// Hareket listesinden haftalık hacim: (hareket, set, rol adı).
Map<String, double> volumeOf(Iterable<(Exercise, int, String)> items) {
  final m = <String, double>{};
  for (final (e, sets, role) in items) {
    if (!isWorkRole(role)) continue;
    setShare(e).forEach((g, w) => m[g] = (m[g] ?? 0) + w * sets);
  }
  return m;
}

/// Haftalık hedef aralığı (çalışma seti). [muscleWeight]: kas hedefi birincil 1,
/// ikincil/üçüncül 0,5; kas hedefi yoksa 0 (yalnız üst sınır uygulanır).
class VolumeTarget {
  final double min;
  final double max;
  const VolumeTarget(this.min, this.max);
}

VolumeTarget volumeTarget(String group, Tier tier, int phaseIndex, double muscleWeight) {
  final base = switch (tier) { Tier.c0 => 4.0, Tier.c1 => 6.0, Tier.c2 => 8.0, Tier.c3 => 10.0 };
  final top = switch (tier) { Tier.c0 => 10.0, Tier.c1 => 12.0, Tier.c2 => 16.0, Tier.c3 => 20.0 };
  // Gelişim/Güç fazlarında alt sınır bir basamak (2 set) yükselir.
  final grown = math.min(top, base + (phaseIndex >= 1 ? 2 : 0));
  final share = majorGroups.contains(group) ? 1.0 : 0.5;
  // Kalça her alt vücut bileşik hareketinde birincildir (squat, lunge, menteşe, köprü):
  // üst sınırı %25 geniş; küçük gruplar dörtte üç.
  final cap = group == 'glutes' ? 1.25 : (majorGroups.contains(group) ? 1.0 : 0.75);
  return VolumeTarget(grown * share * muscleWeight, top * cap);
}

/// Gün tipinin çalıştırdığı gruplar: hacim dengesi bölünmüş yapıyı bozmaz
/// (alt vücut gününe biceps eklenmez).
Set<String> dayGroups(DayType t) => switch (t) {
      DayType.fullA || DayType.fullB || DayType.metabolic => const {'chest', 'back', 'shoulders', 'quads', 'hamstrings', 'glutes', 'core'},
      DayType.upperA || DayType.upperB => const {'chest', 'back', 'shoulders', 'biceps', 'triceps', 'core'},
      DayType.lowerA || DayType.lowerB => const {'quads', 'hamstrings', 'glutes', 'calves', 'core'},
      DayType.postureA || DayType.postureB => const {'back', 'shoulders', 'core'},
      _ => const {},
    };

/// Diz rehabilitasyonuna özgü aktivasyon aileleri (yalnız diz hassasiyeti, muhafazakâr).
const rehabFamilies = {'knee_extension', 'straight_leg_raise'};

/// Çok eklemli kalıplar (hacim dengesinde eklenen hareket "ikincil" rolüyle dozlanır).
const compoundPatterns = {
  MovementPattern.squat,
  MovementPattern.lunge,
  MovementPattern.hinge,
  MovementPattern.pushH,
  MovementPattern.pushV,
  MovementPattern.pullH,
};
