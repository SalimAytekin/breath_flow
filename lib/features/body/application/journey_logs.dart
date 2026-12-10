/// Oynatıcının sonucundan hareket bazında performans kaydı (Exercise Journey V2).
///
/// Kamera tekrar sayısı doğrulanmadığı sürece kayda girmez (K-35): tekrarlı sette
/// kullanıcının "Bitti" demesi hedefin yapıldığı anlamına gelir; süreli sette
/// erken bitirilen süre kaydedilir.
library;

import '../domain/body_models.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/performance.dart';
import '../domain/session_builder.dart';
import 'session_player_controller.dart';

List<ExerciseLog> logsFromPlayer(
  SessionPlayerController c, {
  JourneySession? journey,
  required int index,
  required DateTime at,
  bool lowEnergy = false,
  ItemEffort? overall,
  Map<String, ItemEffort> effortFor = const {},
  Map<String, double> kgFor = const {},
}) {
  final out = <ExerciseLog>[];
  var n = 0;
  // Aynı seansta aynı an olmasın diye her kayda bir milisaniye eklenir (birleştirme anahtarı).
  DateTime stamp() => at.add(Duration(milliseconds: n++));
  String? familyOf(Exercise e) => journey?.infoFor(e.id)?.family ?? e.family;
  for (var i = 0; i < c.items.length; i++) {
    final it = c.items[i];
    if (it.block != BlockKind.main || c.removedAt.contains(i)) continue;
    final reached = c.endedAt == null || i <= c.endedAt!;
    final skipped = c.skippedAt.contains(i) || !reached;
    final timed = it.dosage.type == DosageType.time;
    final short = c.shortAt[i];
    out.add(ExerciseLog(
      exerciseId: it.exercise.id,
      family: familyOf(it.exercise),
      at: stamp(),
      index: index,
      setsPlanned: it.sets,
      setsDone: c.setsDoneAt[i] ?? 0,
      target: it.dosage.amount,
      done: timed && short != null ? short : it.dosage.amount,
      timed: timed,
      loadKg: kgFor[it.exercise.id],
      effort: effortFor[it.exercise.id] ?? overall,
      swappedFrom: it.adaptedFrom?.id,
      skipped: skipped && (c.setsDoneAt[i] ?? 0) == 0,
      lowEnergy: lowEnergy,
    ));
  }
  for (final (it, sets) in c.stoppedForDiscomfort) {
    if (it.block != BlockKind.main) continue;
    out.add(ExerciseLog(
      exerciseId: it.exercise.id,
      family: familyOf(it.exercise),
      at: stamp(),
      index: index,
      setsPlanned: it.sets,
      setsDone: sets,
      target: it.dosage.amount,
      done: it.dosage.amount,
      timed: it.dosage.type == DosageType.time,
      effort: ItemEffort.hard,
      lowEnergy: lowEnergy,
      discomfort: true,
    ));
  }
  return out;
}

/// Ağırlık takibi yapılan (dambıl/halter) ana hareketler: özet ekranında kg sorulur.
bool tracksLoad(Exercise e) => e.equipment.contains(Equipment.dumbbell) || e.equipment.contains(Equipment.barbell);
