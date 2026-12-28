/// Rol, hedef ve faza göre doz (plan §4.1, §4.6; K-02–K-10, K-23).
///
/// Doz harekete göre YENİDEN hesaplanır: değiştirilen hareketin dozu eskisinden
/// kopyalanmaz. Aralık hareketin kendi varsayılan dozundan ölçeklenir, çünkü
/// "6 YTW" ile "15 calf raise" aynı zorlukta değildir.
library;

import 'dart:math' as math;

import '../body_models.dart';
import 'capacity.dart';
import 'clinical_rules.dart';
import 'day_types.dart';
import 'families.dart';

class Dose {
  final int sets;
  final int lo;
  final int hi;
  final int target;
  final bool timed;
  final int rest;
  final RepStyle style;
  const Dose({required this.sets, required this.lo, required this.hi, required this.target, required this.timed, required this.rest, this.style = RepStyle.normal});

  Dose copyWith({int? sets, int? target, int? rest}) =>
      Dose(sets: sets ?? this.sets, lo: lo, hi: hi, target: (target ?? this.target).clamp(lo, hi), timed: timed, rest: rest ?? this.rest, style: style);

  Dosage dosageOf(Exercise e) => Dosage(
        type: timed ? DosageType.time : DosageType.reps,
        amount: target,
        perSide: e.dosage.perSide,
        secondsPerRep: switch (style) {
          RepStyle.normal => e.dosage.secondsPerRep,
          RepStyle.slow => math.max(e.dosage.secondsPerRep, ClinicalRules.slowRepSeconds),
          RepStyle.pause => math.max(e.dosage.secondsPerRep, ClinicalRules.pauseRepSeconds),
        },
        style: style,
      );
}

class DoseContext {
  final Goal goal;
  final int phaseIndex; // 0 Temel, 1 Gelişim, 2 Güçlenme, 3 Sürdürme
  final Capacity cap;
  final bool circuit;
  final bool light;
  final bool deload;
  const DoseContext({required this.goal, required this.phaseIndex, required this.cap, this.circuit = false, this.light = false, this.deload = false});

  DoseContext copyWithDeload(bool d) => DoseContext(goal: goal, phaseIndex: phaseIndex, cap: cap, circuit: circuit, light: light, deload: d);
}

/// Kişinin bugünkü sınırları: uygunluk, seviye tavanı, hiç yapmadığı aileye başlama
/// seviyesi ve doz bağlamı.
typedef PersonLimits = ({Eligibility safe, int level, int freshLevel, DoseContext dose});

int _r(double v) => v.round() < 1 ? 1 : v.round();

/// Tekrarı, sonra temposu zorlaştırılabilen roller (K-40).
bool _growsByReps(Role r) => isStrengthRole(r) || r == Role.core;

/// Tekrarın uzayabileceği en üst sayı: hareketin kendi dozunun iki katını aşmaz.
int repCeilingOf(Exercise e) {
  final long = e.dosage.perSide || e.dosage.secondsPerRep >= ClinicalRules.holdTempo;
  return math.min(e.dosage.amount * 2, long ? ClinicalRules.repCeilingPerSide : ClinicalRules.repCeiling);
}

/// Evdeki bir sonraki dambıla geçmek için tekrarın uzayabileceği en üst sayı. Tek kolla ya da
/// tek bacakla yapılanda taraf sınırı (15) burada aranmaz: 10 → 12 kg için 16 tekrar gerekir,
/// sınırda kalan kişi ağırlığı artırmadan aylarca yavaş inişle sürerdi (K-50).
int jumpCeilingOf(Exercise e) => e.dosage.perSide && isWeighted(e) && e.dosage.secondsPerRep < ClinicalRules.holdTempo
    ? math.min(e.dosage.amount * 2, ClinicalRules.repCeiling)
    : repCeilingOf(e);

