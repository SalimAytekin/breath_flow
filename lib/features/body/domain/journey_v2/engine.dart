/// Yolculuk motoru arayüzü (Exercise Journey V2, plan §3 ve §7.2).
///
/// Ekranlar ve karşılaştırma testleri motorun sürümünü bilmeden çalışır:
/// [V1JourneyEngine] mevcut JourneyPlanner + JourneySessionBuilder'ı çağırır
/// (değiştirmeden), V2 motoru kendi modüllerini kullanır. İkisi de aynı
/// [BuiltSession] tipini üretir; oynatıcı, önizleme ve enerji hesabı değişmez.
library;

import '../body_models.dart';
import '../checkpoint.dart';
import '../coach_messages.dart';
import '../journey.dart';
import '../journey_session_builder.dart';
import '../session_builder.dart';
import 'focus.dart';
import 'performance.dart';
import 'readiness.dart';

/// Motorun gördüğü kullanıcı bilgisi (onboarding profili). Yaş bilinçli olarak yok:
/// kapasite yaşla belirlenmez (plan İ6).
class JourneyUser {
  final List<Goal> goals;
  final Experience experience;

  /// Şu an haftada kaç gün hareket ediyor: 0, 1 (1–2), 3 (3+).
  final int activeDays;
  final int minutes;
  final int daysPerWeek;
  final Set<Equipment> equipment;

  /// Evdeki dambılların kilosu (tek dambıl); boşsa bilinmiyor.
  final List<double> dumbbells;
  final Set<MovementPreference> preferences;
  final double? weightKg;
  final double? targetWeightKg;

  /// Bkz. [BuildContextData.noTowel].
  final bool noTowel;

  /// Kişinin özellikle geliştirmek istediği bölgeler (K-63); boşsa plan dengelidir.
  final List<FocusRegion> focus;

  const JourneyUser({
    required this.goals,
    required this.experience,
    this.activeDays = 0,
    required this.minutes,
    required this.daysPerWeek,
    this.equipment = const {Equipment.none},
    this.dumbbells = const [],
    this.preferences = const {},
    this.weightKg,
    this.targetWeightKg,
    this.noTowel = false,
    this.focus = const [],
  });

  Goal get primary => goals.isEmpty ? Goal.posture : goals.first;
  BuildContextData context([int step = 0]) => BuildContextData(preferences: preferences, equipment: equipment, intensityStep: step, noTowel: noTowel);
}

/// Tamamlanmış bir yolculuk seansının özeti.
class SessionOutcome {
  final DateTime at;
  final int index;
  final ItemEffort? effort;
  const SessionOutcome({required this.at, required this.index, this.effort});
}

/// Motorun kararlarında kullandığı geçmiş. Hepsi bu yolculuğa aittir.
class JourneyHistory {
  final List<SessionOutcome> sessions; // eskiden yeniye
  final List<ExerciseLog> log; // eskiden yeniye
  final ExercisePrefs prefs;

  /// Hazır programdaki ve kendi seansındaki kayıtlar, harekete göre. Yalnız o hareketin
  /// hedefini ve ağırlığını etkiler (K-48), ağrı artışını bekletir (K-46); planın hareket
  /// seçimini, set sayısını ve toparlanmasını değiştirmez.
  final Map<String, List<ExerciseLog>> elsewhere;
  final List<CheckpointResult> checkpoints;
  final DateTime? startedAt;

  /// Uygunluk taraması sonucu (yoksa sorulmamış).
  final String? screening;

  /// Diğer akışlarda gerçekten yapılan kuvvet çalışması ara hesabına ve haftalık yüke girsin mi
  /// (K-54). Kapalıyken [elsewhere] yalnız kendi hareketinin hedefini ve ağırlığını etkiler.
  final bool sharedLoad;

  /// V1'in saklanan yoğunluk adımı; yoksa oturum zorluklarından hesaplanır.
  final int? v1IntensityStep;

  const JourneyHistory({
    this.sessions = const [],
    this.log = const [],
    this.prefs = const ExercisePrefs(),
    this.elsewhere = const {},
    this.sharedLoad = false,
    this.checkpoints = const [],
    this.startedAt,
    this.screening,
    this.v1IntensityStep,
  });

  static const empty = JourneyHistory();

  DateTime? get lastAt => sessions.isEmpty ? null : sessions.last.at;

  JourneyHistory copyWith({List<SessionOutcome>? sessions, List<ExerciseLog>? log, ExercisePrefs? prefs, List<CheckpointResult>? checkpoints, String? screening}) =>
      JourneyHistory(
        sessions: sessions ?? this.sessions,
        log: log ?? this.log,
        prefs: prefs ?? this.prefs,
        elsewhere: elsewhere,
        sharedLoad: sharedLoad,
        checkpoints: checkpoints ?? this.checkpoints,
        startedAt: startedAt,
        screening: screening ?? this.screening,
        v1IntensityStep: v1IntensityStep,
      );
}

