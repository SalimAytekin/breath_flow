/// V2 gün tipleri, yuvalar ve hedefe özgü haftalık yapı (plan §4.1–4.2, K-01, K-11).
library;

import '../body_models.dart';
import '../journey.dart';

/// Yuvanın programdaki rolü: doz, dinlenme ve sıralama buna göre belirlenir.
enum Role { skill, primary, secondary, accessory, core, conditioning, mobility, flexibility }

class SlotV2 {
  final Role role;
  final Set<MovementPattern> patterns;

  /// Boş değilse aday hareket bu ailelerden olmalı.
  final Set<String> families;

  /// Mobilite/esneme için bölge süzgeci (boşsa hepsi).
  final Set<String> areas;

  /// Bu yuvanın hizmet ettiği hedef (null: günün hedefi).
  final Goal? goal;

  /// Süre izin verirse eklenen uzatma yuvası (günün bölgesi/hedefiyle ilgili).
  final bool optional;

  const SlotV2(this.role, this.patterns, {this.families = const {}, this.areas = const {}, this.goal, this.optional = false});

  SlotV2 withGoal(Goal g) => SlotV2(role, patterns, families: families, areas: areas, goal: g, optional: optional);
}

enum DayType {
  fullA,
  fullB,
  upperA,
  upperB,
  lowerA,
  lowerB,
  metabolic,
  intervals,
  postureA,
  postureB,
  mobility,
  mobilityStrength,
  balanceA,
  balanceB,
  recovery,
}

const dayTypeNames = <DayType, LText>{
  DayType.fullA: LText({'tr': 'Tüm vücut (bacak, göğüs ve sırt)', 'en': 'Full body (legs, chest and back)', 'de': 'Ganzer Körper (Beine, Brust und Rücken)', 'es': 'Cuerpo entero (piernas, pecho y espalda)'}),
  DayType.fullB: LText({'tr': 'Tüm vücut (bacak, sırt ve omuz)', 'en': 'Full body (legs, back and shoulders)', 'de': 'Ganzer Körper (Beine, Rücken und Schultern)', 'es': 'Cuerpo entero (piernas, espalda y hombros)'}),
  DayType.upperA: LText({'tr': 'Üst vücut (göğüs, sırt ve kollar)', 'en': 'Upper body (chest, back and arms)', 'de': 'Oberkörper (Brust, Rücken und Arme)', 'es': 'Tren superior (pecho, espalda y brazos)'}),
  DayType.upperB: LText({'tr': 'Üst vücut (omuz, sırt ve kollar)', 'en': 'Upper body (shoulders, back and arms)', 'de': 'Oberkörper (Schultern, Rücken und Arme)', 'es': 'Tren superior (hombros, espalda y brazos)'}),
  DayType.lowerA: LText({'tr': 'Alt vücut (ön bacak ve kalça)', 'en': 'Lower body (quads and glutes)', 'de': 'Unterkörper (Oberschenkel vorn und Gesäß)', 'es': 'Tren inferior (cuádriceps y glúteos)'}),
  DayType.lowerB: LText({'tr': 'Alt vücut (arka bacak ve kalça)', 'en': 'Lower body (hamstrings and glutes)', 'de': 'Unterkörper (Oberschenkel hinten und Gesäß)', 'es': 'Tren inferior (isquiotibiales y glúteos)'}),
  DayType.metabolic: LText({'tr': 'Tüm vücudunu tempolu çalıştır', 'en': 'Full-body strength circuit', 'de': 'Kraftzirkel für den ganzen Körper', 'es': 'Circuito de fuerza de cuerpo entero'}),
  DayType.intervals: LText({'tr': 'Nabzını yükselt', 'en': 'Conditioning intervals', 'de': 'Konditionsintervalle', 'es': 'Intervalos de resistencia'}),
  DayType.postureA: LText({'tr': 'Sırtını güçlendir', 'en': 'Back and shoulder blades', 'de': 'Rücken und Schulterblätter', 'es': 'Espalda y escápulas'}),
  DayType.postureB: LText({'tr': 'Boynunu, üst sırtını ve karnını çalıştır', 'en': 'Neck, upper back and core', 'de': 'Nacken, oberer Rücken und Rumpf', 'es': 'Cuello, espalda alta y core'}),
  DayType.mobility: LText({'tr': 'Esne ve hareketlen', 'en': 'Mobility and stretching', 'de': 'Mobilität und Dehnen', 'es': 'Movilidad y estiramiento'}),
  DayType.mobilityStrength: LText({'tr': 'Esne ve hafif çalış', 'en': 'Mobility + light strength', 'de': 'Mobilität + leichte Kraft', 'es': 'Movilidad + fuerza ligera'}),
  DayType.balanceA: LText({'tr': 'Dengeni ve bacaklarını çalıştır', 'en': 'Balance and legs', 'de': 'Gleichgewicht und Beine', 'es': 'Equilibrio y piernas'}),
  DayType.balanceB: LText({'tr': 'Dengeni ve kalçanı çalıştır', 'en': 'Dynamic balance and hips', 'de': 'Dynamisches Gleichgewicht und Hüfte', 'es': 'Equilibrio dinámico y cadera'}),
  DayType.recovery: LText({'tr': 'Hafif hareket et', 'en': 'Active recovery', 'de': 'Aktive Erholung', 'es': 'Recuperación activa'}),
};

