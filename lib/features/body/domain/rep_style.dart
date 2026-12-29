/// Yavaş iniş ve bekleme (K-40): hareketin hangi anında yapıldığı.
///
/// Saf Dart: yalnız çeviri anahtarlarını verir.
library;

import 'body_models.dart';
import 'body_regions.dart';

/// Yavaşlayan faz: vücut iner, ağırlık/kol/bacak iner ya da bant bırakılır.
enum SlowPhase { down, lower, release }

/// Beklenen an: altta, yukarıda ya da çekişin sonunda.
enum PausePoint { bottom, top, pulled }

const _top = {'bridge', 'calf_raise', 'back_extension', 'hip_abduction', 'knee_extension', 'straight_leg_raise', 'elbow_flexion', 'shoulder_abduction'};

const _bodyPatterns = {
  MovementPattern.squat,
  MovementPattern.lunge,
  MovementPattern.hinge,
  MovementPattern.pushH,
  MovementPattern.pushV,
};

SlowPhase slowPhaseOf(Exercise e) {
  if (e.equipment.contains(Equipment.band)) return SlowPhase.release;
  // Ayakta geriye bacak kaldırma: inen gövde değil bacaktır.
  if (e.id == 'standing_hip_extension') return SlowPhase.lower;
  if (!_bodyPatterns.contains(e.pattern)) return e.family == 'calf_raise' ? SlowPhase.down : SlowPhase.lower;
  // Yatarak ya da ayakta itişte inen ağırlıktır.
  final press = e.pattern == MovementPattern.pushH || e.pattern == MovementPattern.pushV;
  return press && (e.equipment.any(const {Equipment.dumbbell, Equipment.barbell}.contains) || homeLoadMoves.contains(e.id)) ? SlowPhase.lower : SlowPhase.down;
}

PausePoint pausePointOf(Exercise e) {
  if (_top.contains(e.family)) return PausePoint.top;
  if (e.id == 'dumbbell_kickback') return PausePoint.top;
  if (e.pattern == MovementPattern.pullH) {
    return e.family == 'horizontal_pull' || e.equipment.contains(Equipment.band) ? PausePoint.pulled : PausePoint.top;
  }
  return PausePoint.bottom;
}

/// İpucunun çeviri anahtarları, söylenme sırasıyla; normal biçimde boştur.
List<String> styleCueKeys(Exercise e, RepStyle style) => switch (style) {
      RepStyle.normal => const [],
      RepStyle.slow => ['ev.style.${slowPhaseOf(e).name}'],
      RepStyle.pause => ['ev.style.${slowPhaseOf(e).name}', 'ev.style.${pausePointOf(e).name}'],
    };
