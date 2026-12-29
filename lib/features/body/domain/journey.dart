/// Hedef Yolculuğu: hedef, süre, fazlar ve haftalık plan (docs/journey/JOURNEY_PROPOSAL.md).
///
/// Saf Dart; arayüz ve kayıt bilmez. Aynı girdiler her zaman aynı planı verir.
library;

import 'body_models.dart';

enum JourneyPhase { foundation, development, strength, maintenance }

/// Haftalık plandaki bir günün odağı. Seans yuvaları buna göre seçilir.
enum DayFocus {
  lowerCore,
  lower,
  upper,
  fullA,
  fullB,
  fullConditioning,
  conditioningCore,
  activeRecovery,
  postureBack,
  postureNeck,
  coreHips,
  mobilityFlow,
  balanceLegs,
}

class PhaseSpan {
  final JourneyPhase phase;
  final int startWeek;

  /// Sürdürme fazında 0: süresiz.
  final int weeks;
  const PhaseSpan(this.phase, this.startWeek, this.weeks);

  int get endWeek => startWeek + weeks; // hariç
  bool contains(int week) => week >= startWeek && (weeks == 0 || week < endWeek);
}

/// Kilo hedefinin tahmini süresi (hafta). Söz değil, aralık.
class WeightTimeline {
  final double kgToLose;
  final double weeklyRate; // kg/hafta
  final int minWeeks;
  final int maxWeeks;
  const WeightTimeline({required this.kgToLose, required this.weeklyRate, required this.minWeeks, required this.maxWeeks});

  int get expectedWeeks => (kgToLose / weeklyRate).ceil();
}

class JourneyPlan {
  final List<Goal> goals;
  final Experience experience;
  final int daysPerWeek;
  final List<PhaseSpan> phases;
  final List<DayFocus> week;
  final WeightTimeline? weight;

  /// V2: günlerin kendi adları (yoksa [dayFocusNames]).
  final List<LText>? dayTitles;

  /// V2: takvimli toparlanma haftaları (yoksa her 4. hafta kuralı).
  final Set<int>? recoveryWeeks;

  const JourneyPlan({
    required this.goals,
    required this.experience,
    required this.daysPerWeek,
    required this.phases,
    required this.week,
    this.weight,
    this.dayTitles,
    this.recoveryWeeks,
  });

  /// Gün [day]'in ekrandaki adı.
  LText dayTitle(int day) => dayTitles != null ? dayTitles![day % dayTitles!.length] : dayFocusNames[week[day % week.length]]!;

  Goal get primary => goals.isEmpty ? Goal.posture : goals.first;

  /// Sürdürme fazından önceki toplam hafta.
  int get totalWeeks => phases.where((p) => p.phase != JourneyPhase.maintenance).fold(0, (s, p) => s + p.weeks);

  PhaseSpan phaseAt(int week) => phases.firstWhere((p) => p.contains(week), orElse: () => phases.last);

  /// Fazın içinde 0..1 arası ilerleme (sürdürmede 1).
  double phaseProgress(int week) {
    final p = phaseAt(week);
    if (p.weeks == 0) return 1;
    return ((week - p.startWeek) / p.weeks).clamp(0, 1).toDouble();
  }

  /// Her 4. hafta toparlanma: hacim %30 düşer. Sürdürmede yok.
  bool isRecoveryWeek(int week) =>
      recoveryWeeks != null ? recoveryWeeks!.contains(week) : week > 0 && (week + 1) % 4 == 0 && phaseAt(week).phase != JourneyPhase.maintenance;

  /// Başlangıç (0. hafta) ve her 4 haftada bir kontrol testi; toparlanma haftasının ardından.
  bool isCheckpointWeek(int week) => week % 4 == 0 && week <= totalWeeks;
}

class JourneyPlanner {
  JourneyPlanner._();

  static const defaultWeeklyLoss = 0.5; // kg/hafta
  static const maxWeeklyLossShare = 0.01; // vücut ağırlığının %1'i
  static const minLossWeeks = 8;
  static const maxLossWeeks = 26;
  static const minMuscleWeeks = 12;

