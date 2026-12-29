import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/clinical_rules.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/families.dart' show coreFamilyPatterns, isWeighted;
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/same_movement.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_maker.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tek seanslık antrenman kurucusu (K-52), gerçek katalogla.
final now = DateTime(2026, 12, 28, 18);
late Map<String, Exercise> ex;
late V2JourneyEngine engine;

const none = {Equipment.none}, dumbbell = {Equipment.none, Equipment.dumbbell};
const everything = {Equipment.none, Equipment.wall, Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell};

MakerPerson person(Experience x, {int active = 0, int index = 0, Set<MovementPreference> prefs = const {}, ExercisePrefs choices = const ExercisePrefs(), List<ExerciseLog> log = const []}) {
  final u = JourneyUser(goals: const [Goal.buildMuscle], experience: x, activeDays: active, minutes: 20, daysPerWeek: 3, equipment: none, preferences: prefs);
  return MakerPerson(limits: engine.limitsFor(u, JourneyHistory(prefs: choices), index, now: now), log: log, prefs: choices);
}

MakerPerson get newcomer => person(Experience.newcomer);
MakerPerson get returning => person(Experience.returning, active: 1, index: 12);
MakerPerson get regular => person(Experience.regular, active: 3, index: 30);

MakeRequest regions(List<BodyRegion> r, int minutes,
        {Set<Equipment> gear = none, int count = 1, Set<HomeSupport> have = const {}, GearUse use = GearUse.auto, Set<BodyRegion> partial = const {}}) =>
    MakeRequest(mode: MakerMode.region, regions: r, minutes: minutes, equipment: gear, dumbbells: count, supports: have, use: use, partial: partial);

SessionMaker maker(MakeRequest q, MakerPerson who) => SessionMaker(ex, q, who, now);
MadeSession make(MakeRequest q, MakerPerson who) => maker(q, who).make();
bool pairOf(Exercise e) => e.equipment.contains(Equipment.dumbbell) && e.dumbbells > 1;
Iterable<Exercise> mainOf(MadeSession m) => m.session!.block(BlockKind.main).map((i) => i.exercise);
List<(String, int, int, int)> doseOf(BuiltSession s) => [for (final i in s.items) (i.exercise.id, i.sets, i.dosage.amount, i.restSeconds)];

ExerciseLog done(String id, DateTime at, {int sets = 3, int reps = 10, double? kg, bool skipped = false, PerfSource? source}) => ExerciseLog(
      exerciseId: id,
      family: ex[id]!.family,
      at: at,
      index: 0,
      setsPlanned: sets,
      setsDone: sets,
      target: reps,
      done: reps,
      loadKg: kg,
      sets: [for (var i = 0; i < sets; i++) SetResult(reps, kg: kg, source: source)],
      skipped: skipped,
      offPlan: true,
    );

