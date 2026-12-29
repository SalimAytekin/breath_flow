import 'body_models.dart';
import 'body_regions.dart' show HomeSupport, SupportRules;

enum BlockKind { warmup, main, cooldown }

enum SessionLength { short, standard, long }

class BuiltItem {
  final Exercise exercise;
  final BlockKind block;
  final int sets;
  final Dosage dosage;
  final int restSeconds;

  /// Kullanıcının tercihi ya da ekipmanı yüzünden yerine bu hareket geldiyse
  /// asıl hareket.
  final Exercise? adaptedFrom;

  /// "Zor geldi" ile hedef azaltıldıysa asıl hedef; kayıt ona göre yazılır, azaltılmış
  /// hedefi tamamlamak ilerleme sayılmaz.
  final int? fullAmount;

  const BuiltItem({
    required this.exercise,
    required this.block,
    required this.sets,
    required this.dosage,
    required this.restSeconds,
    this.adaptedFrom,
    this.fullAmount,
  });

  /// Setin planlanan hedefi (azaltılmamış).
  int get plannedAmount => fullAmount ?? dosage.amount;

  BuiltItem copyWith({Exercise? exercise, int? sets, Dosage? dosage, Exercise? adaptedFrom, int? fullAmount}) => BuiltItem(
        exercise: exercise ?? this.exercise,
        block: block,
        sets: sets ?? this.sets,
        dosage: dosage ?? this.dosage,
        restSeconds: restSeconds,
        adaptedFrom: adaptedFrom ?? this.adaptedFrom,
        fullAmount: fullAmount ?? (exercise == null ? this.fullAmount : null),
      );
}

class BuiltSession {
  final String? programId;
  final int? sessionIndex;
  final LText title;
  final List<BuiltItem> items;
  final int removedCount;

  const BuiltSession({this.programId, this.sessionIndex, required this.title, required this.items, this.removedCount = 0});

  int get adaptedCount => items.where((i) => i.adaptedFrom != null).length;
  List<BuiltItem> block(BlockKind k) => items.where((i) => i.block == k).toList();

  /// Hesaplanan toplam süre (saniye): çalışma + set arası dinlenme +
  /// hareketler arası dinlenme + geçişler. Etiketle yazılmaz, hesaplanır.
  int get totalSeconds => SessionBuilder.durationOf(items);
  int get totalMinutes => (totalSeconds / 60).round().clamp(1, 999);

  /// Isınması ve soğuması olmayan hâli; ana bölümü olmayan seans (esneme, mola) aynen kalır.
  BuiltSession get mainOnly => items.any((i) => i.block == BlockKind.main) ? _only((i) => items[i].block == BlockKind.main) : this;

  /// [at] sırasındaki adımlar olmadan.
  BuiltSession without(Set<int> at) => at.isEmpty ? this : _only((i) => !at.contains(i));

  BuiltSession _only(bool Function(int i) keep) => BuiltSession(
        programId: programId,
        sessionIndex: sessionIndex,
        title: title,
        items: [for (var i = 0; i < items.length; i++) if (keep(i)) items[i]],
        removedCount: removedCount,
      );
}

/// Kullanıcıya göre seans kurulumunda kullanılan bilgiler.
class BuildContextData {
  final Set<MovementPreference> preferences;
  final Set<Equipment> equipment;
  final int intensityStep; // -2..+2, her adım %10


  /// Kişi evinde havlu olmadığını söyledi: havlu isteyen hareket kendiliğinden seçilmez.
  final bool noTowel;
  const BuildContextData({this.preferences = const {}, this.equipment = const {}, this.intensityStep = 0, this.noTowel = false});
}

class SessionBuilder {
  static const int transitionSeconds = 5;

  /// Tarafı değiştirmek için oynatıcının verdiği süre: iki tarafı ayrı ayrı yapılan her sette bir.
  static const int sideSwitchSeconds = 5;
  final Map<String, Exercise> exercises;

  const SessionBuilder(this.exercises);

  static int durationOf(List<BuiltItem> items) {
    var total = 0;
    for (var i = 0; i < items.length; i++) {
      final it = items[i];
      total += it.sets * it.dosage.workSeconds;
      if (it.dosage.perSide && !it.exercise.alternates) total += it.sets * sideSwitchSeconds;
      total += (it.sets - 1) * it.restSeconds;
      if (i < items.length - 1) total += it.restSeconds + transitionSeconds;
    }
    return total;
  }

  /// Duvar ve "ekipman yok" her evde var sayılır.
  static bool hasEquipment(Exercise e, Set<Equipment> available) {
    for (final eq in e.equipment) {
      if (eq == Equipment.none || eq == Equipment.wall) continue;
      if (!available.contains(eq)) return false;
    }
    return true;
  }

