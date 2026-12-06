import '../../body/data/body_content.dart';
import '../../body/domain/body_models.dart';
import '../ui/coach_launcher.dart';

/// Kamera koçu kataloğu: hangi hareket hangi durumda.
class CoachCatalog {
  final BodyContent content;
  const CoachCatalog(this.content);

  List<Exercise> _by(CameraStatus s) =>
      content.exerciseList.where((e) => e.camera.status == s).toList()..sort((a, b) => a.id.compareTo(b.id));

  List<Exercise> get validated => _by(CameraStatus.validated);
  List<Exercise> get beta => _by(CameraStatus.beta);
  List<Exercise> get inDevelopment => _by(CameraStatus.inDevelopment);

  /// Bu cihazda şu an başlatılabilenler.
  List<Exercise> get tryable => [...validated, ...beta].where(CoachLauncher.isAvailable).toList();
}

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
