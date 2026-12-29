/// Hareket aileleri, merdivenler ve güvenlik uygunluğu (plan §4.4–4.5, K-16–K-21).
///
/// Merdiven içerikten türetilir: aynı ailedeki hareketler seviyeye göre sıralanır.
/// Ekipman bir "iz"dir: dambılı olan kullanıcı aynı ailede yüklü varyantı görür,
/// ama seviye tavanı ve hassasiyet kuralları hiçbir zaman gevşemez.
library;

import '../body_models.dart';
import '../body_regions.dart';
import '../session_builder.dart';
import 'capacity.dart';

const loadedGear = {Equipment.dumbbell, Equipment.barbell, Equipment.band};

bool isLoaded(Exercise e) => e.equipment.any(loadedGear.contains);

/// Ağırlık takibi yapılan hareket (dambıl/halter).
bool isWeighted(Exercise e) => e.equipment.contains(Equipment.dumbbell) || e.equipment.contains(Equipment.barbell);

/// Büyük kas grubu (haftalık hacim sayımı). Eklem etiketleri (mobilite) sayılmaz.
String? muscleGroup(String m) => switch (m) {
      'quads' => 'quads',
      'glutes' || 'glute_med' => 'glutes',
      'hamstrings' => 'hamstrings',
      'adductors' => 'adductors',
      'calves' => 'calves',
      'chest' => 'chest',
      'lats' || 'upper_back' || 'rear_delts' => 'back',
      'front_delts' || 'side_delts' => 'shoulders',
      'biceps' || 'forearms' => 'biceps',
      'triceps' => 'triceps',
      'abs' || 'obliques' || 'lower_back' => 'core',
      _ => null,
    };

Set<String> primaryGroups(Exercise e) => {for (final m in e.primaryMuscles) muscleGroup(m)}.whereType<String>().toSet();
Set<String> secondaryGroups(Exercise e) => {for (final m in e.secondaryMuscles) muscleGroup(m)}.whereType<String>().toSet()..removeAll(primaryGroups(e));

/// Hareketi kim, hangi koşulda yapabilir (motorun bütün seçimleri bundan geçer).
class Eligibility {
  final BuildContextData ctx;

  /// Yüksek darbeli hareket yok (K-21, muhafazakâr mod).
  final bool noImpact;

  /// Hassasiyet başlangıç dönemi: "later" hareketler henüz açılmaz (K-19).
  final bool sensitiveStart;

  /// Bu tarihten önceki 14 günde iki kez rahatsızlık bildirilen aileler (K-27).
  final Set<String> pausedFamilies;

  /// Hassasiyetli bölgede son 2 haftada rahatsızlık var mı ("later" hareketler kapanır).
  final bool recentKneeDiscomfort;
  final bool recentBackDiscomfort;
  final Set<String> excluded;

  const Eligibility({
    required this.ctx,
    this.noImpact = false,
    this.sensitiveStart = false,
    this.pausedFamilies = const {},
    this.recentKneeDiscomfort = false,
    this.recentBackDiscomfort = false,
    this.excluded = const {},
  });

  /// Aynı kişi, başka alet ya da tercihle (bkz. session_maker.dart).
  Eligibility within(BuildContextData ctx) => Eligibility(
        ctx: ctx,
        noImpact: noImpact,
        sensitiveStart: sensitiveStart,
        pausedFamilies: pausedFamilies,
        recentKneeDiscomfort: recentKneeDiscomfort,
        recentBackDiscomfort: recentBackDiscomfort,
        excluded: excluded,
      );

  bool get _knee => ctx.preferences.contains(MovementPreference.kneeFriendly);
  bool get _back => ctx.preferences.contains(MovementPreference.backFriendly);

  bool _suitable(Suitability s, bool sensitive, bool recentDiscomfort) {
    if (!sensitive) return true;
    return switch (s) {
      Suitability.ok => true,
      Suitability.later => !sensitiveStart && !recentDiscomfort,
      Suitability.avoid => false,
    };
  }

  /// Güvenlik ve tercih açısından uygun mu (seviye tavanı ayrı).
  bool safe(Exercise e) {
    if (e.manualOnly || e.isBreathing) return false;
    if (SessionBuilder.conflicts(e, ctx) || hasRealTool(e, ctx.equipment)) return false;
    if (e.highImpact && noImpact) return false;
    if (!_suitable(e.knee, _knee, recentKneeDiscomfort)) return false;
    if (!_suitable(e.back, _back, recentBackDiscomfort)) return false;
    if (excluded.contains(e.id)) return false;
    if (e.family != null && pausedFamilies.contains(e.family)) return false;
    return true;
  }
}

/// Faz ve kademeye göre izin verilen en yüksek seviye.
int levelCap({required int phaseIndex, required Capacity cap}) {
  if (cap.conservative) return phaseIndex == 0 ? 1 : 2;
  return switch (phaseIndex) {
    0 => cap.startLevel,
    1 => 2,
    _ => cap.tier == Tier.c3 || cap.tier == Tier.c2 ? 3 : 2,
  };
}

/// Ailenin merdiveni: seviye, sonra (yüklü olmayan önce), sonra kimlik.
List<Exercise> ladder(String family, Map<String, Exercise> ex) =>
    ex.values.where((e) => e.family == family && !e.manualOnly).toList()
      ..sort((a, b) => a.level != b.level ? a.level.compareTo(b.level) : (isLoaded(a) != isLoaded(b) ? (isLoaded(a) ? 1 : -1) : a.id.compareTo(b.id)));

const coreFamilyPatterns = {MovementPattern.coreAntiExt, MovementPattern.coreAntiRot, MovementPattern.coreFlex};

/// Kuvvet rolünün kabul ettiği kalıplar.
bool isStrengthPattern(MovementPattern? p) => const {
      MovementPattern.squat,
      MovementPattern.lunge,
      MovementPattern.hinge,
      MovementPattern.pushH,
      MovementPattern.pushV,
      MovementPattern.pullH,
      MovementPattern.accessory,
      MovementPattern.carry,
    }.contains(p);