const _sq = {MovementPattern.squat};
const _lu = {MovementPattern.lunge};
const _hi = {MovementPattern.hinge};
const _ph = {MovementPattern.pushH};
const _pv = {MovementPattern.pushV};
const _pu = {MovementPattern.pullH};
const _ae = {MovementPattern.coreAntiExt};
const _ar = {MovementPattern.coreAntiRot};
const _cf = {MovementPattern.coreFlex};
const _ca = {MovementPattern.carry};
const _cd = {MovementPattern.cardio};
const _mo = {MovementPattern.mobility};
const _fl = {MovementPattern.flexibility};
const _ba = {MovementPattern.balance};
const _ac = {MovementPattern.accessory};

/// Bacak/kalça yardımcıları (diz dostu seçenekler dahil).
const legAccessoryFamilies = {'knee_extension', 'hip_abduction', 'straight_leg_raise', 'calf_raise'};

/// Diz hassasiyetinde lunge/derin squat yuvasının yerine geçen aileler (K-19).
const kneeFriendlyLegFamilies = {'knee_extension', 'straight_leg_raise', 'hip_abduction', 'bridge'};

const _hingeFam = {'hip_hinge', 'bridge', 'single_leg_hinge'};
const _pullFam = {'horizontal_pull', 'scapular_pull'};

class DayTemplate {
  /// Kuvvet devresi: kısa dinlenme, 10–15 tekrar.
  final bool circuit;

  /// Hafif gün: tek set, uzun ısınma yok.
  final bool light;
  final List<SlotV2> main;

  /// Süre izin verirse eklenen, günün bölgesiyle ilgili uzatmalar (sırayla).
  final List<SlotV2> extensions;
  final Set<String> warmAreas;
  final Set<String> coolAreas;

  const DayTemplate(this.main, {this.extensions = const [], this.circuit = false, this.light = false, this.warmAreas = const {}, this.coolAreas = const {}});
}

const _upperWarm = {'shoulders', 'upper_back', 'neck'};
const _lowerWarm = {'hips', 'ankles', 'pelvis', 'hamstrings'};
const _upperCool = {'chest', 'shoulders', 'neck'};
const _lowerCool = {'hips', 'hamstrings', 'quads', 'calves', 'glutes'};