  /// Kilo farkından süre aralığı. Hız haftada 0,5 kg, vücut ağırlığının %1'ini geçmez.
  static WeightTimeline? weightTimeline(double? currentKg, double? targetKg) {
    if (currentKg == null || targetKg == null || targetKg >= currentKg) return null;
    final diff = currentKg - targetKg;
    final rate = defaultWeeklyLoss < currentKg * maxWeeklyLossShare ? defaultWeeklyLoss : currentKg * maxWeeklyLossShare;
    final expected = (diff / rate).ceil();
    return WeightTimeline(
      kgToLose: diff,
      weeklyRate: rate,
      minWeeks: (diff / (rate * 1.25)).ceil(),
      maxWeeks: (expected * 1.3).ceil(),
    );
  }

  static JourneyPlan create({
    required List<Goal> goals,
    required Experience experience,
    required int daysPerWeek,
    double? weightKg,
    double? targetWeightKg,
  }) {
    final primary = goals.isEmpty ? Goal.posture : goals.first;
    final weight = primary == Goal.loseWeight ? weightTimeline(weightKg, targetWeightKg) : null;
    var total = switch (primary) {
      Goal.loseWeight => (weight?.expectedWeeks ?? 16).clamp(minLossWeeks, maxLossWeeks),
      Goal.buildMuscle => 16,
      Goal.conditioning => 12,
      Goal.posture || Goal.flexibility || Goal.balance => 8,
    };
    // Kas geliştirme ikinci hedef olsa da bir Güç fazı gerekir; kas
    // uyumu için en az 12 hafta.
    if (goals.contains(Goal.buildMuscle) && total < minMuscleWeeks) total = minMuscleWeeks;
    final foundation = experience == Experience.regular ? 2 : 4;
    final rest = total - foundation;
    final hasStrength = total >= 12;
    final dev = hasStrength ? (rest / 2).round() : rest;
    final str = hasStrength ? rest - dev : 0;
    final phases = <PhaseSpan>[
      PhaseSpan(JourneyPhase.foundation, 0, foundation),
      PhaseSpan(JourneyPhase.development, foundation, dev),
      if (str > 0) PhaseSpan(JourneyPhase.strength, foundation + dev, str),
      PhaseSpan(JourneyPhase.maintenance, total, 0),
    ];
    return JourneyPlan(
      goals: goals.isEmpty ? const [Goal.posture] : List.unmodifiable(goals),
      experience: experience,
      daysPerWeek: daysPerWeek.clamp(2, 6),
      phases: phases,
      week: weekFor(primary, daysPerWeek.clamp(2, 6)),
      weight: weight,
    );
  }

  /// Kullanıcı gün seçmediyse haftada n gün için önerilen günler (1 = Pazartesi).
  static List<int> defaultWeekdays(int days) => switch (days) {
        <= 2 => const [1, 4],
        3 => const [1, 3, 5],
        4 => const [1, 2, 4, 5],
        5 => const [1, 2, 3, 4, 5],
        _ => const [1, 2, 3, 4, 5, 6],
      };

