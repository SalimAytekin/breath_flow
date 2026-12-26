import '../../body/domain/body_models.dart';
import '../engine/coach_trial.dart';
import '../engine/movement_spec.dart';
import '../engine/specs/specs.dart';
import '../ui/coach_launcher.dart';
import 'coach_catalog.dart';

/// Bir hareketin kamera koçu desteği. Etiket, filtre, detay, önizleme ve
/// oynatıcı aynı kaynağı kullanır (UX V2 · D1).
///
/// Teknik destek üyelikten bağımsızdır: Premium kilidi ya da ücretsiz hak
/// burada hesaba katılmaz; onlar [CoachAccess] ile ayrıca sorulur.
enum CoachSupport {
  /// Kamera bu harekette kullanılmaz (tanım yok, doğrulanmayı bekliyor ya da Guided).
  none,

  /// Kamera tanımı var ama bu platformda henüz yok (ör. yalnız Android).
  otherPlatform,

  /// Bu cihazda kamera koçuyla açılabilir.
  available,
}

/// Teknik destek: yalnız durum, analiz tanımı, koçluk modu ve platform.
CoachSupport coachSupportOf(Exercise e) {
  final open = switch (e.camera.status) {
    CameraStatus.beta || CameraStatus.validated => true,
    // Doğrulanana kadar yalnız test sürümünde denenir.
    CameraStatus.inDevelopment => CoachTrial.on,
    CameraStatus.none => false,
  };
  if (!open) return CoachSupport.none;
  if (CoachSpecs.byAnalyzerKey(e.camera.analyzerKey) == null) return CoachSupport.none;
  // Guided hareketlerde (ör. chin tuck) kamera vaadi yok.
  if (coachModeOf(e) == CoachMode.guided) return CoachSupport.none;
  return CoachLauncher.platformSupported(e) ? CoachSupport.available : CoachSupport.otherPlatform;
}

/// Kameranın bu harekette ölçtükleri (`ev.coach.measures.<key>`), destek yoksa boş.
List<String> coachMeasuresOf(Exercise e) {
  if (coachSupportOf(e) == CoachSupport.none) return const [];
  final spec = CoachSpecs.byAnalyzerKey(e.camera.analyzerKey);
  return spec == null ? const [] : coachMeasures(spec);
}

/// Etikette gösterilen tek ana ölçüm: tekrar > tutuş süresi > hareket süresi.
/// Örn. kol çevirme için "hareket süresi"; tekrar sayımı vaat edilmez (D2).
String? coachPrimaryMeasure(Exercise e) {
  final m = coachMeasuresOf(e);
  for (final k in const ['reps', 'hold', 'movement']) {
    if (m.contains(k)) return k;
  }
  return null;
}

/// Seansta kamera koçunun açılabildiği hareket sayısı (aynı hareket bir kez).
int coachMovesIn(Iterable<Exercise> exercises) =>
    exercises.where((e) => coachSupportOf(e) == CoachSupport.available).map((e) => e.id).toSet().length;

/// Ana ölçüme göre kalıbın sınıfı (test ve açıklama için).
String coachPatternKind(MovementSpec spec) => switch (spec.pattern) {
      HoldPattern() => 'hold',
      ActivityPattern() => 'movement',
      _ => 'reps',
    };
