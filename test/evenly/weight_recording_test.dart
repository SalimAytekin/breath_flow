import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_logs.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/home_weights.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/progression.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/domain/strength.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart' show buildFor;
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/home_weights_form.dart';
import 'package:breathe_flow/features/body/ui/dumbbell_sheet.dart';
import 'package:breathe_flow/features/body/ui/load_ask_view.dart';
import 'package:breathe_flow/features/body/ui/load_sheet.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/set_entry.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// Ağırlık ve performans kaydı: aynı ev dambılları üç akışta da geçerlidir, kamera
/// sayamadıysa hedef yapılmış sayılmaz, "zor geldi" önce ağırlığı azaltır.
final _at = DateTime(2026, 12, 20, 18);
const _self = PerfSource.self, _camera = PerfSource.camera, _unknown = PerfSource.unverified;

Exercise _ex(String id) => uxContent.exercise(id)!;

BuiltItem _it(String id, {int sets = 3, int? amount}) {
  final e = _ex(id);
  return BuiltItem(exercise: e, block: BlockKind.main, sets: sets, dosage: amount == null ? e.dosage : e.dosage.withAmount(amount), restSeconds: 40);
}

SessionPlayerController _player(List<BuiltItem> items) => SessionPlayerController(items: items, library: uxContent.exercises);

ExerciseLog _log(String id, List<SetResult> sets, {DateTime? at, int target = 12, bool discomfort = false}) => ExerciseLog(
  exerciseId: id,
  family: _ex(id).family,
  at: at ?? _at,
  index: 0,
  setsPlanned: sets.length,
  setsDone: sets.length,
  target: target,
  done: ExerciseLog.averageOf(sets),
  loadKg: mainLoad(sets),
  sets: sets,
  effort: ItemEffort.easy,
  discomfort: discomfort,
);