/// [personalTarget]: ailenin ilerleme durumundan gelen hedef (yoksa başlangıç).
/// [reach]: bir sonraki basamak ya da ağırlık için gereken tekrar; aralık oraya uzar (K-33, K-40).
Dose doseFor(Exercise e, Role role, DoseContext c, {int? personalTarget, RepStyle style = RepStyle.normal, int? reach}) {
  final base = e.dosage.amount;
  final timed = e.dosage.type == DosageType.time;
  final p = c.phaseIndex.clamp(0, 2);
  // Deneyimli kademe (C2–C3) aralıklara bir basamak ileriden başlar (K-07).
  final interval = ClinicalRules.interval(p + (c.cap.tier.index >= Tier.c2.index ? 1 : 0));
  late int lo, hi;
  switch (role) {
    case Role.flexibility:
      lo = hi = timed ? ClinicalRules.stretchHold : base;
    case Role.mobility:
      lo = hi = base;
    case Role.skill:
      if (timed) {
        lo = ClinicalRules.balanceMin;
        hi = ClinicalRules.balanceMax;
      } else {
        lo = base;
        hi = _r(base * 1.5);
      }
    case Role.conditioning:
      if (timed) {
        lo = hi = interval.$1;
      } else {
        lo = base;
        hi = _r(base * 1.5);
      }
    case Role.core:
      if (timed) {
        lo = base;
        hi = (base * 2).clamp(base, 60);
      } else {
        lo = base;
        hi = _r(base * 1.5);
      }
    case Role.primary || Role.secondary || Role.accessory:
      if (timed) {
        lo = base;
        hi = _r(base * 1.5).clamp(base, 60);
      } else {
        final weighted = isWeighted(e);
        final (fLo, fHi, cap) = switch (c.goal) {
          Goal.buildMuscle => weighted ? (0.8, 1.2, 15) : (0.8, 1.5, 20),
          Goal.loseWeight || Goal.conditioning => (1.0, 1.5, 20),
          Goal.posture => (1.0, 1.6, 20),
          Goal.flexibility || Goal.balance => (0.8, 1.25, 15),
        };
        lo = _r(base * fLo);
        hi = _r(base * fHi).clamp(lo, cap < lo ? lo : cap);
      }
  }

  final firstHi = hi;
  if (reach != null && !timed && style == RepStyle.normal && _growsByReps(role)) hi = math.max(hi, math.min(reach, jumpCeilingOf(e)));

  // Set (K-23 ve faz yükü)
  final tierRow = switch (c.cap.tier) {
    Tier.c0 => const [2, 2, 3],
    Tier.c1 => const [2, 3, 3],
    Tier.c2 => const [2, 3, 3],
    // Düzenli antrenman yapan (C3) Temel fazda da ana harekette 3 set ile başlar (ACSM 2026: ≥10 set/kas/hf).
    Tier.c3 => c.goal == Goal.buildMuscle ? const [3, 3, 4] : const [2, 3, 3],
  };
  var sets = switch (role) {
    Role.primary => tierRow[p],
    Role.secondary => tierRow[p] > 2 ? tierRow[p] - 1 : 2,
    Role.accessory => c.goal == Goal.buildMuscle && p > 0 ? 3 : 2,
    Role.core => 2,
    Role.conditioning => p == 0 && c.cap.tier.index < Tier.c2.index ? 2 : 3,
    Role.skill => c.goal == Goal.balance ? 3 : 2,
    Role.mobility => c.light ? 2 : 1,
    Role.flexibility => c.goal == Goal.flexibility || c.light ? 2 : 1,
  };
  if (c.circuit && isStrengthRole(role)) sets = p == 0 ? 2 : 3;
  if (c.deload) sets = sets > 1 ? sets - 1 : 1;

  final rest = switch (role) {
    Role.conditioning => timed ? interval.$2 : ClinicalRules.restBodyweightCompound,
    Role.primary || Role.secondary => c.circuit
        ? ClinicalRules.restCircuit
        : (isWeighted(e) ? ClinicalRules.restLoadedCompound : ClinicalRules.restBodyweightCompound),
    Role.accessory => c.circuit ? ClinicalRules.restCircuit : ClinicalRules.restAccessory,
    Role.core => ClinicalRules.restCore,
    Role.skill => 20,
    Role.mobility || Role.flexibility => ClinicalRules.restMobility,
  };

  final start = (c.cap.tier == Tier.c0 || c.cap.tier == Tier.c1 || timed || style != RepStyle.normal) ? lo : ((lo + firstHi) / 2).round();
  var target = (personalTarget ?? start).clamp(lo, hi);
  if (c.deload) target = lo;
  return Dose(sets: sets, lo: lo, hi: hi, target: target, timed: timed, rest: rest, style: style);
}
