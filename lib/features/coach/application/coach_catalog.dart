import '../../body/data/body_content.dart';
import '../../body/domain/body_models.dart';
import '../engine/movement_spec.dart';
import '../engine/specs/specs.dart';
import '../ui/coach_launcher.dart';

/// Kamera koçu kataloğu: hangi hareket hangi durumda.
class CoachCatalog {
  final BodyContent content;
  const CoachCatalog(this.content);

  List<Exercise> _by(CameraStatus s) =>
      content.exerciseList.where((e) => e.camera.status == s && coachModeOf(e) != CoachMode.guided).toList()..sort((a, b) => a.id.compareTo(b.id));

  /// Kamera tanımı olsa da şimdilik Guided tutulanlar.
  List<Exercise> get guided => content.exerciseList.where((e) => e.camera.status != CameraStatus.none && coachModeOf(e) == CoachMode.guided).toList();

  List<Exercise> get validated => _by(CameraStatus.validated);
  List<Exercise> get beta => _by(CameraStatus.beta);
  List<Exercise> get inDevelopment => _by(CameraStatus.inDevelopment);

  /// Bu cihazda şu an başlatılabilenler.
  List<Exercise> get tryable => [...validated, ...beta].where(CoachLauncher.isAvailable).toList();
}

/// Koçluk modu: kameranın o harekette gerçekte ne yaptığı.
/// - [full]: tekrar + açıklık + form kuralları, DOĞRULANMIŞ (bugün hiçbiri).
/// - [repTracking]: tekrar sayımı ve ana açının açıklığı; form uyarıları beta.
/// - [positionTracking]: yalnız kişinin pozisyonda/hareket hâlinde olduğu.
/// - [holdTracking]: pozisyonda kalınan süre.
/// - [guided]: kamera kullanılmaz; sesli/görsel rehberlik.
enum CoachMode { full, repTracking, positionTracking, holdTracking, guided }

/// Şimdilik bilerek Guided olan hareketler: 2B tek kamerayla küçük eklem
/// hareketi ya da izometrik kasılma güvenilir ölçülemiyor (2026-12-12 kararı).
/// Kalıcı değildir; kayıtlarla doğrulanan hareket buradan çıkarılabilir.
const coachGuidedOverrides = {'ankle_circles', 'quad_set', 'chin_tuck', 'pelvic_tilt', 'standing_pelvic_tilt'};

CoachMode coachModeFor(String exerciseId, MovementSpec? spec, {bool validated = false}) {
  if (spec == null || coachGuidedOverrides.contains(exerciseId)) return CoachMode.guided;
  return switch (spec.pattern) {
    HoldPattern() => CoachMode.holdTracking,
    ActivityPattern() => CoachMode.positionTracking,
    _ => validated ? CoachMode.full : CoachMode.repTracking,
  };
}

CoachMode coachModeOf(Exercise e) =>
    coachModeFor(e.id, CoachSpecs.byAnalyzerKey(e.camera.analyzerKey), validated: e.camera.status == CameraStatus.validated);

/// Kameranın bu harekette GERÇEKTEN ölçtükleri (`ev.coach.measures.<key>`).
/// Yalnız dirsek açısı ölçen bir algoritma tam form analizi gibi sunulmaz.
List<String> coachMeasures(MovementSpec spec) {
  final p = spec.pattern;
  return [
    if (p is CyclicPattern || p is AlternatingCyclicPattern || p is AlternatingHoldPattern) 'reps',
    if (spec.romMetric != null) 'range',
    if (p is HoldPattern || p is AlternatingHoldPattern) 'hold',
    if (p is ActivityPattern) 'movement',
    if (spec.faults.isNotEmpty) 'formBeta',
  ];
}

/// Doğrulama seviyesi. "validated" statüsü yalnız [multiUser] ile verilir;
/// tek kişinin testi yetmez.
enum CoachValidationLevel {
  /// Kod ve sentetik testleri geçiyor.
  synthetic,

  /// Gerçek cihazda ilk kez başarılı çalıştı (tek kişi/cihaz).
  firstDeviceRun,

  /// Farklı kullanıcı ve cihazlarla ölçülüp doğrulandı.
  multiUser,
}

/// Bilinen gerçek cihaz sonuçları. Varsayılan [CoachValidationLevel.synthetic].
const coachValidation = <String, CoachValidationLevel>{
  // Android'de ürün sahibinin denemesi (2026-12-06): iyi çalıştı; regresyon referansı.
  'neck_side_bend': CoachValidationLevel.firstDeviceRun,
};

CoachValidationLevel coachValidationOf(String exerciseId) => coachValidation[exerciseId] ?? CoachValidationLevel.synthetic;

/// Koçun yetenekleri ve gerçek durumları. Bir yetenek ancak ölçütleri geçince
/// "validated" olur; o zamana kadar arayüz bunu açıkça söyler.
enum CoachCapability { repsAndRange, formCues, symmetry, tempo, report }

const coachCapabilityStatus = <CoachCapability, CameraStatus>{
  CoachCapability.repsAndRange: CameraStatus.beta,
  CoachCapability.formCues: CameraStatus.inDevelopment,
  CoachCapability.symmetry: CameraStatus.inDevelopment,
  CoachCapability.tempo: CameraStatus.inDevelopment,
  CoachCapability.report: CameraStatus.inDevelopment,
};