void main() {
  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    ex = BodyContent.fromData(p.$1, p.$2).exercises;
    engine = V2JourneyEngine(ex);
  });

  group('bölgeler', () {
    test('bölgeyi yalnız birincil kas karşılar; bel tek başına Sırt ya da Karın değildir', () {
      expect(regionsOf(ex['push_up']!), {BodyRegion.chest, BodyRegion.triceps}.intersection(regionsOf(ex['push_up']!)));
      expect(regionsOf(ex['push_up']!), contains(BodyRegion.chest));
      for (final e in ex.values.where((e) => e.primaryMuscles.length == 1 && e.primaryMuscles.first == 'lower_back')) {
        expect(regionsOf(e), isEmpty, reason: e.id);
        expect(searchRegionsOf(e), containsAll([BodyRegion.back, BodyRegion.abs]), reason: e.id);
      }
    });

    test('arka omuz aramada Omuz ve Sırt\'ta bulunur', () {
      final rear = ex.values.where(rearDeltsOnly).toList();
      expect(rear, isNotEmpty);
      for (final e in rear) {
        expect(searchRegionsOf(e), containsAll([BodyRegion.shoulders, BodyRegion.back]), reason: e.id);
      }
    });

    test('kartta yazan her ihtiyaç bir kurala bağlı', () {
      expect(ex.values.where((e) => !SupportRules.known(e)).map((e) => e.id), isEmpty);
    });
  });

  group('Seanslarım\'a kaydet (K-53)', () {
    List<Object?> all(BuiltSession s) => [
      for (final i in s.items)
        [i.exercise.id, i.block, i.sets, i.restSeconds, i.dosage.type, i.dosage.amount, i.dosage.perSide, i.dosage.secondsPerRep, i.dosage.style],
    ];

    test('kaydedip açınca ısınma, sıra, doz, tempo, taraf ve dinlenme aynıdır', () {
      var n = 0;
      for (final who in [newcomer, regular]) {
        for (final minutes in const [5, 10, 20, 30, 45]) {
          for (final q in [
            for (final gear in [none, everything]) ...[
              regions([BodyRegion.glutes, BodyRegion.chest], minutes, gear: gear, count: 2, have: HomeSupport.values.toSet()),
              MakeRequest(mode: MakerMode.full, minutes: minutes, equipment: gear, dumbbells: 2, supports: HomeSupport.values.toSet()),
              for (final t in Tempo.values) MakeRequest(mode: MakerMode.cardio, minutes: minutes, tempo: t, noJump: true, equipment: gear),
              for (final a in StretchArea.values) MakeRequest(mode: MakerMode.mobility, minutes: minutes, area: a, equipment: gear),
            ],
          ]) {
            final s = make(q, who).session;
            if (s == null) continue;
            n++;
            expect(s.items.length, lessThanOrEqualTo(CustomSession.maxItems));
            expect({for (final i in s.items) i.exercise.id}, hasLength(s.items.length), reason: q.key);
            final json = jsonDecode(jsonEncode(CustomSession.built(s, id: 'c', name: 'x', at: now).toJson()));
            final back = CustomSession.fromJson(json)!.build((id) => ex[id]);
            expect(all(back), all(s), reason: q.key);
            expect(back.totalSeconds, s.totalSeconds);
          }
        }
      }
      expect(n, greaterThan(100));
    });

    test('yeni hareket soğumanın önüne gelir; sürüklenen hareket bölüm sırasını bozmaz', () {
      const items = [
        CustomItem(exerciseId: 'a', sets: 1, amount: 30, block: BlockKind.warmup, rest: 5),
        CustomItem(exerciseId: 'b', sets: 3, amount: 10, rest: 60),
        CustomItem(exerciseId: 'c', sets: 1, amount: 30, block: BlockKind.cooldown, rest: 5),
      ];
      List<(String, BlockKind)> of(List<CustomItem> l) => [for (final i in l) (i.exerciseId, i.block)];
      expect(of(CustomSession.added(items, const CustomItem(exerciseId: 'd', sets: 2, amount: 8))).map((e) => e.$1), ['a', 'b', 'd', 'c']);
      expect(of(CustomSession.moved(items, 0, 2)), [('b', BlockKind.main), ('c', BlockKind.cooldown), ('a', BlockKind.cooldown)]);
      expect(of(CustomSession.moved(items, 2, 0)), [('c', BlockKind.warmup), ('a', BlockKind.warmup), ('b', BlockKind.main)]);
      expect(items[1].copyWith(sharedRest: true).rest, isNull);
    });
  });

  group('bölgesel', () {
    test('ekipmansız başlangıçta biceps sessizce düşmez; göğüs kaybolmadan seçim değişir', () {
      final m = make(regions([BodyRegion.biceps, BodyRegion.chest], 20), newcomer);
      expect(m.session, isNull);
      final issue = m.issues.single;
      expect(issue.kind, MakerIssueKind.noMove);
      expect(issue.regions, [BodyRegion.biceps]);
      expect(issue.reason, MakerReason.gear);
      // Önerilen her ekipman gerçekten işe yarar ve göğüs seçili kalır.
      expect(issue.of([MakerFixKind.gear]), isNotEmpty);
      for (final f in issue.of([MakerFixKind.gear, MakerFixKind.pair, MakerFixKind.support])) {
        expect(f.to.regions, [BodyRegion.biceps, BodyRegion.chest]);
        expect(make(f.to, newcomer).issues.where((i) => i.kind == MakerIssueKind.noMove), isEmpty);
      }
      final drop = issue.of([MakerFixKind.remove]).single;
      expect(drop.to.regions, [BodyRegion.chest]);
      expect(mainOf(make(drop.to, newcomer)).every((e) => regionsOf(e).contains(BodyRegion.chest)), isTrue);
    });

    test('tek dambılda iki dambıl isteyen hareket yok; destek varsayılmaz', () {
      for (final who in [newcomer, returning, regular]) {
        for (final a in BodyRegion.values) {
          for (final b in BodyRegion.values.where((b) => b.index > a.index)) {
            final q = regions([a, b], 30, gear: dumbbell), m = make(q, who);
            if (m.session == null) continue;
            for (final i in m.session!.items) {
              expect(pairOf(i.exercise), isFalse, reason: '${a.name}+${b.name}: ${i.exercise.id}');
              expect(SupportRules.met(i.exercise, q.equipment, q.supports), isTrue, reason: i.exercise.id);
              for (final o in i.block == BlockKind.main ? maker(q, who).alternatives(m.session!, i.exercise.id) : const <Never>[]) {
                expect(pairOf(o.exercise), isFalse, reason: o.exercise.id);
              }
            }
          }
        }
      }
    });

    test('üç bölge ve 10 dakika: sığıyorsa engel yok, yalnız 20 dk önerilir', () {
      final q = regions([BodyRegion.chest, BodyRegion.abs, BodyRegion.glutes], 10);
      expect(q.wantsMoreTime, isTrue);
      expect(q.copyWith(minutes: 20).wantsMoreTime, isFalse);
      final m = make(q, newcomer);
      expect(m.issues, isEmpty);
      expect(m.session!.totalSeconds, lessThanOrEqualTo(10 * 60 + ClinicalRules.durationGraceSeconds));
      expect(mainOf(m).length, 3);
    });

    test('yetmeyen sürede çalışan süre ve bölge azaltma önerilir', () {
      final q = regions([BodyRegion.glutes, BodyRegion.quads, BodyRegion.hamstrings], 10,
          gear: const {Equipment.none, Equipment.chair, Equipment.dumbbell}, partial: {BodyRegion.hamstrings});
      final m = make(q, newcomer);
      expect(m.issues.single.kind, MakerIssueKind.tooShort);
      final fix = m.issues.single;
      expect(fix.of([MakerFixKind.minutes]).single.to.minutes, greaterThan(10));
      expect(fix.of([MakerFixKind.remove]), isNotEmpty);
      for (final f in fix.fixes) {
        expect(make(f.to, newcomer).session, isNotNull, reason: '${f.kind.name} ${f.to.minutes} ${f.region?.name}');
      }
    });

    test('tek uygun hareket: daha kısa seans ve nedeni; hareket tekrarlanmaz', () {
      final short = [
        for (final r in BodyRegion.values)
          if (make(regions([r], 30), newcomer) case final m when m.session != null && mainOf(m).length == 1) m,
      ];
      expect(short, isNotEmpty);
      for (final m in short) {
        expect(m.session!.totalMinutes, lessThan(24));
        expect(m.notes.map((n) => n.kind), anyOf(contains(MakerNoteKind.short), contains(MakerNoteKind.enough)));
      }
    });

    test('iki bölgenin tek karşılığı aynı hareketse söylenir', () {
      final q = regions([BodyRegion.shoulders, BodyRegion.back], 20, gear: const {Equipment.none, Equipment.band});
      final m = make(q, newcomer);
      if (m.session != null) {
        expect(mainOf(m).map((e) => e.id).toSet().length, greaterThan(1));
      } else {
        expect(m.issues.single.kind, MakerIssueKind.sameMove);
        for (final f in m.issues.single.fixes) {
          expect(make(f.to, newcomer).issues.where((i) => i.kind == MakerIssueKind.sameMove), isEmpty);
        }
      }
    });

    test('yalnız arka omuz varsa seansta yazılır; sırt seçimi bunu yazmaz', () {
      final q = regions([BodyRegion.shoulders], 20, have: const {HomeSupport.towel});
      final m = make(q, returning);
      expect(mainOf(m).every(rearDeltsOnly), isTrue);
      expect(m.notes.map((n) => n.kind), contains(MakerNoteKind.rearDelts));
      expect(make(q.copyWith(regions: [BodyRegion.back]), returning).notes.map((n) => n.kind), isNot(contains(MakerNoteKind.rearDelts)));
    });

    test('ortak kurallar: süre, hareket sayısı, aile, tekrar, seçilmeyen bölge', () {
      const all = BodyRegion.values;
      for (final who in [newcomer, returning, regular]) {
        for (final minutes in MakeRequest.minuteOptions) {
          for (var i = 0; i < all.length; i++) {
            final picked = [all[i], all[(i + 3) % all.length], all[(i + 7) % all.length]].take(1 + i % 3).toList();
            // Başlangıçta Arka bacak'ın kuvvet hareketi yok; kişi kalçadan eğilme pratiğini kabul eder.
            final mk = maker(regions(picked, minutes, gear: everything, count: 2, have: HomeSupport.values.toSet(), partial: {BodyRegion.hamstrings}), who), m = mk.make();
            final why = '${picked.map((r) => r.name).join('+')} $minutes';
            expect(m.session, isNotNull, reason: why);
            final main = mainOf(m).toList();
            expect(m.session!.totalSeconds, lessThanOrEqualTo(minutes * 60 + ClinicalRules.durationGraceSeconds), reason: why);
            expect(main.length, lessThanOrEqualTo(ClinicalRules.maxMainExercises(minutes)), reason: why);
            expect(m.session!.block(BlockKind.warmup), isNotEmpty, reason: why);
            for (final r in picked) {
              expect(main.any((e) => mk.helped.contains(r) ? helpsRegion(e, r) : carriesRegion(e, r)), isTrue, reason: '$why eksik ${r.name}');
            }
            for (final e in main) {
              final rear = picked.contains(BodyRegion.shoulders) && rearDeltsOnly(e);
              expect(rear || regionsOf(e).intersection(picked.toSet()).isNotEmpty, isTrue, reason: '$why seçilmeyen ${e.id}');
              expect(SameMovement.isIn(e, main.where((x) => x != e).map((x) => x.id)), isFalse, reason: '$why tekrar ${e.id}');
              expect(main.where((x) => x != e && MoveSteps.clash(x, e)), isEmpty, reason: '$why basamak ${e.id}');
              expect(main.where((x) => x.family == e.family).length, lessThanOrEqualTo(2), reason: '$why aile ${e.family}');
            }
          }
        }
      }
    });

    test('aynı seçim hep aynı seans; istek kayıttan aynen döner', () {
      final q = regions([BodyRegion.chest, BodyRegion.triceps], 20, gear: dumbbell, count: 2, have: const {HomeSupport.lean});
      expect(doseOf(make(q, regular).session!), doseOf(make(q, regular).session!));
      final back = MakeRequest.fromJson(jsonDecode(jsonEncode(q.toJson())))!;
      expect(back.key, q.key);
      expect(doseOf(make(back, regular).session!), doseOf(make(q, regular).session!));
      expect(MakeRequest.fromJson(const {'mode': 'gone', 'min': 20}), isNull);
    });

    test('hareket değişince bölgeler ve süre korunur; yeni seans yalnız o yerde değişir', () {
      final q = regions([BodyRegion.chest, BodyRegion.back], 20, gear: everything, count: 2, have: HomeSupport.values.toSet());
      final mk = maker(q, regular), m = mk.make();
      for (final e in mainOf(m).toList()) {
        for (final o in mk.alternatives(m.session!, e.id)) {
          final n = mk.swap(m, e.id, o), main = mainOf(n).toList();
          expect(main.any((x) => regionsOf(x).contains(BodyRegion.chest)) && main.any((x) => regionsOf(x).contains(BodyRegion.back)), isTrue, reason: '${e.id} -> ${o.exercise.id}');
          expect(n.session!.totalSeconds, lessThanOrEqualTo(20 * 60 + ClinicalRules.durationGraceSeconds));
          expect(n.session!.items.length, m.session!.items.length);
          expect(n.roles.keys, containsAll(main.map((x) => x.id)));
        }
      }
    });

    test('temel hareket seanslar arasında değişmez, ek hareketler çeşitlenir', () {
      List<List<String>> four(BodyRegion r, MakerPerson Function(List<ExerciseLog>) who) {
        final q = regions([r], 30, gear: everything, count: 2, have: HomeSupport.values.toSet()), out = <List<String>>[];
        final log = <ExerciseLog>[];
        for (var k = 0; k < 4; k++) {
          final at = now.subtract(Duration(days: 16 - 4 * k));
          final m = SessionMaker(ex, q, who(log), at).make();
          out.add([for (final e in mainOf(m)) e.id]);
          log.addAll([for (final i in m.session!.block(BlockKind.main)) done(i.exercise.id, at, reps: i.plannedAmount, kg: isWeighted(i.exercise) ? 10 : null, source: PerfSource.self)]);
        }
        return out;
      }

      final back = four(BodyRegion.back, (log) => person(Experience.returning, active: 1, index: 12, log: log));
      expect({for (final s in back) s.first}, hasLength(1));
      expect({for (final s in back) (s.skip(1).toList()..sort()).join()}.length, greaterThan(1));
      // Ağırlığı izlenen hareket, ailesinin daha zoru yapıldıktan sonra da yerinde kalır.
      expect({for (final s in four(BodyRegion.hamstrings, (log) => person(Experience.regular, active: 3, index: 30, log: log))) s.first}, hasLength(1));
    });

    test('hedefinin tepesine çıkan kişi sıradaki basamağa geçer; önce değil', () {
      String chest(int days, int reps) {
        final log = [for (var k = days; k > 0; k--) done('knee_push_up', now.subtract(Duration(days: 3 * k)), reps: reps, source: PerfSource.self)];
        return mainOf(make(regions([BodyRegion.chest], 20), person(Experience.returning, active: 1, index: 12, log: log))).first.id;
      }

      expect(chest(2, 14), 'knee_push_up');
      expect(chest(6, 10), 'knee_push_up');
      expect(chest(6, 14), 'push_up');
    });
  });

  group('bölgesel kuvvet kararları (K-55)', () {
    const pair = {Equipment.none, Equipment.dumbbell}, seat = {Equipment.none, Equipment.chair, Equipment.dumbbell};
    const pushes = {'wall_push_up', 'incline_push_up', 'knee_push_up', 'push_up', 'decline_push_up'};
    MakerPerson middle() => person(Experience.regular, active: 3);
    List<String> ids(MadeSession m) => [for (final e in mainOf(m)) e.id];
    Set<MakerNoteKind> notes(MadeSession m) => {for (final n in m.notes) n.kind};

    test('1 · başlangıç, sandalye ve iki dambıl, göğüs + triceps: tek şınav basamağı ve kickback', () {
      final m = make(regions([BodyRegion.chest, BodyRegion.triceps], 20, gear: seat, count: 2), newcomer);
      expect(ids(m).where(pushes.contains), hasLength(1));
      expect(ids(m), contains('dumbbell_kickback'));
      expect(ids(m), hasLength(2));
      expect(notes(m), contains(MakerNoteKind.short));
    });

    test('2 · orta, sadece dambıl, göğüs: yerde pres; şınav ve süre dolgusu yok', () {
      final m = make(regions([BodyRegion.chest], 20, gear: pair, count: 2, use: GearUse.dumbbell), middle());
      expect(ids(m), ['dumbbell_floor_press']);
      expect(m.session!.totalMinutes, lessThan(16));
      expect(m.session!.block(BlockKind.main).single.sets, 3);
      expect(m.session!.block(BlockKind.main).single.restSeconds, 90);
    });

    test('3 · orta, iki dambıl, kollar: bir bükme, bir açma, sonra farklı tutuş', () {
      final m = make(regions([BodyRegion.biceps, BodyRegion.triceps], 20, gear: pair, count: 2, use: GearUse.dumbbell), middle());
      expect(ids(m).take(2), ['dumbbell_biceps_curl', 'dumbbell_lying_triceps_extension']);
      expect(ids(m), isNot(contains('concentration_curl')));
      expect(m.session!.block(BlockKind.main).map((i) => i.restSeconds).toSet(), {60});
    });

    test('4 · tek dambıl ve sandalye, kollar: yalnız tek dambıllı hareketler', () {
      for (final who in [newcomer, middle()]) {
        expect(ids(make(regions([BodyRegion.biceps, BodyRegion.triceps], 20, gear: seat, use: GearUse.dumbbell), who)), ['concentration_curl', 'dumbbell_kickback']);
      }
    });

    test('5 · aletsiz göğüs + triceps: katkı söylenir, kabul edilmeden seans kurulmaz', () {
      final q = regions([BodyRegion.chest, BodyRegion.triceps], 20), m = make(q, newcomer);
      expect(m.session, isNull);
      final part = m.issues.single.of([MakerFixKind.partial]).single;
      expect(pushes, contains(part.move!.id));
      final ok = make(part.to, newcomer);
      expect(ids(ok), hasLength(1));
      final note = ok.notes.firstWhere((n) => n.kind == MakerNoteKind.partial);
      expect((note.region, note.moves.single.id), (BodyRegion.triceps, ids(ok).single));
      // Doğrudan hareket varken kabul edilmiş katkı yok sayılır.
      expect(ids(make(part.to.copyWith(equipment: seat, dumbbells: 2), newcomer)), contains('dumbbell_kickback'));
    });

    test('6 · sırt + omuz için yalnız Y-T-W: iki hedef dolu denmez, kısa ortak seçenek sunulur', () {
      final m = make(regions([BodyRegion.back, BodyRegion.shoulders], 20), returning);
      expect(m.issues.single.kind, MakerIssueKind.sameMove);
      final ok = make(m.issues.single.of([MakerFixKind.partial]).single.to, returning);
      expect(ids(ok), ['ytw_raise']);
      expect(ok.notes.where((n) => n.kind == MakerNoteKind.partial).single.region, BodyRegion.shoulders);
    });

    test('tek araç tercihi: ana bölümde, değiştirmede ve kolaylaştırmada başka araç yok; bölge kaybolmaz', () {
      for (final (use, tool) in [(GearUse.dumbbell, Equipment.dumbbell), (GearUse.barbell, Equipment.barbell), (GearUse.band, Equipment.band), (GearUse.bodyweight, null)]) {
        bool right(Exercise e) => tool == null ? !e.equipment.any(const {Equipment.dumbbell, Equipment.barbell, Equipment.band}.contains) && !towelMoves.contains(e.id) : e.equipment.contains(tool);
        for (final who in [newcomer, middle(), regular]) {
          for (final q in [
            for (final r in BodyRegion.values) regions([r], 30, gear: everything, count: 2, have: HomeSupport.values.toSet(), use: use),
            MakeRequest(mode: MakerMode.full, minutes: 30, equipment: everything, dumbbells: 2, supports: HomeSupport.values.toSet(), use: use),
          ]) {
            final back = MakeRequest.fromJson(jsonDecode(jsonEncode(q.toJson())))!;
            expect(back.key, q.key);
            final mk = maker(back, who), m = mk.make();
            if (m.session == null) {
              expect(m.issues, isNotEmpty);
              continue;
            }
            for (final e in mainOf(m).toList()) {
              expect(right(e), isTrue, reason: '${q.key} ${e.id}');
              expect(mk.easierOf(e) == null || right(mk.easierOf(e)!), isTrue, reason: '${q.key} ${e.id}');
              for (final o in mk.alternatives(m.session!, e.id)) {
                expect(right(o.exercise), isTrue, reason: '${q.key} ${e.id} -> ${o.exercise.id}');
                if (q.regions.isNotEmpty) expect(mainOf(mk.swap(m, e.id, o)).any((x) => servesRegion(x, q.regions.single)), isTrue);
              }
            }
          }
        }
      }
    });

    test('sadece dambılla başlangıçta göğüs: şınava kendiliğinden dönülmez, Otomatik önerilir', () {
      final m = make(regions([BodyRegion.chest], 20, gear: pair, count: 2, use: GearUse.dumbbell), newcomer);
      expect((m.session, m.issues.single.reason), (null, MakerReason.tool));
      expect(ids(make(m.issues.single.of([MakerFixKind.auto]).single.to, newcomer)).every(pushes.contains), isTrue);
    });

    test('özel: vücut ağırlığı ve havlu ayrı izin ister', () {
      final q = regions([BodyRegion.back], 30, gear: pair, count: 2, have: const {HomeSupport.towel, HomeSupport.lean}, use: GearUse.custom);
      expect(mainOf(make(q, newcomer)).every((e) => e.equipment.contains(Equipment.dumbbell)), isTrue);
      final free = maker(q.copyWith(plain: true), newcomer), towel = maker(q.copyWith(towel: true), newcomer);
      expect(free.poolOf(BodyRegion.back).where((e) => towelMoves.contains(e.id)), isEmpty);
      expect(free.poolOf(BodyRegion.back).map((e) => e.id), contains('prone_elbow_row'));
      expect(towel.poolOf(BodyRegion.back).map((e) => e.id), containsAll(const {'seated_towel_row', 'towel_pull_apart'}));
      expect(maker(q.copyWith(towel: true, supports: const {HomeSupport.lean}), newcomer).poolOf(BodyRegion.back).where((e) => towelMoves.contains(e.id)), isEmpty);
    });

    test('arka bacak: yalnız eğilme çalışması kaldıysa kas geliştirme diye sunulmaz', () {
      final m = make(regions([BodyRegion.hamstrings], 20, gear: everything, count: 2), newcomer);
      expect(m.session, isNull);
      final ok = make(m.issues.single.of([MakerFixKind.partial]).single.to, newcomer);
      expect(ids(ok), ['pick_up_hinge']);
      expect(notes(ok), contains(MakerNoteKind.partial));
    });

    test('biceps + triceps: üçüncü hareket önceki seansta az çalışılan tarafa gelir', () {
      final q = regions([BodyRegion.biceps, BodyRegion.triceps], 15, gear: pair, count: 2, use: GearUse.dumbbell);
      BodyRegion third(List<ExerciseLog> log) => regionsOf(mainOf(make(q, person(Experience.regular, active: 3, log: log))).elementAt(2)).single;
      final day = now.subtract(const Duration(days: 9));
      expect(third([done('dumbbell_biceps_curl', day, sets: 2, kg: 8), done('hammer_curl', day, sets: 2, kg: 8), done('dumbbell_kickback', day, sets: 2, kg: 4)]), BodyRegion.triceps);
      expect(third([done('dumbbell_biceps_curl', day, sets: 2, kg: 8), done('dumbbell_lying_triceps_extension', day, sets: 2, kg: 8), done('dumbbell_kickback', day, sets: 2, kg: 4)]), BodyRegion.biceps);
    });

    test('son yedi günde yeterince çalışılan bölgede temel hareket kalır, ek hareket gelmez', () {
      final q = regions([BodyRegion.chest], 20, gear: pair, count: 2);
      expect(ids(make(q, middle())), hasLength(2));
      final busy = person(Experience.regular, active: 3, log: [for (var d = 1; d <= 3; d++) done('push_up', now.subtract(Duration(days: d)), sets: 6)]);
      final m = make(q, busy);
      expect(ids(m), hasLength(1));
      expect(m.session!.block(BlockKind.main).single.sets, 2);
      expect(notes(m), contains(MakerNoteKind.week));
    });

    test('kaydedilen seans seçimini taşır; açılınca değiştirme aynı araçta kalır', () {
      final q = regions([BodyRegion.biceps, BodyRegion.triceps], 20, gear: seat, count: 2, use: GearUse.dumbbell);
      final saved = CustomSession.built(make(q, middle()).session!, id: 'c', name: 'Kollar', at: now, rules: q);
      final back = CustomSession.fromJson(jsonDecode(jsonEncode(saved.toJson())))!;
      expect(back.rules!.key, q.key);
      final s = back.build((id) => ex[id]), mk = maker(back.rules!, middle());
      for (final i in s.block(BlockKind.main)) {
        for (final o in mk.alternatives(s, i.exercise.id)) {
          expect(o.exercise.equipment, contains(Equipment.dumbbell), reason: o.exercise.id);
        }
      }
      expect(CustomSession.fromJson(jsonDecode(jsonEncode(CustomSession.built(s, id: 'c', name: 'x', at: now).toJson())))!.rules, isNull);
    });

    test('tüm vücut: seçilen araçla dengelenmiyorsa söylenir, izinsiz araç eklenmez', () {
      MadeSession full(GearUse u, MakerPerson who) => make(MakeRequest(mode: MakerMode.full, minutes: 20, equipment: everything, dumbbells: 2, supports: const {HomeSupport.lean}, use: u), who);
      final band = full(GearUse.band, regular);
      expect((band.session, band.issues.single.kind), (null, MakerIssueKind.halfBody));
      expect(band.issues.single.of([MakerFixKind.auto]), isNotEmpty);
      final db = full(GearUse.dumbbell, newcomer);
      expect(db.notes.where((n) => n.kind == MakerNoteKind.missing).single.missing, BodyPart.push);
      expect(full(GearUse.auto, newcomer).notes, isEmpty);
    });
  });

  group('son çalışmalar', () {
    test('iki takvim gününün setleri tarihleriyle; atlanan ve tekrarı bilinmeyen set sayılmaz', () {
      final log = [
        done('push_up', DateTime(2026, 12, 27, 23, 50), sets: 3),
        done('push_up', DateTime(2026, 12, 28, 8), sets: 2),
        done('push_up', DateTime(2026, 12, 25, 12), sets: 5),
        done('push_up', DateTime(2026, 12, 28, 9), skipped: true),
        done('push_up', DateTime(2026, 12, 28, 10), source: PerfSource.unverified),
      ];
      final chest = recentRegionWork(log, ex, now).where((w) => w.region == BodyRegion.chest).toList();
      expect([for (final w in chest) (w.at.day, w.sets)], [(28, 2), (27, 3)]);
    });

    test('ara verilen bölge yalnız seçilebilirler arasından ve kayıt varsa önerilir', () {
      expect(longestIdleRegion(const [], ex, now, BodyRegion.values), isNull);
      final log = [done('push_up', DateTime(2026, 12, 10)), done('glute_bridge', DateTime(2026, 12, 20))];
      expect(longestIdleRegion(log, ex, now, BodyRegion.values)?.region, BodyRegion.chest);
      expect(longestIdleRegion(log, ex, now, const [BodyRegion.glutes])?.region, BodyRegion.glutes);
      expect(longestIdleRegion([done('push_up', DateTime(2026, 12, 27))], ex, now, BodyRegion.values), isNull);
    });
  });

  group('tüm vücut', () {
    test('bacak, itiş ve çekiş; eksik yön ve çözümü yazılır', () {
      const q = MakeRequest(mode: MakerMode.full, minutes: 20, equipment: everything, dumbbells: 2, supports: {HomeSupport.lean, HomeSupport.anchor, HomeSupport.towel});
      final patterns = mainOf(make(q, regular)).map((e) => e.pattern).toSet();
      expect(patterns.intersection({MovementPattern.squat, MovementPattern.lunge}), isNotEmpty);
      expect(patterns.intersection({MovementPattern.pushH, MovementPattern.pushV}), isNotEmpty);
      expect(patterns, contains(MovementPattern.pullH));

      final bare = make(const MakeRequest(mode: MakerMode.full, minutes: 20), newcomer);
      final missing = bare.notes.where((n) => n.kind == MakerNoteKind.missing).single;
      expect(missing.missing, BodyPart.pull);
      expect(missing.fixes, isNotEmpty);
      for (final f in missing.fixes) {
        expect(make(f.to, newcomer).notes.where((n) => n.missing == BodyPart.pull), isEmpty);
      }
    });

    test('yalnız bacak kalırsa tüm vücut diye sunulmaz', () {
      final noUpper = ExercisePrefs(excluded: {
        for (final e in ex.values)
          if (const {MovementPattern.pushH, MovementPattern.pushV, MovementPattern.pullH}.contains(e.pattern)) e.id,
      });
      final m = make(const MakeRequest(mode: MakerMode.full, minutes: 20, equipment: everything), person(Experience.regular, active: 3, index: 30, choices: noUpper));
      expect(m.session, isNull);
      expect(m.issues.single.kind, MakerIssueKind.halfBody);
    });
  });

  group('kondisyon', () {
    test('ana bölüm yalnız kondisyon; zıplamasız seçilince değiştirme ve kolaylaştırma da zıplamaz', () {
      for (final who in [returning, regular]) {
        for (final tempo in Tempo.values) {
          final q = MakeRequest(mode: MakerMode.cardio, minutes: 20, tempo: tempo, noJump: true);
          final mk = maker(q, who), m = mk.make();
          for (final e in mainOf(m)) {
            expect(e.pattern, MovementPattern.cardio, reason: e.id);
            expect(e.highImpact, isFalse, reason: e.id);
            expect(mk.easierOf(e)?.highImpact ?? false, isFalse, reason: e.id);
            for (final pain in const [false, true]) {
              for (final o in mk.alternatives(m.session!, e.id, afterDiscomfort: pain)) {
                expect(o.exercise.highImpact, isFalse, reason: '${e.id} -> ${o.exercise.id}');
                expect(o.exercise.pattern, MovementPattern.cardio, reason: o.exercise.id);
              }
            }
          }
        }
      }
    });

    test('tempo çalışma ve dinlenmeyi belirler; zıplama serbestken peş peşe gelmez', () {
      for (final tempo in Tempo.values) {
        final m = make(MakeRequest(mode: MakerMode.cardio, minutes: 20, tempo: tempo), regular);
        final (work, rest) = ClinicalRules.interval(tempo.index);
        for (final i in m.session!.block(BlockKind.main)) {
          expect(i.restSeconds, rest, reason: i.exercise.id);
          if (i.dosage.type == DosageType.time) expect(i.dosage.amount, work, reason: i.exercise.id);
        }
      }
    });
  });

  group('esneme ve mobilite', () {
    test('kuvvetin tekrar, ağırlık ve ilerleme kuralı taşınmaz; dozlar karttaki gibi', () {
      final log = [
        for (var d = 40; d > 0; d -= 4)
          for (final e in ex.values.where((e) => const {MovementPattern.mobility, MovementPattern.flexibility}.contains(e.pattern))) done(e.id, now.subtract(Duration(days: d)), sets: 1, reps: e.dosage.amount),
      ];
      for (final area in StretchArea.values) {
        final q = MakeRequest(mode: MakerMode.mobility, minutes: 10, area: area, equipment: const {Equipment.none, Equipment.chair});
        final m = make(q, person(Experience.regular, active: 3, index: 30, log: log));
        for (final i in m.session!.items) {
          expect(const {MovementPattern.mobility, MovementPattern.flexibility}, contains(i.exercise.pattern), reason: i.exercise.id);
          expect((i.dosage.amount, i.dosage.perSide, i.dosage.style), (i.exercise.dosage.amount, i.exercise.dosage.perSide, RepStyle.normal), reason: i.exercise.id);
        }
      }
    });

    test('süre seçenekleri kart dozuna göre gerçekten dolanlardır', () {
      for (final area in StretchArea.values) {
        for (final gear in const [none, {Equipment.none, Equipment.chair}]) {
          final q = MakeRequest(mode: MakerMode.mobility, minutes: 10, area: area, equipment: gear);
          final choices = maker(q, newcomer).minuteChoices;
          expect(choices, isNotEmpty);
          for (final m in choices) {
            final s = make(q.copyWith(minutes: m), newcomer).session!;
            expect(s.totalSeconds, lessThanOrEqualTo(m * 60 + ClinicalRules.durationGraceSeconds), reason: '${area.name} $m');
          }
        }
      }
    });
  });

  test('karın, gövdenin hareketleriyle kurulur', () {
    for (final e in mainOf(make(regions([BodyRegion.abs], 20), newcomer))) {
      expect(coreFamilyPatterns, contains(e.pattern), reason: e.id);
    }
  });
}
