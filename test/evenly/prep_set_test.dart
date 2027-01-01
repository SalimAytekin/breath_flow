// Hazırlık seti (K-61): ısınmayı kapatan ya da atlayan kişi ilk büyük ağırlıklı hareketi önce
// hafif yapar; bu set kayda, rekora ve kilo sorusuna girmez.
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/home_weights.dart';
import 'package:breathe_flow/features/body/domain/prep_set.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

BuiltItem _it(String id, {int sets = 3, BlockKind block = BlockKind.main}) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: block, sets: sets, dosage: e.dosage, restSeconds: 60);
}

const _home = <double>[2, 4, 6, 8, 10, 12];

SessionPlayerController _player(List<BuiltItem> items, {Map<String, double> kg = const {}, List<double> owned = _home, double? bar, bool cold = true}) {
  final c = SessionPlayerController(items: items, library: uxContent.exercises)
    ..ownedLoads = owned
    ..bar = bar
    ..plannedLoad = ((e) => kg[e.id] == null ? null : PlannedLoad(kg[e.id]!, at: DateTime(2026)))
    ..coldStart = cold;
  addTearDown(c.dispose);
  return c;
}

/// Seti (iki taraflıda iki tarafı) bitirir.
void _set(SessionPlayerController c) {
  do {
    c.skip();
  } while (c.phase == PlayerPhase.work || c.restIsSideSwitch);
}

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({'evenly_intro_ev_camera': true}));

  group('ağırlığı', () {
    PrepSet? of(String id, double? kg, {List<double> owned = _home, double? bar}) => PrepSet.of(_it(id), kg, owned: owned, bar: bar);

    test('evdeki dambıllardan yarıya en yakını', () {
      expect(of('goblet_squat', 12)!.kg, 6);
      expect(of('dumbbell_row', 10)!.kg, 4, reason: 'iki dambıl eşit yakınsa hafifi');
      expect(of('dumbbell_floor_press', 10, owned: [5, 10])!.kg, 5);
      expect(of('goblet_squat', 12)!.reps, lessThanOrEqualTo(PrepSet.maxReps));
    });

    test('hafifi yoksa bacak hareketi ağırlıksız, itiş ve çekişte hazırlık yok', () {
      final squat = of('goblet_squat', 10, owned: [10]);
      expect((squat != null, squat?.kg), (true, null));
      expect(of('dumbbell_floor_press', 10, owned: [10]), isNull);
      expect(of('dumbbell_row', 8, owned: [6, 8]), isNull, reason: '6 kg yarıya yakın değil');
    });

    test('barda boş bar, bar çok hafifse yarısı', () {
      expect(of('barbell_deadlift', 40, bar: 20)!.kg, 20);
      expect(of('barbell_row', 60, bar: 10)!.kg, 30);
      expect(of('barbell_row', 20, bar: 20), isNull, reason: 'zaten boş barla çalışıyor');
    });

    test('ihtiyatlı ilk kilo, küçük kas, taşıma ve kilosu bilinmeyen harekette yok', () {
      expect(of('goblet_squat', 4), isNull);
      expect(of('dumbbell_biceps_curl', 12), isNull);
      expect(of('dumbbell_lateral_raise', 8), isNull);
      expect(of('farmer_carry_march', 12), isNull);
      expect(of('goblet_squat', null), isNull);
      expect(of('squat', null), isNull);
    });
  });

  group('oynatıcı', () {
    test('ilk ağır hareketten önce bir kez gelir; kayda ve set sayısına girmez, asıl kilo yerinde kalır', () {
      final c = _player([_it('goblet_squat'), _it('dumbbell_floor_press')], kg: {'goblet_squat': 12, 'dumbbell_floor_press': 10});
      expect((c.prep?.kg, c.load, c.target), (6, 6, 8));
      c.skip();
      expect(c.phase, PlayerPhase.work);
      expect(c.dosage.amount, 8);
      c.skip();
      expect((c.phase, c.prep, c.load, c.setIndex, c.changesUp), (PlayerPhase.rest, null, 12, 0, true));
      expect(c.remaining, 30);
      expect((c.results.length, c.setsDoneAt.length, c.completedItems), (0, 0, 0));
      expect(c.dosage.amount, uxContent.exercise('goblet_squat')!.dosage.amount);
      for (var i = 0; i < 3; i++) {
        _set(c);
      }
      expect(c.results[0]!.map((s) => s.kg), [12, 12, 12]);
      expect((c.itemIndex, c.prep, c.load), (1, null, 10), reason: 'ikinci ağır harekette hazırlık yok');
    });

    test('hazırlıkta seçilen kilo yalnız hazırlığındır', () {
      final c = _player([_it('goblet_squat')], kg: {'goblet_squat': 12});
      c.setLoad(8);
      expect(c.load, 8);
      _set(c);
      expect(c.load, 12);
    });

    test('atlanınca asıl sete geçilir, dambılı değiştirmeye zaman kalır', () {
      final c = _player([_it('goblet_squat')], kg: {'goblet_squat': 12})
        ..skip()
        ..skipPrep();
      expect((c.phase, c.prep, c.load), (PlayerPhase.rest, null, 12));
      expect(c.remaining, SessionPlayerController.loadReadySeconds);
      c.skipPrep();
      expect(c.itemIndex, 0);
    });

    test('ısınma yapıldıysa gelmez; baştan atlandıysa gelir', () {
      List<BuiltItem> items() => [_it('cat_cow', sets: 1, block: BlockKind.warmup), _it('march_in_place', sets: 1, block: BlockKind.warmup), _it('goblet_squat')];
      const kg = {'goblet_squat': 12.0};
      final done = _player(items(), kg: kg, cold: false);
      _set(done);
      _set(done);
      expect((done.itemIndex, done.prep), (2, null));
      final some = _player(items(), kg: kg, cold: false);
      _set(some);
      some.skipBlock();
      expect((some.itemIndex, some.prep), (2, null), reason: 'bir hareketi yaptı');
      final none = _player(items(), kg: kg, cold: false)..skipBlock();
      expect((none.itemIndex, none.prep?.kg), (2, 6));
    });

    test('aynı bölge ağırlıksız çalıştıysa gelmez, başka bölge çalıştıysa gelir', () {
      final warm = _player([_it('squat', sets: 1), _it('goblet_squat')], kg: {'goblet_squat': 12});
      _set(warm);
      expect((warm.itemIndex, warm.prep), (1, null));
      final cold = _player([_it('push_up', sets: 1), _it('goblet_squat')], kg: {'goblet_squat': 12});
      _set(cold);
      expect((cold.itemIndex, cold.prep?.kg), (1, 6));
    });

    test('iki taraflı harekette iki taraf yapılır, sonra asıl set birinci taraftan başlar', () {
      final c = _player([_it('dumbbell_row')], kg: {'dumbbell_row': 12})
        ..skip()
        ..skip();
      expect((c.restIsSideSwitch, c.side, c.prep?.kg), (true, 1, 6));
      c
        ..skip()
        ..skip();
      expect((c.restIsSideSwitch, c.side, c.prep), (false, 0, null));
      expect(c.results, isEmpty);
    });

    test('hazırlıkta zor gelirse asıl setlerin hedefi değişmez; ağrıda hareket çıkar', () {
      final c = _player([_it('goblet_squat'), _it('dumbbell_floor_press')], kg: {'goblet_squat': 12, 'dumbbell_floor_press': 12})..skip();
      expect((c.lighterOption, c.fewerOption, c.picksLighter), (null, null, false));
      c.reportDiscomfort();
      expect((c.itemIndex, c.prep?.kg), (1, 6), reason: 'ilk ağır hareket artık bu');
    });
  });

  testWidgets('ekranda: hazırlık yazar, atlanır, sonuçta fazladan set görünmez', (t) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async => c.method == 'getVoices' ? <Object>[] : 1);
    final profile = BodyProfile()
      ..dumbbells = List.of(_home)
      ..skipEnds = true
      ..plannedLoads = {'goblet_squat': PlannedLoad(12, at: DateTime.now())};
    final s = BuiltSession(title: const LText({'tr': 'Alt vücut'}), items: [_it('goblet_squat', sets: 2), _it('glute_bridge', sets: 1)]);
    await pumpUx(t, SessionPlayerScreen(session: s), profile: profile, access: EvenlyAccess(premium: true));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('ev.player.prepSet'.tr()), findsOneWidget);
    await t.tap(find.text('ev.player.skipPrep'.tr()));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('ev.player.prepSet'.tr()), findsNothing);
    expect(find.text('ev.player.skipPrep'.tr()), findsNothing);
    expect(find.text('ev.player.prepSwitch'.tr()), findsOneWidget);
    await tapReady(t);
    for (var i = 0; i < 300 && find.byType(SessionSummaryScreen).evaluate().isEmpty; i++) {
      final done = find.text('ev.player.doneSet'.tr());
      if (done.evaluate().isNotEmpty) await t.tap(done, warnIfMissed: false);
      await t.pump(const Duration(seconds: 1));
    }
    final sum = t.widget<SessionSummaryScreen>(find.byType(SessionSummaryScreen));
    expect(sum.completedItems, 2);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('önizleme: ısınma kapalıyken hazırlık seti yazar', (t) async {
    final profile = BodyProfile()
      ..dumbbells = List.of(_home)
      ..equipment = {Equipment.dumbbell, Equipment.mat}
      ..skipEnds = true;
    final first = uxContent.program('dumbbell_strength')!;
    late BuildContext ctx;
    await pumpUx(t, Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }), profile: profile);
    final heavy = buildFor(ctx, first, 0).items.firstWhere(PrepSet.isHeavy).exercise.id;
    profile.plannedLoads = {heavy: PlannedLoad(12, at: DateTime.now())};
    await pumpUx(t, SessionPreviewScreen(program: first, sessionIndex: 0), profile: profile, access: EvenlyAccess(premium: true));
    await t.pump(const Duration(milliseconds: 400));
    await t.scrollUntilVisible(find.text('ev.start.ends'.tr()), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('ev.start.endsPrep'.tr()), findsOneWidget);
  });
}
