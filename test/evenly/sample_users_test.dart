import 'dart:math' as math;

import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_logs.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/exercise_goal.dart';
import 'package:breathe_flow/features/body/domain/home_weights.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// Örnek kullanıcılar gerçek yoldan geçer: seans kurulur, oynatıcıda yapılır, kayıt
/// yazılır, sonraki seansın hedefi o kayıttan çıkar. İzlenen hareket: yerde dambıl pres.
const _press = 'dumbbell_floor_press';
final _t0 = DateTime(2026, 9, 7, 18);

/// Bir sette yapılan tekrar: hedef, kaçıncı set, ağırlık.
typedef _Does = int Function(int target, int set, double? kg);

class _Person {
  /// Kamera seti hedefte kapatır; [camera] açıkken fazlası hiç yazılamaz.
  final bool camera;
  final List<double> owned;
  final progress = BodyProgress(persist: false);
  final Map<String, PlannedLoad> picked = {};
  int _n = 0;
  _Person({this.camera = false, this.owned = const [6, 8, 10, 12, 14]});

  Exercise get press => uxContent.exercise(_press)!;

  ExerciseGoal goal(Exercise e, DateTime at) =>
      ExerciseGoal.forProgram(uxContent.program('dumbbell_strength')!, e, progress.exerciseLog, dumbbells: owned, now: at);

  /// Hazır programın haftadaki ilk seansı; [index] verilirse o seans.
  Future<String> program(DateTime at, _Does does, {ItemEffort? effort, String? pain, int? index}) {
    final p = uxContent.program('dumbbell_strength')!;
    final s = uxContent.builder.build(p, index ?? _n * 3, const BuildContextData(equipment: {Equipment.dumbbell, Equipment.mat, Equipment.chair}),
        goalOf: (e) => goal(e, at).dosage(e, freshPlan(picked[e.id], progress.lastResult(e.id))));
    _n++;
    return play(s, at, does, suggested: (e) => goal(e, at).loadKg, effort: effort, pain: pain);
  }

  /// Hareketin kayıtları: her çalışmada "kilo×tekrar".
  List<String> done(String id) => [
        for (final l in progress.exerciseLog)
          if (l.exerciseId == id) '${l.loadKg == null ? '' : '${l.loadKg!.toInt()}×'}${l.done}${l.style == RepStyle.normal ? '' : 'y'}',
      ];

  /// Kişinin kendi seansı: yalnız bu hareket, kendi yazdığı set ve tekrarla.
  Future<String> own(DateTime at, int reps, _Does does) => play(
      CustomSession(id: 'c', name: 'Benim', items: [CustomItem(exerciseId: _press, sets: 3, amount: reps)], updatedAt: at).build(uxContent.exercise), at, does);

  /// Seansı oynatıcıda baştan sona yapar; dönen: "kilo×hedef".
  Future<String> play(BuiltSession s, DateTime at, _Does does, {double? Function(Exercise e)? suggested, ItemEffort? effort, String? pain, JourneySession? journey}) async {
    final c = SessionPlayerController(items: s.items, library: uxContent.exercises)
      ..planned = journey != null
      ..ownedLoads = owned
      ..lastTime = ((e) => progress.lastResult(e.id))
      ..plannedLoad = ((e) => picked[e.id])
      ..suggestedLoad = suggested;
    var seen = '';
    for (var guard = 0; c.phase != PlayerPhase.done && guard < 20000; guard++) {
      final it = c.item, id = it.exercise.id;
      if (c.phase != PlayerPhase.work) {
        if (tracksLoad(it.exercise) && c.load == null) c.setLoad(10, dumbbells: it.exercise.dumbbells);
        if (id == _press && c.setIndex == 0) seen = '${c.load! % 1 == 0 ? c.load!.toInt() : c.load}×${it.dosage.amount}${it.dosage.style == RepStyle.normal ? '' : 'y'}';
        if (id == pain && c.setIndex == 0) {
          c.reportDiscomfort();
          continue;
        }
        c.setCameraMode(camera && c.isReps);
        c.skip();
        continue;
      }
      if (!c.isReps) {
        c.tick();
        continue;
      }
      final set = c.setIndex, target = c.target, main = it.block == BlockKind.main;
      final n = main && id == _press ? does(target, set, c.load) : target;
      if (camera) {
        c.setCameraReps(math.min(n, target));
        if (n < target) c.skip();
      } else {
        c.skip();
        if (main && n != target && c.editable != null) c.editLastSet(amount: n);
      }
    }
    await progress.recordExerciseLogs(logsFromPlayer(c, journey: journey, index: 0, at: at, overall: effort, offPlan: journey == null));
    c.dispose();
    return seen;
  }