const dayTemplates = <DayType, DayTemplate>{
  DayType.fullA: DayTemplate([
    SlotV2(Role.primary, _sq),
    SlotV2(Role.primary, _ph),
    SlotV2(Role.primary, _hi, families: _hingeFam),
    SlotV2(Role.primary, _pu, families: {'horizontal_pull'}),
    SlotV2(Role.core, _ae),
  ], extensions: [
    SlotV2(Role.accessory, _ac, families: legAccessoryFamilies, optional: true),
    SlotV2(Role.secondary, _pu, families: {'scapular_pull'}, optional: true),
    SlotV2(Role.core, _ar, optional: true),
  ], warmAreas: {..._lowerWarm, 'shoulders'}, coolAreas: {..._lowerCool, 'chest'}),
  DayType.fullB: DayTemplate([
    SlotV2(Role.primary, {..._lu, ..._sq}),
    SlotV2(Role.primary, _pu, families: {'horizontal_pull'}),
    SlotV2(Role.primary, {..._pv, ..._ph}),
    SlotV2(Role.secondary, _hi, families: _hingeFam),
    SlotV2(Role.core, _ar),
  ], extensions: [
    SlotV2(Role.secondary, _ca, optional: true),
    SlotV2(Role.accessory, _ac, families: legAccessoryFamilies, optional: true),
    SlotV2(Role.core, _ae, optional: true),
  ], warmAreas: {..._lowerWarm, 'shoulders'}, coolAreas: {..._lowerCool, 'chest'}),
  DayType.upperA: DayTemplate([
    SlotV2(Role.primary, _ph),
    SlotV2(Role.primary, _pu, families: {'horizontal_pull'}),
    SlotV2(Role.secondary, _pv),
    SlotV2(Role.secondary, _pu, families: {'scapular_pull'}),
    SlotV2(Role.accessory, _ac, families: {'elbow_flexion'}),
  ], extensions: [
    SlotV2(Role.accessory, _ac, families: {'elbow_extension'}, optional: true),
    SlotV2(Role.accessory, _ac, families: {'shoulder_abduction'}, optional: true),
    SlotV2(Role.core, _ar, optional: true),
  ], warmAreas: _upperWarm, coolAreas: _upperCool),
  DayType.upperB: DayTemplate([
    SlotV2(Role.primary, {..._pv, ..._ph}),
    SlotV2(Role.primary, _pu, families: _pullFam),
    SlotV2(Role.secondary, _ph),
    SlotV2(Role.accessory, _ac, families: {'shoulder_abduction'}),
    SlotV2(Role.accessory, _ac, families: {'elbow_extension'}),
  ], extensions: [
    SlotV2(Role.accessory, _ac, families: {'elbow_flexion'}, optional: true),
    SlotV2(Role.core, _ae, optional: true),
  ], warmAreas: _upperWarm, coolAreas: _upperCool),
  DayType.lowerA: DayTemplate([
    SlotV2(Role.primary, _sq),
    SlotV2(Role.primary, _hi, families: _hingeFam),
    SlotV2(Role.secondary, _lu),
    SlotV2(Role.accessory, _ac, families: legAccessoryFamilies),
    SlotV2(Role.core, _ae),
  ], extensions: [
    SlotV2(Role.accessory, _ac, families: {'calf_raise', 'hip_abduction'}, optional: true),
    SlotV2(Role.core, _ar, optional: true),
  ], warmAreas: _lowerWarm, coolAreas: _lowerCool),
  DayType.lowerB: DayTemplate([
    SlotV2(Role.primary, _hi, families: _hingeFam),
    SlotV2(Role.primary, {..._lu, ..._sq}),
    SlotV2(Role.secondary, _hi, families: {'bridge', 'single_leg_hinge'}),
    SlotV2(Role.accessory, _ac, families: {'hip_abduction', 'calf_raise'}),
    SlotV2(Role.core, _ar),
  ], extensions: [
    SlotV2(Role.accessory, _ac, families: {'knee_extension', 'straight_leg_raise'}, optional: true),
    SlotV2(Role.core, _ae, optional: true),
  ], warmAreas: _lowerWarm, coolAreas: _lowerCool),
  DayType.metabolic: DayTemplate([
    SlotV2(Role.primary, _sq),
    SlotV2(Role.primary, _ph),
    SlotV2(Role.conditioning, _cd),
    SlotV2(Role.primary, _hi, families: _hingeFam),
    SlotV2(Role.primary, _pu, families: _pullFam),
    SlotV2(Role.core, {..._ae, ..._ar}),
  ], extensions: [
    SlotV2(Role.conditioning, _cd, optional: true),
    SlotV2(Role.secondary, {..._lu, ..._ca}, optional: true),
  ], circuit: true, warmAreas: {..._lowerWarm, 'shoulders'}, coolAreas: {..._lowerCool, 'chest'}),
  DayType.intervals: DayTemplate([
    SlotV2(Role.conditioning, _cd),
    SlotV2(Role.conditioning, _cd),
    SlotV2(Role.core, {..._ae, ..._ar}),
    SlotV2(Role.conditioning, _cd),
  ], extensions: [
    SlotV2(Role.conditioning, _cd, optional: true),
    SlotV2(Role.core, _cf, optional: true),
    SlotV2(Role.secondary, _sq, optional: true),
  ], warmAreas: {..._lowerWarm}, coolAreas: _lowerCool),
  DayType.postureA: DayTemplate([
    SlotV2(Role.primary, _pu, families: {'horizontal_pull'}),
    SlotV2(Role.secondary, _pu, families: {'scapular_pull'}),
    SlotV2(Role.primary, _hi, families: {'bridge', 'hip_hinge'}),
    SlotV2(Role.core, _ar),
    SlotV2(Role.mobility, _mo, families: {'thoracic_rotation', 'thoracic_extension'}),
  ], extensions: [
    SlotV2(Role.mobility, _mo, families: {'scapular_control'}, optional: true),
    SlotV2(Role.core, _ae, optional: true),
  ], warmAreas: _upperWarm, coolAreas: _upperCool),
  DayType.postureB: DayTemplate([
    SlotV2(Role.mobility, _mo, families: {'chin_tuck'}),
    SlotV2(Role.secondary, _mo, families: {'scapular_control'}),
    SlotV2(Role.primary, _pu, families: _pullFam),
    SlotV2(Role.core, _ae),
    SlotV2(Role.mobility, _mo, families: {'thoracic_rotation', 'thoracic_extension', 'spine_mobility'}),
  ], extensions: [
    SlotV2(Role.secondary, _ph, optional: true),
    SlotV2(Role.mobility, _mo, families: {'neck_mobility'}, optional: true),
  ], warmAreas: _upperWarm, coolAreas: _upperCool),
  DayType.mobility: DayTemplate([
    SlotV2(Role.mobility, _mo, families: {'hip_mobility', 'spine_mobility', 'pelvic_tilt'}),
    SlotV2(Role.mobility, _mo, families: {'thoracic_rotation', 'thoracic_extension'}),
    SlotV2(Role.flexibility, _fl, families: {'hamstring_stretch'}),
    SlotV2(Role.flexibility, _fl, families: {'hip_flexor_stretch', 'quad_stretch'}),
    SlotV2(Role.flexibility, _fl, families: {'chest_stretch', 'glute_stretch'}),
  ], extensions: [
    SlotV2(Role.flexibility, _fl, families: {'calf_stretch', 'back_stretch', 'side_stretch'}, optional: true),
    SlotV2(Role.mobility, _mo, families: {'shoulder_mobility', 'scapular_control'}, optional: true),
    SlotV2(Role.skill, _ba, optional: true),
  ], light: true),
  DayType.mobilityStrength: DayTemplate([
    SlotV2(Role.mobility, _mo, families: {'hip_mobility', 'thoracic_rotation'}),
    SlotV2(Role.primary, _sq),
    SlotV2(Role.primary, _pu, families: _pullFam),
    SlotV2(Role.primary, _hi, families: {'bridge'}),
    SlotV2(Role.flexibility, _fl),
  ], extensions: [
    SlotV2(Role.secondary, _ph, optional: true),
    SlotV2(Role.flexibility, _fl, optional: true),
  ], warmAreas: _lowerWarm, coolAreas: _lowerCool),
  DayType.balanceA: DayTemplate([
    SlotV2(Role.skill, _ba, families: {'static_balance'}),
    SlotV2(Role.primary, _sq),
    SlotV2(Role.skill, _ba, families: {'dynamic_balance'}),
    SlotV2(Role.accessory, _ac, families: {'hip_abduction', 'calf_raise'}),
    SlotV2(Role.core, _ar),
  ], extensions: [
    SlotV2(Role.secondary, _hi, families: {'bridge'}, optional: true),
    SlotV2(Role.mobility, _mo, families: {'ankle_mobility', 'hip_mobility'}, optional: true),
  ], warmAreas: _lowerWarm, coolAreas: _lowerCool),
  DayType.balanceB: DayTemplate([
    SlotV2(Role.skill, _ba, families: {'dynamic_balance'}),
    SlotV2(Role.primary, {..._hi, ..._ba}, families: {'single_leg_hinge', 'bridge'}),
    SlotV2(Role.skill, _ba, families: {'static_balance'}),
    SlotV2(Role.secondary, {..._lu, ..._sq}),
    SlotV2(Role.core, _ae),
  ], extensions: [
    SlotV2(Role.accessory, _ac, families: {'hip_abduction', 'calf_raise'}, optional: true),
    SlotV2(Role.core, _ar, optional: true),
  ], warmAreas: _lowerWarm, coolAreas: _lowerCool),
  DayType.recovery: DayTemplate([
    SlotV2(Role.mobility, _mo, families: {'hip_mobility', 'spine_mobility'}),
    SlotV2(Role.mobility, _mo, families: {'thoracic_rotation', 'shoulder_mobility'}),
    SlotV2(Role.skill, _ba, families: {'static_balance'}),
    SlotV2(Role.flexibility, _fl),
  ], extensions: [
    SlotV2(Role.flexibility, _fl, optional: true),
    SlotV2(Role.mobility, _mo, optional: true),
  ], light: true),
};