  /// Haftalık plan şablonu (bölüm 6).
  static List<DayFocus> weekFor(Goal primary, int days) {
    const r = DayFocus.activeRecovery;
    switch (primary) {
      case Goal.loseWeight:
      case Goal.buildMuscle:
      case Goal.conditioning:
        const four = [DayFocus.lower, DayFocus.upper, DayFocus.conditioningCore, DayFocus.fullA];
        return switch (days) {
          2 => const [DayFocus.fullA, DayFocus.fullConditioning],
          3 => const [DayFocus.lowerCore, DayFocus.upper, DayFocus.fullConditioning],
          4 => four,
          5 => const [...four, r],
          _ => const [...four, r, r],
        };
      case Goal.posture:
        const three = [DayFocus.postureBack, DayFocus.coreHips, DayFocus.postureNeck];
        return switch (days) {
          2 => const [DayFocus.postureBack, DayFocus.coreHips],
          3 => three,
          4 => const [...three, DayFocus.fullA],
          5 => const [...three, DayFocus.fullA, DayFocus.mobilityFlow],
          _ => const [...three, DayFocus.fullA, DayFocus.mobilityFlow, r],
        };
      case Goal.flexibility:
        const three = [DayFocus.mobilityFlow, DayFocus.fullA, DayFocus.mobilityFlow];
        return switch (days) {
          2 => const [DayFocus.mobilityFlow, DayFocus.fullA],
          3 => three,
          4 => const [...three, DayFocus.coreHips],
          5 => const [...three, DayFocus.coreHips, r],
          _ => const [...three, DayFocus.coreHips, r, r],
        };
      case Goal.balance:
        const three = [DayFocus.balanceLegs, DayFocus.fullA, DayFocus.balanceLegs];
        return switch (days) {
          2 => const [DayFocus.balanceLegs, DayFocus.fullA],
          3 => three,
          4 => const [...three, DayFocus.upper],
          5 => const [...three, DayFocus.upper, r],
          _ => const [...three, DayFocus.upper, r, r],
        };
    }
  }
}

/// Gün odaklarının ekrandaki adları.
const dayFocusNames = <DayFocus, LText>{
  DayFocus.lowerCore: LText({'tr': 'Alt vücut ve karın', 'en': 'Lower body + core', 'de': 'Beine + Rumpf', 'es': 'Tren inferior + core'}),
  DayFocus.lower: LText({'tr': 'Alt vücut', 'en': 'Lower body', 'de': 'Unterkörper', 'es': 'Tren inferior'}),
  DayFocus.upper: LText({'tr': 'Üst vücut (göğüs, sırt ve kollar)', 'en': 'Upper body (chest, back and arms)', 'de': 'Oberkörper (Brust, Rücken und Arme)', 'es': 'Tren superior (pecho, espalda y brazos)'}),
  DayFocus.fullA: LText({'tr': 'Tüm vücut', 'en': 'Full body', 'de': 'Ganzer Körper', 'es': 'Cuerpo entero'}),
  DayFocus.fullB: LText({'tr': 'Tüm vücut (2. gün)', 'en': 'Full body (day 2)', 'de': 'Ganzer Körper (Tag 2)', 'es': 'Cuerpo entero (día 2)'}),
  DayFocus.fullConditioning: LText({'tr': 'Tüm vücut ve kondisyon', 'en': 'Full body + conditioning', 'de': 'Ganzer Körper + Kondition', 'es': 'Cuerpo entero + resistencia'}),
  DayFocus.conditioningCore: LText({'tr': 'Kondisyon ve karın', 'en': 'Conditioning + core', 'de': 'Kondition + Rumpf', 'es': 'Resistencia + core'}),
  DayFocus.activeRecovery: LText({'tr': 'Hafif hareket et', 'en': 'Active recovery', 'de': 'Aktive Erholung', 'es': 'Recuperación activa'}),
  DayFocus.postureBack: LText({'tr': 'Sırtını güçlendir', 'en': 'Back and shoulder blades', 'de': 'Rücken und Schulterblätter', 'es': 'Espalda y escápulas'}),
  DayFocus.postureNeck: LText({'tr': 'Boyun ve omuz', 'en': 'Neck and shoulders', 'de': 'Nacken und Schultern', 'es': 'Cuello y hombros'}),
  DayFocus.coreHips: LText({'tr': 'Karın ve kalça', 'en': 'Core and hips', 'de': 'Rumpf und Hüfte', 'es': 'Core y cadera'}),
  DayFocus.mobilityFlow: LText({'tr': 'Esne ve hareketlen', 'en': 'Mobility flow', 'de': 'Mobilitäts-Flow', 'es': 'Flujo de movilidad'}),
  DayFocus.balanceLegs: LText({'tr': 'Dengeni ve bacaklarını çalıştır', 'en': 'Balance and legs', 'de': 'Gleichgewicht und Beine', 'es': 'Equilibrio y piernas'}),
};