  static bool conflicts(Exercise e, BuildContextData ctx) {
    if (!hasEquipment(e, ctx.equipment)) return true;
    if (ctx.noTowel && SupportRules.supportOf(e) == HomeSupport.towel) return true;
    for (final p in e.avoidFor) {
      if (ctx.preferences.contains(p)) return true;
    }
    if (e.highImpact &&
        (ctx.preferences.contains(MovementPreference.noJumping) || ctx.preferences.contains(MovementPreference.quiet))) {
      return true;
    }
    if (e.position == Position.floor && ctx.preferences.contains(MovementPreference.noFloor)) return true;
    return false;
  }

  /// Kişinin söylediği diz ya da bel hassasiyetini zorlamayan hareket mi?
  static bool _spares(Exercise e, BuildContextData ctx) =>
      (e.knee == Suitability.ok || !ctx.preferences.contains(MovementPreference.kneeFriendly)) &&
      (e.back == Suitability.ok || !ctx.preferences.contains(MovementPreference.backFriendly));

  /// Kullanıcıya uygun hareketi bulur: önce açık uyarlama, sonra kolay versiyon.
  /// Uyarlamalar arasında hassasiyetine uygun olan öne geçer (yere inmeyen ve
  /// belini koruyan kişiye eğilerek yapılan karşılık verilmez).
  Exercise? resolve(Exercise e, BuildContextData ctx, [int depth = 0]) {
    if (depth > 4) return null;
    if (!conflicts(e, ctx)) return e;
    Exercise? second;
    for (final p in ctx.preferences) {
      final alt = e.adaptations[p];
      if (alt != null && exercises[alt] != null) {
        final r = resolve(exercises[alt]!, ctx, depth + 1);
        if (r != null && _spares(r, ctx)) return r;
        second ??= r;
      }
    }
    if (second != null) return second;
    final easier = e.easier == null ? null : exercises[e.easier!];
    if (easier != null) return resolve(easier, ctx, depth + 1);
    return null;
  }

  BuiltSession build(
    Program program,
    int sessionIndex,
    BuildContextData ctx, {
    SessionLength length = SessionLength.standard,
    Dosage? Function(Exercise e)? goalOf,
  }) {
    final week = program.isPlan ? sessionIndex ~/ program.sessionsPerWeek : 0;
    final factor = program.factorForWeek(week) * (1 + 0.1 * ctx.intensityStep);
    final tpl = program.templateFor(sessionIndex);
    return buildTemplate(tpl, ctx,
        factor: factor,
        goalOf: goalOf,
        baseSets: program.sets,
        rest: program.restSeconds,
        length: length,
        programId: program.id,
        sessionIndex: sessionIndex,
        title: tpl.name.isEmpty ? program.name : tpl.name);
  }

  /// [goalOf]: ana hareketin kişinin kendi performansından gelen hedefi; haftalık artışın
  /// ([factor]) yerine geçer. null dönerse haftalık artış sürer.
  BuiltSession buildTemplate(
    SessionTemplate tpl,
    BuildContextData ctx, {
    double factor = 1.0,
    Dosage? Function(Exercise e)? goalOf,
    int baseSets = 1,
    int rest = 20,
    SessionLength length = SessionLength.standard,
    String? programId,
    int? sessionIndex,
    required LText title,
  }) {
    final items = <BuiltItem>[];
    var removed = 0;

    void add(List<SessionItem> list, BlockKind kind) {
      for (final si in list) {
        final original = exercises[si.exerciseId];
        if (original == null) continue;
        final ex = resolve(original, ctx);
        if (ex == null) {
          removed++;
          continue;
        }
        final isMain = kind == BlockKind.main && !ex.isBreathing;
        var sets = isMain ? (si.sets ?? baseSets) : 1;
        if (isMain && length == SessionLength.short) sets = 1;
        if (isMain && length == SessionLength.long) sets += 1;
        final base = ex.id == original.id ? (si.dosage ?? ex.dosage) : ex.dosage;
        final dosage = isMain ? goalOf?.call(ex) ?? base.scaled(factor) : base;
        items.add(BuiltItem(
          exercise: ex,
          block: kind,
          sets: sets,
          dosage: dosage,
          restSeconds: ex.isBreathing || kind != BlockKind.main ? 5 : si.rest ?? rest,
          adaptedFrom: ex.id == original.id ? null : original,
        ));
      }
    }

    if (length != SessionLength.short || tpl.warmup.length <= 1) {
      add(tpl.warmup, BlockKind.warmup);
    } else {
      add(tpl.warmup.take(1).toList(), BlockKind.warmup);
    }
    add(tpl.main, BlockKind.main);
    if (length != SessionLength.short || tpl.cooldown.length <= 1) {
      add(tpl.cooldown, BlockKind.cooldown);
    } else {
      add(tpl.cooldown.take(1).toList(), BlockKind.cooldown);
    }

    return BuiltSession(programId: programId, sessionIndex: sessionIndex, title: title, items: items, removedCount: removed);
  }

  /// Tek bir hareketi denemek için mini seans.
  BuiltSession single(Exercise e, BuildContextData ctx) => BuiltSession(
        title: e.name,
        items: [BuiltItem(exercise: e, block: BlockKind.main, sets: 1, dosage: e.dosage, restSeconds: 0)],
      );
}