/// Hedef × gün sayısı → haftalık gün tipleri (K-01).
List<DayType> weekTemplate(Goal primary, int days) {
  const r = DayType.recovery;
  switch (primary) {
    case Goal.buildMuscle:
      return switch (days) {
        2 => const [DayType.fullA, DayType.fullB],
        3 => const [DayType.fullA, DayType.fullB, DayType.fullA],
        4 => const [DayType.upperA, DayType.lowerA, DayType.upperB, DayType.lowerB],
        5 => const [DayType.upperA, DayType.lowerA, DayType.fullB, DayType.upperB, DayType.lowerB],
        _ => const [DayType.upperA, DayType.lowerA, DayType.fullB, DayType.upperB, DayType.lowerB, r],
      };
    case Goal.loseWeight:
      return switch (days) {
        2 => const [DayType.fullA, DayType.metabolic],
        3 => const [DayType.fullA, DayType.metabolic, DayType.fullB],
        4 => const [DayType.fullA, DayType.metabolic, DayType.fullB, DayType.intervals],
        5 => const [DayType.fullA, DayType.metabolic, DayType.fullB, DayType.intervals, r],
        _ => const [DayType.fullA, DayType.metabolic, DayType.fullB, DayType.intervals, DayType.metabolic, r],
      };
    case Goal.conditioning:
      return switch (days) {
        2 => const [DayType.intervals, DayType.fullA],
        3 => const [DayType.intervals, DayType.fullA, DayType.metabolic],
        4 => const [DayType.intervals, DayType.fullA, DayType.metabolic, DayType.fullB],
        5 => const [DayType.intervals, DayType.fullA, DayType.metabolic, DayType.fullB, r],
        _ => const [DayType.intervals, DayType.fullA, DayType.metabolic, DayType.fullB, DayType.intervals, r],
      };
    case Goal.posture:
      return switch (days) {
        2 => const [DayType.postureA, DayType.postureB],
        3 => const [DayType.postureA, DayType.postureB, DayType.fullA],
        4 => const [DayType.postureA, DayType.postureB, DayType.fullA, DayType.mobility],
        5 => const [DayType.postureA, DayType.postureB, DayType.fullA, DayType.postureA, DayType.mobility],
        _ => const [DayType.postureA, DayType.postureB, DayType.fullA, DayType.postureA, DayType.mobility, r],
      };
    case Goal.flexibility:
      return switch (days) {
        2 => const [DayType.mobility, DayType.mobilityStrength],
        3 => const [DayType.mobility, DayType.mobilityStrength, DayType.mobility],
        4 => const [DayType.mobility, DayType.mobilityStrength, DayType.mobility, DayType.fullA],
        5 => const [DayType.mobility, DayType.mobilityStrength, DayType.mobility, DayType.fullA, DayType.mobility],
        _ => const [DayType.mobility, DayType.mobilityStrength, DayType.mobility, DayType.fullA, DayType.mobility, r],
      };
    case Goal.balance:
      return switch (days) {
        2 => const [DayType.balanceA, DayType.fullA],
        3 => const [DayType.balanceA, DayType.fullA, DayType.balanceB],
        4 => const [DayType.balanceA, DayType.fullA, DayType.balanceB, DayType.fullB],
        5 => const [DayType.balanceA, DayType.fullA, DayType.balanceB, DayType.fullB, DayType.mobility],
        _ => const [DayType.balanceA, DayType.fullA, DayType.balanceB, DayType.fullB, DayType.mobility, r],
      };
  }
}

