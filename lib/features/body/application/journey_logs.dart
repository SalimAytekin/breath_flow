/// Oynatıcının sonucundan hareket bazında performans kaydı (Exercise Journey V2).
///
/// Kişinin kendi bitirdiği setlerde ([userEndsSet]) gerçek tekrar ve ağırlık
/// yazılır: hedef hazır gelir, kişi farklı yaptıysa düzeltir. Her setin tekrarının
/// nereden geldiği de yazılır; kameranın hiç saymadığı ve kişinin doğrulamadığı set
/// "bilinmiyor" kalır. Süreli sette yapılan süre yazılır.
///
/// [offPlan]: kendi seansı ya da hazır program (yolculuğun hesabına girmez).
/// [before]: yalnız bu sıradan önceki hareketler (yarım seansın saklanan kısmı).
library;

export '../domain/set_tracking.dart' show tracksLoad;

import '../domain/body_models.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/performance.dart';
import '../domain/session_builder.dart';
import '../domain/set_tracking.dart';
import 'session_player_controller.dart';

List<ExerciseLog> logsFromPlayer(
  SessionPlayerController c, {
  JourneySession? journey,
  required int index,
  required DateTime at,
  bool lowEnergy = false,
  ItemEffort? overall,
  Map<String, ItemEffort> effortFor = const {},
  bool offPlan = false,
  int? before,
}) {
  final out = <ExerciseLog>[];
  var n = 0;
  // Aynı seansta aynı an olmasın diye her kayda bir milisaniye eklenir (birleştirme anahtarı).
  DateTime stamp() => at.add(Duration(milliseconds: n++));
  String? familyOf(Exercise e) => journey?.infoFor(e.id)?.family ?? e.family;
  for (var i = 0; i < (before ?? c.items.length); i++) {
    final it = c.items[i];
    if (it.block != BlockKind.main || c.removedAt.contains(i)) continue;
    final reached = c.endedAt == null || i <= c.endedAt!;
    final skipped = c.skippedAt.contains(i) || !reached;
    final timed = it.dosage.type == DosageType.time;
    final short = c.shortAt[i];
    final sets = c.results[i] ?? const <SetResult>[];
    final real = sets.isNotEmpty && userEndsSet(it);
    // Yolculuk dışında yalnız gerçekten yapılan ana hareketler yazılır.
    if (offPlan && (sets.isEmpty || isGuided(it.exercise))) continue;
    out.add(ExerciseLog(
      exerciseId: it.exercise.id,
      family: familyOf(it.exercise),
      at: stamp(),
      index: index,
      setsPlanned: it.sets,
      setsDone: c.setsDoneAt[i] ?? 0,
      target: it.plannedAmount,
      done: real ? ExerciseLog.averageOf(sets) : (timed && short != null ? short : it.dosage.amount),
      timed: timed,
      loadKg: mainLoad(sets),
      style: it.dosage.style,
      sets: real || timed ? sets : const [],
      offPlan: offPlan,
      effort: effortFor[it.exercise.id] ?? overall,
      swappedFrom: it.adaptedFrom?.id,
      skipped: skipped && (c.setsDoneAt[i] ?? 0) == 0,
      lowEnergy: lowEnergy,
    ));
  }
  // Kolaylaştırılan ya da değiştirilen hareketin yapılmış setleri kaybolmaz;
  // yolculuğun hesabı eskisi gibi yalnız yerine gelen hareketi sayar.
  for (final (it, sets) in c.leftBehind) {
    if (isGuided(it.exercise)) continue;
    out.add(ExerciseLog(
      exerciseId: it.exercise.id,
      family: familyOf(it.exercise),
      at: stamp(),
      index: index,
      setsPlanned: it.sets,
      setsDone: sets.length,
      target: it.plannedAmount,
      done: ExerciseLog.averageOf(sets),
      timed: it.dosage.type == DosageType.time,
      loadKg: mainLoad(sets),
      style: it.dosage.style,
      sets: sets,
      offPlan: true,
    ));
  }
  // Ağrı bütün akışlarda yazılır (güvenlik hesabı için, yalnız cihazda). Yolculuk dışında
  // yapılmış setler yukarıda zaten yazıldı: ağrı kaydı set saymaz.
  for (final (it, sets) in c.stoppedForDiscomfort) {
    if (it.block != BlockKind.main) continue;
    out.add(ExerciseLog(
      exerciseId: it.exercise.id,
      family: familyOf(it.exercise),
      at: stamp(),
      index: index,
      setsPlanned: it.sets,
      setsDone: offPlan ? 0 : sets,
      target: it.plannedAmount,
      done: it.dosage.amount,
      timed: it.dosage.type == DosageType.time,
      offPlan: offPlan,
      effort: ItemEffort.hard,
      lowEnergy: lowEnergy,
      discomfort: true,
    ));
  }
  return out;
}