SetRace? _race(ExerciseLog l, [int? dumbbells]) =>
    SetRace.of([l], l.exerciseId, style: RepStyle.normal, timed: false, loaded: true, dumbbells: dumbbells);

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({
    for (final id in ['safety', 'camera']) EvIntro.key(id): true,
  }));

  group('kayıt', () {
    test('kaynak ve dambıl sayısı yazılır, geri okunur; eski kayıtta uydurulmaz', () {
      for (final sets in const [
        [SetResult(12, kg: 10, dumbbells: 2, source: _camera), SetResult(9, kg: 10, dumbbells: 2, source: PerfSource.corrected)],
        [SetResult(12, kg: 10, dumbbells: 1, source: _self), SetResult(0, kg: 12, dumbbells: 2, source: _unknown)],
        [SetResult(30, kg: 10), SetResult(30, kg: 10, dumbbells: 1, source: PerfSource.tempo)],
      ]) {
        expect(ExerciseLog.fromJson(_log('dumbbell_biceps_curl', sets).toJson())!.sets, sets);
      }
      final old = ExerciseLog.fromJson({'ex': 'dumbbell_row', 'at': _at.toIso8601String(), 'i': 0, 'sp': 2, 'sd': 2, 't': 12, 'd': 12, 'kg': 10, 'r': [12, 12]})!;
      expect(old.sets, everyElement(const SetResult(12, kg: 10)));
      expect(old.toJson().keys, isNot(anyOf(contains('rs'), contains('db'), contains('dbs'))));
    });

    test('doğrulanmamış set ortalamaya, rekora ve ilerlemeye girmez', () {
      final l = _log('dumbbell_biceps_curl', const [SetResult(12, kg: 10, source: _self), SetResult(0, kg: 10, source: _unknown)]);
      expect(l.done, 12);
      expect(l.fullyDone, isFalse);
      expect(l.completion, 1, reason: 'seti yaptı; tekrarı bilinmiyor diye haftası hafifletilmez');
      final race = _race(l)!;
      expect(race.best.amount, 12);
      expect(race.win(const SetResult(0, kg: 14, source: _unknown)), isNull);
      expect(sessionWins([_log('dumbbell_biceps_curl', const [SetResult(0, kg: 14, source: _unknown)], at: _at.add(const Duration(days: 2)))], [l], uxContent.exercises), isEmpty);

      // Hedefi rahatça geçen iki kayıt ilerletir; aynı kayıt doğrulanmamışsa ilerletmez.
      FamilyState state(PerfSource s) => familyState(_ex('dumbbell_biceps_curl').family!, [
        for (var i = 0; i < 4; i++) _log('dumbbell_biceps_curl', [for (var k = 0; k < 3; k++) SetResult(s == _unknown ? 0 : 15, kg: 10, source: s)], at: _at.add(Duration(days: i * 2))),
      ], uxContent.exercises, (e, style, reach) => (8, 12));
      final yes = state(_self), no = state(_unknown);
      expect(yes.lastLoad, 10);
      expect(no.lastLoad, isNull, reason: 'motor bu kaydı görmez');
    });

    test('tek dambılla yapılan iki dambılla yapılanla yarışmaz; bilinmeyen yarışır', () {
      final one = _log('dumbbell_biceps_curl', const [SetResult(12, kg: 16, dumbbells: 1, source: _self)]);
      expect(_race(one, 2), isNull);
      expect(_race(one, 1)!.best.kg, 16);
      final old = _log('dumbbell_biceps_curl', const [SetResult(12, kg: 8)]);
      expect(_race(old, 2)!.best.kg, 8);
    });

    test('tek dambıllı hareketler anlatımıyla aynı', () {
      final one = {for (final e in uxContent.exerciseList) if (usesDumbbells(e) && e.dumbbells == 1) e.id};
      expect(one, {
        'goblet_squat', 'goblet_box_squat', 'dumbbell_row', 'dumbbell_sumo_squat', 'dumbbell_glute_bridge', 'dumbbell_single_leg_rdl',
        'dumbbell_suitcase_carry', 'dumbbell_calf_raise', 'concentration_curl', 'dumbbell_kickback',
      });
      for (final e in uxContent.exerciseList.where((e) => usesDumbbells(e) && e.dumbbells == 2)) {
        expect(e.steps.of('en').join(' ').toLowerCase(), matches(RegExp(r'dumbbells|two|each hand')), reason: e.id);
      }
    });
  });

  group('kamera', () {
    test('hiç saymadıysa hedef yapılmış sayılmaz; kişi doğrulayınca elle girilmiş olur', () {
      final c = _player([_it('squat')])..setCameraMode(true);
      c
        ..skip()
        ..skip();
      expect(c.results[0]!.single, const SetResult(0, source: _unknown));
      expect(c.win, isNull);
      c.editLastSet(amount: 10);
      expect(c.results[0]!.single, const SetResult(10, source: _self));
    });

    test('saydıysa kaynağı kameradır, değiştirilirse düzeltme olur', () {
      final c = _player([_it('squat')])..setCameraMode(true);
      c
        ..skip()
        ..setCameraReps(7)
        ..skip();
      expect(c.results[0]!.single, const SetResult(7, source: _camera));
      c.editLastSet(amount: 9);
      expect(c.results[0]!.single, const SetResult(9, source: PerfSource.corrected));
    });

    test('sayamayıp tempoya düştüğü set doğrulanmamış kalır, sonraki tempolu set elle bitirilmiştir', () {
      final c = _player([_it('squat')])..setCameraMode(true);
      c.skip();
      for (var i = 0; i < 20; i++) {
        c.tick();
      }
      c
        ..continueByTempo()
        ..skip();
      expect(c.results[0]!.single.verified, isFalse);
      c
        ..skip()
        ..skip();
      expect(c.results[0]!.last, SetResult(c.dosage.amount, source: _self));
    });

    test('iki taraflıda bir taraf hiç sayılmadıysa set doğrulanmamıştır', () {
      final c = _player([_it('split_squat')])..setCameraMode(true);
      c
        ..skip()
        ..skip() // ilk taraf: sayılmadı
        ..skip()
        ..setCameraReps(c.target);
      expect(c.results[0]!.single.verified, isFalse);
    });
  });

  group('ağırlık', () {
    test('sıra: seansta seçilen, önizlemede seçilen, planın önerisi, geçen seferki', () {
      final e = _ex('dumbbell_biceps_curl');
      final last = _log(e.id, const [SetResult(12, kg: 8, dumbbells: 2, source: _self)]);
      expect(workingLoad(e).first, isTrue);
      expect(workingLoad(e).kg, isNull);
      expect(workingLoad(e, last: last).kg, 8);
      expect(workingLoad(e, last: last, suggested: 10).kg, 10);
      final plan = PlannedLoad(9, dumbbells: 1, at: _at.add(const Duration(hours: 1)));
      expect(workingLoad(e, last: last, suggested: 10, planned: plan).kg, 9);
      expect(workingLoad(e, last: last, suggested: 10, planned: plan).dumbbells, 1);
      final later = _log(e.id, const [SetResult(12, kg: 12, source: _self)], at: _at.add(const Duration(days: 2)));
      expect(workingLoad(e, last: later, planned: plan).kg, 12, reason: 'hareket yapılınca plan biter');
      final unknown = _log(e.id, const [SetResult(0, kg: 12, source: _unknown)]);
      expect(workingLoad(e, last: unknown, suggested: 8).kg, 12, reason: 'kişi en son 12 kaldırdı');
    });

    test('dambıl sayısı: hareketin kendisi; evde tek dambıl varsa bir', () {
      expect(workingLoad(_ex('dumbbell_biceps_curl')).dumbbells, 2);
      expect(workingLoad(_ex('dumbbell_biceps_curl'), owned: 1).dumbbells, 1);
      expect(workingLoad(_ex('goblet_squat'), owned: 2).dumbbells, 1);
      expect(workingLoad(_ex('barbell_row')).dumbbells, isNull);
    });

    test('ayarlanabilir dambıl kiloları aralıktan kurulur', () {
      expect(const DumbbellRange(2.5, 10, 2.5).loads, [2.5, 5, 7.5, 10]);
      expect(const DumbbellRange(2, 11, 4).valid, isFalse);
      expect(const DumbbellRange(5, 24, 5).loads.last, 24);
      expect(DumbbellRange.fromJson(const [10, 5, 1]), isNull);
    });

    test('profil: tür, aralık ve seçilen ağırlık yedekte gider gelir; silinince gider', () async {
      final p = BodyProfile();
      await p.setDumbbellKind(count: 1, range: const DumbbellRange(2.5, 20, 2.5));
      await p.setDumbbells(const DumbbellRange(2.5, 20, 2.5).loads);
      await p.planLoad('dumbbell_row', 12.5, dumbbells: 1);
      final q = BodyProfile();
      await q.applyBackup(p.toBackup());
      expect(q.dumbbellCount, 1);
      expect(q.dumbbellRange, p.dumbbellRange);
      expect(q.dumbbells, p.dumbbells);
      expect(q.plannedLoads['dumbbell_row']!.kg, 12.5);
      await q.clearAll();
      expect(q.dumbbellCount, isNull);
      expect(q.plannedLoads, isEmpty);
    });

    test('dinlenmede seçilen sonraki set ağırlığı, biten setin düzeltmesiyle değişmez', () {
      final c = _player([_it('dumbbell_biceps_curl')])..setLoad(10);
      c
        ..skip()
        ..skip()
        ..setLoad(12);
      expect(c.results[0]!.single.kg, 10, reason: 'biten set değişmez');
      c.editLastSet(kg: 9);
      expect(c.load, 12);
      expect(c.results[0]!.single.kg, 9);
      c
        ..skip()
        ..skip();
      expect(c.results[0]!.last.kg, 12);
      c.editLastSet(kg: 11);
      expect(c.load, 11, reason: 'ayrıca seçilmediyse taşınır');
    });
  });

  group('zor geldi', () {
    test('hafif ağırlık: evdeki bir önceki dambıl, halterde bir adım; bilinmiyorsa kişi seçer', () {
      final c = _player([_it('dumbbell_biceps_curl')])..setLoad(10);
      expect(c.lighterOption, isNull);
      expect(c.picksLighter, isTrue);
      c.ownedLoads = const [6, 8, 10, 12];
      expect(c.lighterOption, 8);
      expect(c.picksLighter, isFalse);
      c.setLoad(6);
      expect(c.lighterOption, isNull);
      expect(c.picksLighter, isFalse, reason: 'evde daha hafifi yok');
      final b = _player([_it('barbell_row')])..setLoad(40);
      expect(b.lighterOption, 37.5);
    });

    test('hafif ağırlık çalışırken seti baştan başlatır, dinlenirken yalnız ağırlığı değiştirir', () {
      final c = _player([_it('dumbbell_biceps_curl')])
        ..setLoad(10)
        ..skip()
        ..useLighter(8);
      expect(c.phase, PlayerPhase.rest);
      expect(c.remaining, SessionPlayerController.loadReadySeconds);
      expect(c.results, isEmpty);
      c
        ..skip()
        ..skip();
      expect(c.results[0]!.single.kg, 8);
      final left = c.remaining;
      c.useLighter(6);
      expect(c.remaining, left);
      expect(c.load, 6);
      expect(c.results[0]!.single.kg, 8);
    });

    test('tekrar azaltma süren seti kesmez; kayıt asıl hedefe göre yazılır, ilerleme sayılmaz', () {
      final c = _player([_it('dumbbell_biceps_curl', sets: 2, amount: 12)])
        ..setLoad(10)
        ..skip()
        ..useFewer();
      expect(c.phase, PlayerPhase.work);
      expect(c.dosage.amount, 10);
      c
        ..skip()
        ..skip()
        ..skip();
      final l = logsFromPlayer(c, index: 0, at: _at).single;
      expect(l.sets.map((s) => s.amount), [10, 10]);
      expect(l.target, 12);
      expect(l.fullyDone, isFalse);
      final p = ResumePoint(key: 'k', title: const LText({'tr': 'a'}), items: c.items, itemIndex: 0, seconds: 1, workSeconds: 1, completedItems: 0, savedAt: _at);
      expect(ResumePoint.fromJson(p.toJson(), uxContent.exercises)!.items.single.plannedAmount, 12);
    });

    test('süreli taşımada süre kısalır; geçildiyse set biter', () {
      final c = _player([_it('farmer_carry_march', amount: 30)])..skip();
      for (var i = 0; i < 22; i++) {
        c.tick();
      }
      expect(c.fewerOption, 20);
      c.useFewer();
      expect(c.phase, PlayerPhase.rest);
      expect(c.results[0]!.single.amount, 20);
    });
  });

  group('ekran', () {
    late BodyProfile profile;
    late BodyProgress progress;
    setUp(() {
      ResumeStore.instance.debugReset();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (c) async => c.method == 'getVoices' ? <Object>[] : 1,
      );
      profile = BodyProfile()
        ..goals = [Goal.buildMuscle]
        ..equipment = {Equipment.dumbbell};
      progress = BodyProgress(persist: false);
    });

    Future<void> open(WidgetTester t, Widget w, {Size size = const Size(412, 915), Locale locale = const Locale('tr', 'TR'), double text = 1}) async {
      t.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpUx(t, w, access: EvenlyAccess(premium: true), profile: profile, progress: progress, size: size, locale: locale);
      await t.pump(const Duration(milliseconds: 50));
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
      await t.pump();
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    }

    // Kapanan ekran profili de kapatır: sonraki açılış kaydedilmiş hâliyle başlar.
    Future<void> reopen(WidgetTester t) async {
      final saved = profile.toBackup();
      await close(t);
      profile = BodyProfile();
      await profile.applyBackup(saved);
      progress = BodyProgress(persist: false);
    }

    BuiltSession session(List<BuiltItem> items) => BuiltSession(title: const LText({'tr': 'Kendi seansım', 'en': 'Mine', 'de': 'Meins', 'es': 'Mía'}), items: items);
    SessionPlayerController player(WidgetTester t) => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;

    testWidgets('hazır programda ev dambılları sorulur; önizlemede seçilen ağırlık kendi seansında da geçerlidir', (t) async {
      final p = uxContent.program('dumbbell_strength')!;
      await open(t, SessionPreviewScreen(program: p, sessionIndex: 0));
      expect(find.byType(HomeWeightsCard), findsOneWidget);
      expect(find.text('ev.home.title'.tr()), findsOneWidget);
      final chips = find.byType(PlannedLoadChip);
      expect(chips, findsWidgets);
      final e = t.widget<PlannedLoadChip>(chips.first).exercise;
      await tap(t, chips.first);
      expect(find.text('ev.start.guide'.tr()), findsOneWidget, reason: 'ilk kez yapılan harekette tek cümle');
      await t.enterText(find.byType(TextField), '12,5');
      await t.pump();
      await tap(t, find.text('ev.common.save'.tr()));
      expect(find.descendant(of: chips.first, matching: find.byWidgetPredicate((w) => w is KgText && w.kg == 12.5)), findsOneWidget);
      expect(profile.plannedLoads[e.id]!.kg, 12.5);
      await reopen(t);

      await open(t, CustomSessionScreen(firstExerciseId: e.id));
      expect(find.descendant(of: find.byType(PlannedLoadChip), matching: find.text('12,5 kg')), findsOneWidget);
      await reopen(t);
      await open(t, SessionPlayerScreen(session: session([_it(e.id)])));
      expect(player(t).load, 12.5);
      await close(t);
    });

    testWidgets('ağırlıklı programda hedef ve ağırlık kişinin kendi kaydından gelir; elle seçilen önceliklidir', (t) async {
      final p = uxContent.program('dumbbell_strength')!;
      const id = 'dumbbell_floor_press';
      Future<void> fill() => progress.recordExerciseLogs([
        for (var w = 0; w < 7; w++)
          _log(id, [for (var i = 0; i < 3; i++) SetResult(10 + w, kg: 10, dumbbells: 2, source: _camera)],
              at: DateTime.now().subtract(Duration(days: (7 - w) * 7)), target: 10 + w).copyWith(effort: ItemEffort.right),
      ]);
      await profile.setDumbbells(const [8, 10, 12]);
      await fill();
      await open(t, SessionPreviewScreen(program: p, sessionIndex: 0));
      Finder chip(double kg) => find.descendant(
        of: find.byWidgetPredicate((w) => w is PlannedLoadChip && w.exercise.id == id),
        matching: find.byWidgetPredicate((w) => w is KgText && w.kg == kg),
      );
      expect(chip(12), findsOneWidget);
      final built = buildFor(t.element(find.byType(SessionPreviewScreen)), p, 0);
      expect(built.items.firstWhere((x) => x.exercise.id == id).dosage.amount, 8);
      await reopen(t);
      await fill();
      final one = BuiltSession(programId: p.id, sessionIndex: 0, title: p.name, items: [built.items.firstWhere((x) => x.exercise.id == id)]);
      await open(t, SessionPlayerScreen(session: one));
      expect(player(t).load, 12);
      expect(find.text('ev.load.tryKg'.tr(args: ['12 kg'])), findsOneWidget);
      await reopen(t);
      await fill();
      await profile.planLoad(id, 10, dumbbells: 2);
      await open(t, SessionPreviewScreen(program: p, sessionIndex: 0));
      expect(chip(10), findsOneWidget);
      expect(buildFor(t.element(find.byType(SessionPreviewScreen)), p, 0).items.firstWhere((x) => x.exercise.id == id).dosage.amount, 16);
      await close(t);
    });

    testWidgets('kendi seansında öneri yalnız söylenir: ağırlık, set ve tekrar kişinin yazdığı gibi kalır', (t) async {
      const id = 'dumbbell_floor_press';
      Future<void> fill(int weeks) => progress.recordExerciseLogs([
        for (var w = 0; w < weeks; w++)
          _log(id, [for (var i = 0; i < 3; i++) SetResult(17 - weeks + w, kg: 10, dumbbells: 2, source: _self)],
              at: DateTime.now().subtract(Duration(days: (weeks - w) * 7)), target: 17 - weeks + w).copyWith(effort: ItemEffort.right),
      ]);
      await profile.setDumbbells(const [8, 10, 12]);
      await fill(4); // 13, 14, 15, 16 tekrar: sıradaki ağırlık
      await open(t, CustomSessionScreen(firstExerciseId: id));
      expect(find.descendant(of: find.byType(PlannedLoadChip), matching: find.text('10 kg')), findsOneWidget);
      expect(find.text('ev.load.tipKg'.tr(args: ['12 kg'])), findsOneWidget);
      expect(find.text('${_ex(id).dosage.amount}'), findsOneWidget, reason: 'tekrar kişinin');
      await reopen(t);
      await fill(4);
      await open(t, SessionPlayerScreen(session: session([_it(id)])));
      expect(player(t).load, 10);
      expect(player(t).item.dosage.amount, _ex(id).dosage.amount);
      expect(find.text('ev.load.tipKg'.tr(args: ['12 kg'])), findsOneWidget);
      await close(t);
      await reopen(t);
      await fill(1); // tek çalışma, 16 tekrar: aynı ağırlıkta bir tekrar fazlası
      await open(t, SessionPlayerScreen(session: session([_it(id)])));
      expect((player(t).load, player(t).item.dosage.amount), (10, _ex(id).dosage.amount));
      expect(find.text('ev.load.tipReps'.tr(args: ['16'])), findsOneWidget);
      expect(find.text('ev.load.tipKg'.tr(args: ['12 kg'])), findsNothing);
      await close(t);
    });

    testWidgets('soru çarpıyla kapanır, bir daha gelmez; ağırlık seçilmeden de başlanır', (t) async {
      final p = uxContent.program('dumbbell_strength')!;
      await open(t, SessionPreviewScreen(program: p, sessionIndex: 0));
      await tap(t, find.byTooltip('ev.common.close'.tr()));
      expect(profile.dumbbells, isEmpty);
      expect(find.text('ev.home.title'.tr()), findsNothing);
      expect(find.text('ev.load.add'.tr()), findsWidgets);
      await close(t);
    });

    testWidgets('ayarlanabilir çift dambıl kaydedilir; ağırlık düğmeleri evdekiler arasında gezer', (t) async {
      late BuildContext at;
      await open(t, Scaffold(body: Builder(builder: (c) { at = c; return const SizedBox(); })));
      final done = showDumbbellSheet(at, lang: 'tr').then((v) => profile.setDumbbells(v!));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(HomeDumbbellForm), findsOneWidget);
      await tap(t, find.text('ev.home.adjust'.tr()));
      await tap(t, find.text('ev.load.kindPair'.tr()));
      await t.enterText(find.byType(TextField).last, '15');
      await t.pump();
      await tap(t, find.text(kgLabel(2.5, 'tr')));
      await tap(t, find.text('ev.common.save'.tr()));
      await done;
      expect(profile.dumbbellCount, 2);
      expect(profile.dumbbells, [2.5, 5, 7.5, 10, 12.5, 15]);

      LoadChoice? v;
      showLoadSheet(at, exercise: _ex('dumbbell_biceps_curl'), lang: 'tr', current: 10).then((x) => v = x);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('ev.load.each'.tr()), findsOneWidget);
      await tap(t, find.byIcon(Icons.add_rounded).last);
      await tap(t, find.text('ev.load.count1'.tr()));
      expect(find.text('ev.load.one'.tr()), findsOneWidget);
      await tap(t, find.text('ev.common.save'.tr()));
      expect(v, (kg: 12.5, dumbbells: 1));
      await close(t);
    });

    testWidgets('halterde bar dahil yazar, dambıl sayısı ve ev dambılları sorulmaz', (t) async {
      late BuildContext at;
      await open(t, Scaffold(body: Builder(builder: (c) { at = c; return const SizedBox(); })));
      showLoadSheet(at, exercise: _ex('barbell_row'), lang: 'tr', current: 40).ignore();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('ev.load.withBar'.tr()), findsOneWidget);
      expect(find.text('ev.load.count1'.tr()), findsNothing);
      expect(find.text('ev.load.ownTitle'.tr()), findsNothing);
      await close(t);
    });

    testWidgets('zor geldi: önce ağırlık, sonra tekrar; ağrı ayrı düğmede kalır', (t) async {
      profile.dumbbells = [6, 8, 10];
      await open(t, SessionPlayerScreen(session: session([_it('dumbbell_biceps_curl', amount: 12)])));
      final c = player(t)..setLoad(10);
      await tapReady(t);
      await tap(t, find.text('ev.player.startNow'.tr()).last);
      await tap(t, find.byKey(const ValueKey('player-pause')));
      expect(find.text('ev.pain.button'.tr()), findsOneWidget);
      await tap(t, find.text('ev.player.tooHard'.tr()));
      expect(find.text('ev.pain.button'.tr()), findsNothing);
      final lighter = find.text('ev.player.easeTo'.tr(args: ['8 kg'])), fewer = find.text('ev.player.easeReps'.tr(args: ['12 → 10']));
      expect(t.getTopLeft(lighter).dy, lessThan(t.getTopLeft(fewer).dy));
      await tap(t, find.text('ev.common.back'.tr()));
      expect(find.text('ev.pain.button'.tr()), findsOneWidget);
      await tap(t, find.text('ev.player.tooHard'.tr()));
      await tap(t, fewer);
      expect(c.dosage.amount, 10);
      expect(c.phase, PlayerPhase.work);
      expect(c.paused, isFalse);
      await tap(t, find.byKey(const ValueKey('player-pause')));
      await tap(t, find.text('ev.player.tooHard'.tr()));
      await tap(t, lighter);
      expect(c.load, 8);
      expect(c.phase, PlayerPhase.rest);
      await close(t);
    });

    testWidgets('kamera sayamadıysa dinlenmede "?" ve tek dokunuşla onay; sonraki set ağırlığı oradan değişir', (t) async {
      await open(t, SessionPlayerScreen(session: session([_it('dumbbell_biceps_curl', amount: 12)])));
      final c = player(t)
        ..setLoad(10)
        ..setCameraMode(true);
      await tapReady(t);
      await tap(t, find.text('ev.player.startNow'.tr()).last);
      await tap(t, find.text('ev.player.doneSet'.tr()).last);
      expect(c.editable!.$3.verified, isFalse);
      expect(find.descendant(of: find.byType(SetEntry), matching: find.text('?')), findsOneWidget);
      expect(find.text('ev.player.uncounted'.tr()), findsOneWidget);
      await tap(t, find.widgetWithText(EvChip, 'ev.player.didReps'.tr(args: ['12'])));
      expect(c.editable!.$3, const SetResult(12, kg: 10, dumbbells: 2, source: _self));
      expect(find.text('ev.player.uncounted'.tr()), findsNothing);
      // Tekrar onaylandı: yeni harekette kilo sorulur, sonraki setin kilosu kartından değişir.
      await tap(t, find.text('ev.start.right'.tr()));
      await tap(t, find.byWidgetPredicate((w) => w is KgText && w.size == 30));
      await t.enterText(find.byType(TextField), '14');
      await t.pump();
      await tap(t, find.text('ev.common.save'.tr()));
      expect(c.load, 14);
      expect(c.editable!.$3.kg, 10);
      // Yeni kilo büyük yazılır ve bir set sonra yeniden sorulur.
      expect(find.byWidgetPredicate((w) => w is KgText && w.kg == 14), findsOneWidget);
      expect(c.step!.found, isFalse);
      await close(t);
    });

    for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      testWidgets('küçük ekranda taşma yok: ${locale.languageCode}', (t) async {
        for (final (size, text) in const [(Size(320, 640), 1.5), (Size(320, 640), 1.0), (Size(360, 640), 1.3), (Size(412, 915), 1.0)]) {
          final where = '$size $text';
          // Önceki turun kaydı bu tura taşınmasın.
          SharedPreferences.setMockInitialValues({for (final id in ['safety', 'camera']) EvIntro.key(id): true});
          profile = BodyProfile()
            ..goals = [Goal.buildMuscle]
            ..equipment = {Equipment.dumbbell};
          progress = BodyProgress(persist: false);
          await open(t, SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0), size: size, locale: locale, text: text);
          for (var i = 0; i < 6; i++) {
            await t.drag(find.byType(ListView).first, const Offset(0, -300));
            await t.pump(const Duration(milliseconds: 300));
          }
          expect(t.takeException(), isNull, reason: '$where önizleme');
          await t.drag(find.byType(ListView).first, const Offset(0, 3000));
          await t.pump(const Duration(milliseconds: 300));
          for (var i = 0; i < 12 && find.byType(PlannedLoadChip).evaluate().isEmpty; i++) {
            await t.drag(find.byType(ListView).first, const Offset(0, -150));
            await t.pump(const Duration(milliseconds: 300));
          }
          await tap(t, find.byType(PlannedLoadChip).last);
          expect(t.takeException(), isNull, reason: '$where ağırlık');
          await tap(t, find.text('ev.load.ownTitle'.tr()));
          await tap(t, find.text('ev.home.adjust'.tr()));
          expect(t.takeException(), isNull, reason: '$where ev dambılları');
          await close(t);

          profile = BodyProfile();
          progress = BodyProgress(persist: false);
          await open(t, SessionPlayerScreen(session: session([_it('dumbbell_lying_triceps_extension')])), size: size, locale: locale, text: text);
          final c = player(t)..setCameraMode(true);
          expect(t.takeException(), isNull, reason: '$where hazırlık');
          await tapReady(t);
      await tap(t, find.text('ev.player.startNow'.tr()).last);
          await tap(t, find.text('ev.player.doneSet'.tr()).last);
          c.setLoad(17.5);
          await t.pump();
          expect(t.takeException(), isNull, reason: '$where dinlenme');
          final panel = t.getRect(find.byKey(const ValueKey('player-pause')));
          for (final f in [find.byType(SetEntry), find.byType(LoadChip)]) {
            expect(t.getRect(f).bottom, lessThanOrEqualTo(panel.top), reason: where);
          }
          await tap(t, find.byKey(const ValueKey('player-pause')));
          await tap(t, find.text('ev.player.tooHard'.tr()));
          expect(t.takeException(), isNull, reason: '$where zor geldi');
          await close(t);
        }
      });
    }

    testWidgets('kayıtlı kendi seansı önizlemesiz başlarken dambıllar bir kez sorulur', (t) async {
      late BuildContext at;
      await open(t, Scaffold(body: Builder(builder: (c) { at = c; return const SizedBox(); })));
      final items = CustomSession(id: 'c', name: 'a', items: [CustomItem.of(_ex('dumbbell_row'))], restSeconds: 30, updatedAt: _at).build(uxContent.exercise).items.map((i) => i.exercise);
      var asked = false;
      HomeWeightsCard.beforeStart(at, items).then((_) => asked = true);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(HomeDumbbellForm), findsOneWidget);
      Navigator.of(at).pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(asked, isTrue);
      expect(profile.dumbbells, isEmpty);
      await HomeWeightsCard.beforeStart(at, items);
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(HomeDumbbellForm), findsNothing);
      await close(t);
    });
  });
}