/// Kas hedefinde 3 günlük A/B/A planı tek haftalarda B/A/B olur: iki haftada eşit sıklık.
DayType dayTypeAt(List<DayType> week, int weekIndex, int day) {
  final t = week[day % week.length];
  if (weekIndex.isOdd && week.length == 3 && week[0] == DayType.fullA && week[1] == DayType.fullB && week[2] == DayType.fullA) {
    return t == DayType.fullA ? DayType.fullB : DayType.fullA;
  }
  return t;
}

/// Bir gün tipi hangi hedefe zaten hizmet ediyor (ikincil blok aynı içeriği tekrar etmesin).
Set<Goal> servesGoals(DayType t) => switch (t) {
      DayType.fullA || DayType.fullB || DayType.upperA || DayType.upperB || DayType.lowerA || DayType.lowerB => const {Goal.buildMuscle},
      DayType.metabolic => const {Goal.loseWeight, Goal.conditioning, Goal.buildMuscle},
      DayType.intervals => const {Goal.loseWeight, Goal.conditioning},
      DayType.postureA || DayType.postureB => const {Goal.posture},
      DayType.mobility => const {Goal.flexibility},
      DayType.mobilityStrength => const {Goal.flexibility, Goal.buildMuscle},
      DayType.balanceA || DayType.balanceB => const {Goal.balance},
      DayType.recovery => const {Goal.flexibility},
    };

