/// Seans sırasında harcanan yaklaşık enerji (kcal).
///
/// Yöntem: MET × 3,5 × kg / 200 = kcal/dk (ACSM). MET değerleri 2024 Adult
/// Compendium of Physical Activities'teki karşılıklarına göre kategori, seviye
/// ve darbe (zıplama) bilgisinden seçilir. Sonuç bir tahmindir: kişiden kişiye
/// ±%20–30 sapabilir; ekranda her zaman "yaklaşık" olarak gösterilir.
library;

import 'body_models.dart';
import 'session_builder.dart';

class EnergyEstimate {
  EnergyEstimate._();

  /// Kilo girilmemişse kullanılan referans ağırlık.
  static const referenceKg = 70.0;

  /// Set arası ve hareketler arası dinlenme (ayakta, nefes toparlama).
  static const restMet = 2.0;

  /// Bir hareketin çalışma süresindeki MET değeri.
  static double met(Exercise e) {
    final l = e.level.clamp(1, 3) - 1;
    switch (e.category) {
      case ExerciseCategory.cardio:
        // Zıplamalı (jumping jack, high knees): ~8; zıplamasız yerinde kardiyo seviyeye göre.
        return e.highImpact ? const [7.0, 8.0, 8.8][l] : const [3.8, 4.8, 5.8][l];
      case ExerciseCategory.strength:
        // Vücut ağırlığı / hafif direnç: orta 3,5 … zorlu 6,0.
        return const [3.5, 4.5, 6.0][l];
      case ExerciseCategory.functional:
        return const [3.3, 4.0, 5.0][l];
      case ExerciseCategory.mobility:
        return const [2.5, 2.8, 3.0][l];
      case ExerciseCategory.flexibility:
        return const [2.3, 2.5, 2.8][l];
      case ExerciseCategory.balance:
        return const [2.3, 2.5, 2.8][l];
      case ExerciseCategory.breathing:
        return 1.5;
    }
  }

  static double kcalPerMinute(double met, double kg) => met * 3.5 * kg / 200;

  /// Plan edilen seansın tahmini enerjisi.
  static double forItems(List<BuiltItem> items, {double? kg}) {
    final w = kg ?? referenceKg;
    var work = 0.0; // MET·saniye
    var workSec = 0;
    for (final it in items) {
      final s = it.sets * it.dosage.workSeconds;
      work += met(it.exercise) * s;
      workSec += s;
    }
    final restSec = SessionBuilder.durationOf(items) - workSec;
    return (work + restMet * restSec.clamp(0, 1 << 30)) / 60 * kcalPerMinute(1, w);
  }

  /// Gerçekte yapılan seansın tahmini enerjisi: planın çalışma MET ortalaması
  /// × yapılan çalışma süresi + kalan süre dinlenme MET'iyle.
  static double forPerformed(List<BuiltItem> items, {required int seconds, required int workSeconds, double? kg}) {
    final w = kg ?? referenceKg;
    var work = 0.0;
    var plannedWork = 0;
    for (final it in items) {
      final s = it.sets * it.dosage.workSeconds;
      work += met(it.exercise) * s;
      plannedWork += s;
    }
    final avgMet = plannedWork == 0 ? restMet : work / plannedWork;
    final rest = (seconds - workSeconds).clamp(0, 1 << 30);
    return (avgMet * workSeconds + restMet * rest) / 60 * kcalPerMinute(1, w);
  }

  /// Ekranda gösterilecek değer: 5'e yuvarlanır, en az 5.
  static int display(double kcal) => kcal <= 0 ? 0 : ((kcal / 5).round() * 5).clamp(5, 99999);
}
