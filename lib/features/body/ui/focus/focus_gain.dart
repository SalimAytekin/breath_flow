import '../../domain/journey_v2/engine.dart';
import '../../domain/journey_v2/focus.dart';
import '../../domain/journey_v2/v2_engine.dart';
import '../../domain/journey_v2/volume.dart';
import '../../domain/session_builder.dart';

/// Kişinin ilk iki haftasında bölge başına haftalık çalışma seti. Kalçada yalnız kalçaya özel
/// hareketlerin setleri sayılır: odak orada set değil hareket artırır.
///
/// Tahmin değildir: motor aynı kişi için seansları gerçekten kurar. Ekran takılmasın diye
/// seanslar arasında sıra verilir.
Future<Map<FocusRegion, double>> focusSets(V2JourneyEngine engine, JourneyUser user, {required DateTime now, bool Function()? stop}) async {
  const weeks = 2;
  final days = user.daysPerWeek.clamp(2, 6);
  final vol = <String, double>{};
  var hip = 0.0;
  for (var i = 0; i < days * weeks; i++) {
    await Future<void>.delayed(Duration.zero);
    if (stop?.call() ?? false) return const {};
    final s = engine.session(user, JourneyHistory(startedAt: now), i, now: now.add(Duration(days: i ~/ days * 7 + i % days)));
    final main = s.built.block(BlockKind.main).toList();
    volumeOf([for (final it in main) (it.exercise, it.sets, s.infoFor(it.exercise.id)?.role ?? '')]).forEach((g, n) => vol[g] = (vol[g] ?? 0) + n);
    for (final it in main) {
      if (hipFocusFamilies.contains(it.exercise.family)) hip += it.sets;
    }
  }
  return {
    for (final r in FocusRegion.values) r: (r == FocusRegion.glutes ? hip : r.groups.fold(0.0, (a, g) => a + (vol[g] ?? 0))) / weeks,
  };
}