/// İkincil/üçüncül hedef bloğu (K-11). Sıra önemlidir: süre azsa sondan kırpılır.
List<SlotV2> blockFor(Goal g) => switch (g) {
      Goal.flexibility => const [
          SlotV2(Role.flexibility, _fl, goal: Goal.flexibility),
          SlotV2(Role.flexibility, _fl, goal: Goal.flexibility),
        ],
      Goal.balance => const [
          SlotV2(Role.skill, _ba, families: {'static_balance', 'dynamic_balance'}, goal: Goal.balance),
        ],
      Goal.posture => const [
          SlotV2(Role.secondary, _pu, families: {'scapular_pull'}, goal: Goal.posture),
          SlotV2(Role.mobility, _mo, families: {'thoracic_rotation', 'thoracic_extension', 'scapular_control', 'chin_tuck'}, goal: Goal.posture),
        ],
      Goal.conditioning || Goal.loseWeight => [
          SlotV2(Role.conditioning, _cd, goal: g),
          SlotV2(Role.conditioning, _cd, goal: g),
        ],
      Goal.buildMuscle => const [
          SlotV2(Role.secondary, {..._sq, ..._lu}, goal: Goal.buildMuscle),
          SlotV2(Role.secondary, {..._ph, ..._pu}, goal: Goal.buildMuscle),
        ],
    };

/// Kuvvet yuvası mı (hacim sayımı ve sıralama için).
bool isStrengthRole(Role r) => r == Role.primary || r == Role.secondary || r == Role.accessory;

/// Koç mesajlarındaki odak adı için en yakın V1 gün odağı.
DayFocus dayFocusOf(DayType t) => switch (t) {
      DayType.fullA => DayFocus.fullA,
      DayType.fullB => DayFocus.fullB,
      DayType.upperA || DayType.upperB => DayFocus.upper,
      DayType.lowerA || DayType.lowerB => DayFocus.lower,
      DayType.metabolic => DayFocus.fullConditioning,
      DayType.intervals => DayFocus.conditioningCore,
      DayType.postureA => DayFocus.postureBack,
      DayType.postureB => DayFocus.postureNeck,
      DayType.mobility || DayType.mobilityStrength => DayFocus.mobilityFlow,
      DayType.balanceA || DayType.balanceB => DayFocus.balanceLegs,
      DayType.recovery => DayFocus.activeRecovery,
    };
