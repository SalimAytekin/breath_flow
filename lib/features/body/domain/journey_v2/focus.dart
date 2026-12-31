/// Odak bölgesi (K-63): kişinin özellikle geliştirmek istediği en çok üç bölge.
///
/// Süre uzamaz: odağa giden setler bitiriş bölümünden, sonra haftalık alt sınırının üstünde
/// kalan diğer kaslardan gelir. Kalçada set sayısı değil kalçaya özel hareket artar.
library;

import '../body_models.dart';

enum FocusRegion {
  chest(['chest']),
  shoulders(['shoulders']),
  arms(['biceps', 'triceps']),
  abs(['core']),
  back(['back']),
  legs(['quads', 'hamstrings']),
  glutes(['glutes']);

  /// Haftalık sette sayılan kas grupları (bkz. volume.dart).
  final List<String> groups;
  const FocusRegion(this.groups);

  static FocusRegion? parse(Object? raw) => values.where((r) => r.name == raw).firstOrNull;
}

const maxFocusRegions = 3;

/// Soru yalnız kas geliştirmek ya da kilo vermek hedefler arasındaysa sorulur.
bool asksFocus(Iterable<Goal> goals) => goals.contains(Goal.buildMuscle) || goals.contains(Goal.loseWeight);

/// Kas grubu başına haftada eklenen set: tek bölgede 3, birden çok bölgede 2.
int focusBonus(int regions) => regions <= 1 ? 3 : 2;

/// [bonus] setin [days] güne bölünmesinde [day] sırasındaki günün payı.
int focusQuota(int bonus, int days, int day) => (day + 1) * bonus ~/ days - day * bonus ~/ days;

/// Doğrudan kalçayı çalıştıran aileler; squat ve lunge odak sayılmaz.
const hipFocusFamilies = {'bridge', 'hip_abduction'};

/// Odağın istediği kas grupları, seçim sırasıyla.
List<String> focusGroups(Iterable<FocusRegion> focus) => [for (final r in focus) ...r.groups];