/// Seanstaki bir hareketin motor bilgisi (neden, rol, aralık). V1'de boştur.
class ItemInfo {
  final String exerciseId;

  /// Rol anahtarı: primary, secondary, accessory, skill, conditioning, mobility, core.
  final String role;
  final String? family;

  /// Hedef (bu hareket hangi hedefe hizmet ediyor).
  final Goal? goal;

  /// Tekrar/süre aralığı.
  final int min;
  final int max;

  /// Son kullanılan / önerilen yük (kg); bilinmiyorsa null.
  final double? loadKg;

  /// Yük tavsiyesi: same, heavier, lighter (yalnız dambıl/halter).
  final String? loadAdvice;

  /// Ailenin bu seansta bir basamak ilerlediği / gerilediği.
  final int levelChange;

  /// Yuva kimliği: değiştirme ve kayıt için ("d2s1" gibi).
  final String slot;

  const ItemInfo({
    required this.exerciseId,
    required this.role,
    this.family,
    this.goal,
    required this.min,
    required this.max,
    this.loadKg,
    this.loadAdvice,
    this.levelChange = 0,
    required this.slot,
  });
}

/// Kullanıcıya dürüst açıklama notu (anahtar + sayısal argümanlar).
class JourneyNote {
  final String key;
  final List<String> args;
  const JourneyNote(this.key, [this.args = const []]);
  @override
  String toString() => args.isEmpty ? key : '$key(${args.join(",")})';
}

class JourneySession {
  final BuiltSession built;
  final int week;
  final int day;
  final LText title;
  final List<ItemInfo> info;
  final List<JourneyNote> notes;
  final bool deload;

  /// Bu seansın kayıtları ilerleme/gerileme kararına sayılır mı (düşük enerji: hayır).
  final bool countsForProgression;

  /// Seans üretilemedi (ör. tarama "önce doktor onayı"). [built] boştur.
  final String? blockedReason;

  const JourneySession({
    required this.built,
    required this.week,
    required this.day,
    required this.title,
    this.info = const [],
    this.notes = const [],
    this.deload = false,
    this.countsForProgression = true,
    this.blockedReason,
  });

  ItemInfo? infoFor(String exerciseId) {
    for (final i in info) {
      if (i.exerciseId == exerciseId) return i;
    }
    return null;
  }
}

/// Planın özeti (faz takvimi ve haftalık gün adları).
class JourneyOverview {
  final List<PhaseSpan> phases;
  final List<LText> days;
  final int totalWeeks;
  final String? tier;
  const JourneyOverview({required this.phases, required this.days, required this.totalWeeks, this.tier});
}

abstract class JourneyEngine {
  String get id;
  JourneyOverview overview(JourneyUser u);

  /// [index] yolculuk içindeki seans sırası (0'dan).
  JourneySession session(JourneyUser u, JourneyHistory h, int index, {Readiness today = Readiness.normal, DateTime? now});
}

/// Mevcut sistem (değiştirilmeden). Karşılaştırma ölçütü ve geri dönüş yolu.
class V1JourneyEngine implements JourneyEngine {
  final Map<String, Exercise> exercises;
  final JourneySessionBuilder _gen;
  V1JourneyEngine(this.exercises) : _gen = JourneySessionBuilder(exercises);

  @override
  String get id => 'v1';

  JourneyPlan plan(JourneyUser u) => JourneyPlanner.create(
        goals: u.goals,
        experience: u.experience,
        daysPerWeek: u.daysPerWeek,
        weightKg: u.weightKg,
        targetWeightKg: u.targetWeightKg,
      );

  @override
  JourneyOverview overview(JourneyUser u) {
    final p = plan(u);
    return JourneyOverview(phases: p.phases, days: [for (final f in p.week) dayFocusNames[f]!], totalWeeks: p.totalWeeks);
  }

  /// BodyProgress.applyEffort ile aynı kural.
  static int intensityFrom(Iterable<SessionOutcome> sessions) {
    var step = 0;
    for (final s in sessions) {
      if (s.effort == ItemEffort.easy) step += 1;
      if (s.effort == ItemEffort.hard) step -= 1;
      step = step.clamp(-2, 2);
    }
    return step;
  }

  @override
  JourneySession session(JourneyUser u, JourneyHistory h, int index, {Readiness today = Readiness.normal, DateTime? now}) {
    final p = plan(u);
    final week = index ~/ p.week.length, day = index % p.week.length;
    final base = h.v1IntensityStep ?? intensityFrom(h.sessions);
    final step = CoachMessages.comebackStep(base, h.lastAt, now ?? DateTime.now());
    final minutes = today.minutes ?? u.minutes;
    final s = _gen.build(p, week, day, u.context(step), minutes: minutes);
    return JourneySession(built: s, week: week, day: day, title: s.title, deload: p.isRecoveryWeek(week));
  }
}
