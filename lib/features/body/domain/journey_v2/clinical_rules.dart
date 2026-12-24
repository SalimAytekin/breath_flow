/// Exercise Journey V2'nin bütün egzersiz bilimi eşikleri tek yerde.
///
/// Her değerin dayanağı docs/journey/V2_DECISIONS.md'deki K-xx satırındadır.
/// Evenly bir wellness/fitness uygulamasıdır: bu kurallar tedavi protokolü
/// değil, muhafazakâr programlama varsayılanlarıdır.
library;

import 'capacity.dart';

class ClinicalRules {
  ClinicalRules._();

  // ── K-02: büyük kas grubu başına haftalık set (en az, en çok) ──
  static (int, int) weeklySets(Tier t, {required bool muscleGoal}) {
    final r = switch (t) { Tier.c0 => (4, 8), Tier.c1 => (6, 10), Tier.c2 => (8, 14), Tier.c3 => (10, 18) };
    return muscleGoal ? r : (r.$1 ~/ 2, (r.$2 / 2).ceil() + 2);
  }

  // ── K-04: dinlenme (sn) ──
  static const restLoadedCompound = 75;
  static const restBodyweightCompound = 45;
  static const restAccessory = 30;
  static const restCore = 30;
  static const restMobility = 10;
  static const restCircuit = 15;

  // ── K-07: kondisyon iş/dinlenme (sn) faza göre ──
  static (int, int) interval(int phaseIndex) => switch (phaseIndex) { 0 => (20, 40), 1 => (30, 30), _ => (40, 20) };

  // ── K-09 / K-10 ──
  static const stretchHold = 30; // × 2 set ≈ 60 sn
  static const balanceMin = 20, balanceMax = 40;

  // ── K-11: hedef bütçesi ──
  static const secondaryBlocksPerWeek = 2;
  static const tertiaryBlocksPerWeek = 1;

  // ── K-12: mezosiklus ──
  static const mainRotationWeeks = 4;
  static const accessoryRotationWeeks = 2;

  // ── K-21 ──
  /// Yeni başlayanda (C0–C1) Temel faz boyunca yüksek darbe yok.
  static bool noImpact(Tier t, bool foundation) => foundation && (t == Tier.c0 || t == Tier.c1);

  // ── K-22: ısınma payı ──
  static const warmupShare = 0.15;

  // ── K-23 ──
  static const foundationSets = 2;

  // ── K-24: dakikaya göre ana hareket tavanı ──
  static int maxMainExercises(int minutes) => minutes <= 10 ? 3 : (minutes <= 15 ? 4 : (minutes <= 20 ? 5 : (minutes <= 30 ? 6 : 8)));

  /// Seçilen süre kesin üst sınırdır; yalnızca geçiş yuvarlaması kadar pay.
  static const durationGraceSeconds = 30;

  /// Altında kalan seansta açıklama notu gösterilir.
  static const durationLowerShare = 0.8;

  // ── K-43: bitiriş bölümü. Hiç hareket etmeyenin Temel fazında, muhafazakâr modda ve
  // toparlanma gününde seçilen sürenin bu kadarı yeter; diğerlerinde [durationLowerShare].
  static const gentleFillShare = 0.6, recoveryFillShare = 0.5;

  // ── K-25: ilerleme için en az maruziyet (aileye göre) ──
  static const minExposuresIsolation = 3;
  static const minExposuresBodyweight = 4;
  static const minExposuresLoaded = 4;
  static const minExposuresBalance = 3;
  static const minExposuresPlyo = 6;

  // ── K-41: hazır olan beklemez; yeni başlayan bu haftadan sonra ──
  static const earlyLevelFromWeek = 4;

  // ── K-27 ──
  static const discomfortPauseDays = 14;
  static const discomfortPauseCount = 2;

  // ── K-28 ──
  static const checkpointDropShare = 0.15;

  // ── K-29: ara verme ──
  static const gapShort = 7, gapMedium = 14, gapLong = 28;

  // ── K-30 / K-31: toparlanma ──
  static const plannedDeloadEvery = 5; // hafta
  static const adaptiveWindow = 6; // seans
  static const adaptiveCompletion = 0.7;

  // ── K-33: yük ──
  static const barbellIncrementKg = 2.5;
  static const maxLoadIncreaseShare = 0.10;

  /// Dambılda bir üst ağırlığa geçmeden önce yapılması gereken tekrar, sıçramanın
  /// büyüklüğüne göre hesaplanır (Epley: 1TM = yük × (1 + tekrar / 30)). Ayakta ve
  /// kalçadan yapılan hareketlerde vücudun kaldırılan kısmı da yüktür: orada 6 → 10 kg
  /// küçük, omuz ya da kolda büyük bir artıştır.
  static const epley = 30;
  static const bodyShareSquat = 50.0, bodyShareHinge = 35.0;

  /// Bu kadar öneriye rağmen aynı ağırlıkta kalanın daha ağırı yok sayılır
  /// (bir hafif haftanın seanslarından fazla).
  static const ignoredLoadOffers = 4;

  /// Evdeki dambıllar bilinmiyorsa varsayılan sıçrama (kg).
  static const usualDumbbellStep = 2.0;

  // ── K-40: daha zor basamağı ya da ağırlığı kalmayan harekette sıra ──
  // 1) tekrar bu sayıya kadar (hareketin kendi dozunun en çok iki katı)
  // 2) yavaş iniş  3) yavaş iniş + bekleme
  static const repCeiling = 20, repCeilingPerSide = 15;

  /// Zaten uzun tutuşlu ya da çok yavaş hareket (saniye/tekrar): yavaşlatılmaz.
  static const holdTempo = 6;
  static const slowRepSeconds = 5, pauseRepSeconds = 6;

  // ── K-15: başlangıç basamağı için test eşikleri ──
  static const pushUpBonus = 15;
  static const sitToStandBonus = 17;
  static const plankBonusSeconds = 45;
}