  /// Haftada bir, [weeks] hafta.
  Future<List<String>> run(int weeks, _Does does, {int from = 0, ItemEffort? effort}) async => [
        for (var w = from; w < from + weeks; w++) await program(_t0.add(Duration(days: w * 7)), does, effort: effort),
      ];
}

int _exact(int target, int set, double? kg) => target;

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void show(String who, List<String> weeks) => printOnFailure('$who: ${weeks.join(', ')}');

  test('kamerayla yalnız hedef tekrarları tamamlayan ilerler: önce tekrar, sonra ağırlık', () async {
    final p = _Person(camera: true), w = await p.run(9, _exact);
    show('kamera', w);
    expect(w, ['10×10', '10×11', '10×12', '10×13', '10×14', '10×15', '10×16', '12×8', '12×9']);
    final logs = p.progress.exerciseLog.where((l) => l.exerciseId == _press);
    expect(logs.expand((l) => l.sets).every((s) => s.source == PerfSource.camera), isTrue);
    expect(logs.every((l) => l.done <= l.target), isTrue, reason: 'hedefin üstü hiç yazılmadı');
  });

  test('Dambılla Güç, altı hafta, kamerayla yalnız hedefler: haftada iki kez gelen hareket geçen seferden sürer', () async {
    Future<_Person> all(List<double> owned) async {
      final p = _Person(camera: true, owned: owned);
      for (var i = 0; i < 18; i++) {
        await p.program(_t0.add(Duration(days: i ~/ 3 * 7 + i % 3 * 2)), _exact, index: i);
      }
      return p;
    }

    final p = await all(const [10, 12]);
    const twelve = ['10×10', '10×11', '10×12', '10×13', '10×14', '10×15', '10×16', '12×8', '12×9', '12×10', '12×11', '12×12'];
    expect(p.done(_press), twelve);
    expect(p.done('dumbbell_row'), twelve, reason: 'tek kolda da 16 tekrardan sonra 12 kg (K-50)');
    expect(p.done('goblet_squat').last, startsWith('12×'));
    expect(p.done('dumbbell_rdl').last, startsWith('12×'));
    expect(p.done('dumbbell_biceps_curl'), ['10×12', '10×13', '10×14', '10×15', '10×16', '10×17']);
    expect(p.done('dead_bug'), hasLength(6));

    // Tek sabit çift: ağırlık önerilmez, tekrarla sürer.
    final one = await all(const [10]);
    expect(one.done(_press).every((x) => x.startsWith('10×')), isTrue);
    expect(one.done(_press)[10], '10×20');
  });

  test('başarılı: hedefin üstünü yapan daha çabuk ilerler', () async {
    final w = await _Person().run(6, (t, set, kg) => math.min(t + 2, 16));
    show('başarılı', w);
    expect(w.first, '10×10');
    expect(w.indexWhere((x) => x.startsWith('12×')), inInclusiveRange(2, 5));
  });

  test('zorlanan: hedef yükselmez, ağır gelmeyi sürdürürse ağırlık iner', () async {
    final w = await _Person().run(5, (t, set, kg) => kg! >= 10 ? 7 - set : t, effort: ItemEffort.hard);
    show('zorlanan', w);
    int reps(String x) => int.parse(x.split('×').last);
    expect(w[1].startsWith('10×'), isTrue);
    expect(reps(w[1]), lessThanOrEqualTo(reps(w[0])));
    expect(w[2].startsWith('8×'), isTrue);
  });

  test('ağırlığı sabit kalan: elinde daha ağırı yoksa tekrarla, sonra yavaş inişle sürer', () async {
    final w = await _Person(owned: const [6, 8, 10]).run(14, _exact);
    show('sabit ağırlık', w);
    expect(w.every((x) => x.startsWith('10×')), isTrue);
    expect(w[10], '10×20');
    expect(w.last, endsWith('y'));
  });

  test('ağırlığını kendisi artıran: yeni ağırlık korunur, hedef ona uyar', () async {
    final p = _Person(), w = await p.run(2, _exact);
    p.picked[_press] = PlannedLoad(14, dumbbells: 2, at: _t0.add(const Duration(days: 13)));
    w.addAll(await p.run(3, (t, set, kg) => math.min(t, 9), from: 2));
    show('kendisi artıran', w);
    // Kendi seçtiği yeni ağırlıkta ilk kez yaptığı sayıdan sürer (K-33), sonra artar.
    expect(w.sublist(2), ['14×8', '14×8', '14×9']);
  });

  test('ara verip dönen: aynı ağırlıkta aralığın altından sürer', () async {
    final p = _Person(), w = await p.run(4, _exact);
    w.addAll(await p.run(3, _exact, from: 8));
    show('ara veren', w);
    expect(w, ['10×10', '10×11', '10×12', '10×13', '10×8', '10×9', '10×10']);
  });

  test('ağrı bildiren: 14 gün artış yok, sonra yeni ve ağrısız bir çalışma gerekir', () async {
    final p = _Person(), w = await p.run(3, _exact);
    w.add(await p.program(_t0.add(const Duration(days: 21)), _exact, pain: _press));
    w.addAll(await p.run(4, _exact, from: 4));
    show('ağrı', w);
    expect(w, ['10×10', '10×11', '10×12', '10×13', '10×8', '10×8', '10×9', '10×10']);
  });

  test('üç tür arasında geçen: performans program, kişisel plan ve kendi seansında aynı çizgide', () async {
    final p = _Person();
    const user = JourneyUser(
      goals: [Goal.buildMuscle],
      experience: Experience.regular,
      activeDays: 3,
      minutes: 45,
      daysPerWeek: 3,
      equipment: {Equipment.dumbbell, Equipment.chair, Equipment.wall, Equipment.mat},
      dumbbells: [6, 8, 10, 12, 14],
    );
    final w = await p.run(2, _exact); // program: 10, 11
    final eng = V2JourneyEngine(uxContent.exercises);
    await p.progress.startJourney(at: _t0.add(const Duration(days: 8)));

    Future<String> plan(int i, DateTime at) {
      final s = eng.session(user, p.progress.journeyHistory(), i, now: at);
      return p.play(s.built, at, _exact, suggested: (e) => s.infoFor(e.id)?.loadKg, journey: s);
    }

    // Kişisel planın ilk seansı bu hareketi getirir: programda kaldığı yerden.
    final planned = await plan(0, _t0.add(const Duration(days: 9)));
    expect(planned, '10×12', reason: 'programda 11 yapıldı, plan 12 der; 13 değil');
    // Kendi seansı: sayı kişinin; öneri plandaki çalışmadan çıkar, kayıt ortak hesaba girer.
    final day = _t0.add(const Duration(days: 12));
    expect(ExerciseGoal.tip(p.press, p.progress.exerciseLog, reps: 10, kg: 10, dumbbells: p.owned, now: day), (key: 'tipReps', kg: null, reps: 13));
    final own = await p.own(day, 13, _exact);
    expect(own, '10×13');
    // Programa dönünce plandaki ve kendi seansındaki çalışmalar da sayılmıştır.
    final back = await p.program(_t0.add(const Duration(days: 15)), _exact);
    expect(back, '10×14');
    show('geçiş yapan', [...w, planned, own, back]);
  });
}
