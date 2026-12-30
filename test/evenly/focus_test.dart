// Odak bölgesi (K-63): plana etkisi, profil kaydı ve sorunun kendisi.
import 'dart:async';
import 'dart:io';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/focus.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/focus/figure_pack.dart';
import 'package:breathe_flow/features/body/ui/focus/focus_figure.dart';
import 'package:breathe_flow/features/body/ui/focus/focus_gain.dart';
import 'package:breathe_flow/features/body/ui/focus/focus_step.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../review/metrics.dart';
import 'onboarding_helpers.dart';
import 'ux_harness.dart';

void main() {
  setUpAll(uxSetUpAll);
  final start = DateTime(2026, 1, 5);
  const gear = {Equipment.none, Equipment.chair, Equipment.dumbbell};
  const people = [
    (Goal.buildMuscle, 45, 3, Experience.newcomer, 0),
    (Goal.buildMuscle, 30, 3, Experience.newcomer, 1),
    (Goal.buildMuscle, 45, 4, Experience.regular, 3),
    (Goal.loseWeight, 30, 3, Experience.newcomer, 0),
    (Goal.loseWeight, 30, 4, Experience.returning, 1),
  ];
  JourneyUser user((Goal, int, int, Experience, int) p, List<FocusRegion> focus) =>
      JourneyUser(goals: [p.$1], minutes: p.$2, daysPerWeek: p.$3, experience: p.$4, activeDays: p.$5, equipment: gear, focus: focus);

  /// 8 haftanın ortalaması: grup başına haftalık set, kalçaya özel set ve en uzun seans.
  ({Map<String, double> sets, double hip, int longest}) plan(JourneyUser u, {JourneyHistory? history}) {
    final engine = V2JourneyEngine(uxContent.exercises), sets = <String, double>{};
    var hip = 0, longest = 0;
    for (var w = 0; w < 8; w++) {
      final days = [
        for (var i = 0; i < u.daysPerWeek; i++)
          engine.session(u, history ?? JourneyHistory(startedAt: start), w * u.daysPerWeek + i, now: start.add(Duration(days: w * 7 + i * 2))),
      ];
      weeklySets(days).forEach((g, n) => sets[g] = (sets[g] ?? 0) + n / 8);
      for (final s in days) {
        if (s.built.totalSeconds > longest) longest = s.built.totalSeconds;
        for (final i in s.built.block(BlockKind.main)) {
          if (hipFocusFamilies.contains(i.exercise.family)) hip += i.sets;
        }
      }
    }
    return (sets: sets, hip: hip / 8, longest: longest);
  }

  group('plan', () {
    test('odaktaki kas haftada yaklaşık 3 set artar, süre seçileni geçmez, diğer büyük kaslar en çok onda bir azalır', () {
      for (final p in people) {
        final base = plan(user(p, const []));
        for (final r in FocusRegion.values) {
          final on = plan(user(p, [r])), why = '${p.$1.name} ${p.$2} dk ${p.$4.name} → ${r.name}';
          expect(on.longest, lessThanOrEqualTo(p.$2 * 60 + 30), reason: why);
          if (r == FocusRegion.glutes) {
            expect(on.hip - base.hip, greaterThanOrEqualTo(1.4), reason: why);
          } else {
            for (final g in r.groups) {
              expect(on.sets[g]! - base.sets[g]!, inInclusiveRange(0.9, 4.5), reason: '$why $g');
            }
            expect(r.groups.map((g) => on.sets[g]! - base.sets[g]!).reduce((a, b) => a > b ? a : b), greaterThanOrEqualTo(1.9), reason: why);
          }
          for (final g in majorGroups) {
            expect(on.sets[g]!, greaterThanOrEqualTo(base.sets[g]! * 0.9 - 0.01), reason: '$why: $g en çok onda bir azalır');
          }
        }
      }
    });

    test('üç bölge: her biri artar, süre yine aynı', () {
      for (final p in people) {
        final base = plan(user(p, const [])), on = plan(user(p, const [FocusRegion.chest, FocusRegion.arms, FocusRegion.shoulders]));
        for (final g in ['chest', 'biceps', 'triceps', 'shoulders']) {
          expect(on.sets[g]! - base.sets[g]!, greaterThanOrEqualTo(0.9), reason: '${p.$1.name} ${p.$4.name} $g');
        }
        expect(on.longest, lessThanOrEqualTo(p.$2 * 60 + 30));
      }
    });

    test('muhafazakâr modda odak set eklemez', () {
      final h = JourneyHistory(startedAt: start, screening: 'conservative');
      final base = plan(user(people.first, const []), history: h), on = plan(user(people.first, const [FocusRegion.chest]), history: h);
      expect(on.sets, base.sets);
    });

    test('ekrandaki sayı motorun kurduğu seanslardan gelir', () async {
      final engine = V2JourneyEngine(uxContent.exercises);
      final a = await focusSets(engine, user(people.first, const []), now: start);
      final b = await focusSets(engine, user(people.first, const [FocusRegion.chest]), now: start);
      expect(b[FocusRegion.chest]! - a[FocusRegion.chest]!, closeTo(3, 0.6));
      expect(a.keys, FocusRegion.values);
    });
  });

  group('profil', () {
    test('kaydedilir, en çok üç bölge okunur, bilinmeyen ad atlanır', () async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      await p.ready;
      expect(p.toBackup().containsKey('focus'), isFalse);
      p.focus = const [FocusRegion.arms, FocusRegion.chest];
      await p.save();
      final q = BodyProfile();
      await q.ready;
      expect(q.focus, [FocusRegion.arms, FocusRegion.chest]);
      await q.applyVault({
        ...q.toVault(),
        'focus': ['back', 'yok', 'back', 'legs', 'abs', 'chest'],
      });
      expect(q.focus, [FocusRegion.back, FocusRegion.legs, FocusRegion.abs]);
    });

    test('figür: seçilen, yoksa bildirilen cinsiyet; cihazda kalır, hesaba gitmez, çıkışta silinir', () async {
      SharedPreferences.setMockInitialValues({});
      DeviceOnlyStore.resetForTest(memoryStore: {});
      addTearDown(DeviceOnlyStore.resetForTest);
      final p = BodyProfile();
      await p.ready;
      expect(p.figure, FigureKind.man);
      await p.setMetrics(sex: Sex.female);
      expect(p.figure, FigureKind.woman);
      await p.setFigure(FigureKind.man);
      final q = BodyProfile();
      await q.ready;
      expect((q.figure, q.sex), (FigureKind.man, Sex.female));
      await q.setMetricsConsent(true);
      expect('${q.toCloud()}${q.toVault()}', isNot(contains('figure')));
      await q.clearAll();
      final r = BodyProfile();
      await r.ready;
      await r.setMetrics(sex: Sex.female);
      expect(r.figure, FigureKind.woman);
    });

    test('yalnız kas geliştirmek ya da kilo vermek isteyende ve açık olduğu sürümde plana girer', () {
      final p = BodyProfile()..focus = const [FocusRegion.chest];
      p.goals = [Goal.posture];
      expect(journeyUserOf(p).focus, isEmpty);
      p.goals = [Goal.posture, Goal.buildMuscle];
      expect(journeyUserOf(p).focus, [FocusRegion.chest]);
      FocusAccess.debugOverride = false;
      addTearDown(() => FocusAccess.debugOverride = null);
      expect(journeyUserOf(p).focus, isEmpty);
    });
  });

  for (final (name, asset) in const [('erkek', EvenlyAssets.focusMan), ('kadın', EvenlyAssets.focusWoman)]) {
    group('$name figürü', () {
      late FigurePack pack;
      setUpAll(() => pack = FigurePack.parse(ByteData.sublistView(File(asset).readAsBytesSync())));

      test('72 açı, 12 net kare; uygulamayı şişirmez', () {
        expect((pack.count, pack.step, pack.sharpStep), (72, 5, 30));
        expect(File(asset).lengthSync(), lessThan(3 * 1024 * 1024));
        expect((pack.indexOf(0), pack.indexOf(-5), pack.indexOf(725)), (0, 71, 1));
      });

      test('kıyafetin altındaki bölgeler bilinir: kadında göğüs, sırt, kalça ve üst bacak; erkekte yalnız kalça', () {
        final front = pack.mapAt(0).clothed, back = pack.mapAt(36).clothed;
        if (name == 'erkek') {
          expect(front, isEmpty);
          expect(back, {FocusRegion.glutes});
        } else {
          expect(front, containsAll([FocusRegion.chest, FocusRegion.legs]));
          expect(front, isNot(contains(FocusRegion.abs)));
          expect(back, containsAll([FocusRegion.back, FocusRegion.glutes]));
        }
      });

      test('dokunulan yer doğru bölge: önde göğüs, karın, bacak; arkada sırt ve kalça', () {
        final front = pack.mapAt(0), back = pack.mapAt(36);
        expect(front.hit(0.58, 0.225), FocusRegion.chest);
        expect(front.hit(0.5, 0.33), FocusRegion.abs);
        expect(front.hit(0.25, 0.20), FocusRegion.shoulders);
        expect(front.hit(name == 'kadın' ? 0.71 : 0.80, name == 'kadın' ? 0.33 : 0.30), FocusRegion.arms);
        expect(front.hit(0.62, 0.60), FocusRegion.legs);
        expect(back.hit(0.58, 0.27), FocusRegion.back);
        expect(back.hit(0.40, 0.48), FocusRegion.glutes);
        expect(front.hit(0.02, 0.02), isNull);
        expect(front.hit(0.5, 0.05), isNull, reason: 'baş bir bölge değil');
      });

      test('her bölge dönerken bir yerde görünür', () {
        for (final r in FocusRegion.values) {
          expect([for (var i = 0; i < pack.count; i += 6) pack.mapAt(i).spot(r, left: false)?.share ?? 0].reduce((a, b) => a > b ? a : b), greaterThan(0.03), reason: r.name);
        }
      });
    });
  }

  group('soru', () {
    Future<BodyProfile> start(WidgetTester t) async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      await pumpOnboarding(t, profile: p, progress: BodyProgress(persist: false));
      return p;
    }

    testWidgets('kas hedefinde sorulur, seçilen bölgeler profile yazılır', (t) async {
      final p = await start(t);
      await toPlan(t, goals: ['buildMuscle'], focus: ['chest', 'arms']);
      expect(find.text('ev.focus.planTitle'.tr(args: ['Göğüs, Kol']), skipOffstage: false), findsWidgets);
      await t.runAsync(() async {
        mainButton(t).onPressed!();
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      expect(p.focus, [FocusRegion.chest, FocusRegion.arms]);
      await closeOnb(t);
    });

    testWidgets('kadın figürüne geçilir; seçim ve açı kalır, tercih hatırlanır', (t) async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      var picked = <FocusRegion>[];
      final u = user(people.first, const []);
      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await t.pump(const Duration(milliseconds: 250));
        }
      }

      await pumpUx(
        t,
        StatefulBuilder(
          builder:
              (context, set) => EvPage(
                title: '',
                child: FocusStep(
                  selected: picked,
                  onChanged: (v) => set(() => picked = v),
                  user: (_) => u,
                  figure: p.figure,
                  onFigure: (k) => set(() => unawaited(p.setFigure(k))),
                ),
              ),
        ),
        size: const Size(412, 915),
      );
      await settle();
      final man = t.state<FocusFigureState>(find.byType(FocusFigure));
      unawaited(man.settle(180));
      await settle();
      await t.tap(find.text('ev.focus.region.back'.tr()));
      await settle();
      await t.tap(find.bySemanticsLabel('ev.focus.figure.woman'.tr()));
      await settle();
      final woman = t.state<FocusFigureState>(find.byType(FocusFigure));
      expect(woman, isNot(same(man)));
      expect((woman.angle, p.figure), (180.0, FigureKind.woman));
      expect(picked, [FocusRegion.back]);
      expect(t.takeException(), isNull);
      await closeOnb(t);
    });

    testWidgets('duruş hedefinde ve kapalı olduğu sürümde sorulmaz', (t) async {
      final ev = captureEvents();
      await start(t);
      await toPlan(t);
      expect(ev.map((e) => e.$2['step_id']), isNot(contains('focus')));
      await closeOnb(t);
      FocusAccess.debugOverride = false;
      addTearDown(() => FocusAccess.debugOverride = null);
      await start(t);
      await toPlan(t, goals: ['buildMuscle']);
      expect(ev.map((e) => e.$2['step_id']), isNot(contains('focus')));
      await closeOnb(t);
    });

    testWidgets('seçimsiz "Dengeli çalışayım"; dördüncü bölge alınmaz', (t) async {
      var picked = <FocusRegion>[];
      final u = user(people.first, const []);
      await pumpUx(
        t,
        StatefulBuilder(
          builder: (context, set) => EvPage(title: '', child: FocusStep(selected: picked, onChanged: (v) => set(() => picked = v), user: (_) => u, figure: FigureKind.man, onFigure: (_) {})),
        ),
        size: const Size(320, 640),
      );
      await settleOnb(t);
      for (final r in ['chest', 'back', 'legs', 'abs']) {
        await t.tap(find.text('ev.focus.region.$r'.tr()).first);
        await settleOnb(t);
      }
      expect(picked, [FocusRegion.chest, FocusRegion.back, FocusRegion.legs]);
      expect(find.text('ev.focus.full'.tr()), findsOneWidget);
      await t.tap(find.text('ev.focus.region.back'.tr()).first);
      await settleOnb(t);
      expect(picked, [FocusRegion.chest, FocusRegion.legs]);
      await t.pump(const Duration(seconds: 4));
      await closeOnb(t);
    });

    testWidgets('küçük telefonda, büyük yazıda ve dört dilde taşmaz', (t) async {
      final u = user(people.first, const []);
      for (final (size, scale, locale) in const [
        (Size(320, 640), 1.0, Locale('de', 'DE')),
        (Size(320, 640), 1.5, Locale('tr', 'TR')),
        (Size(360, 640), 1.0, Locale('es', 'ES')),
        (Size(360, 780), 1.15, Locale('de', 'DE')),
        (Size(412, 915), 1.0, Locale('en', 'US')),
        (Size(412, 915), 1.3, Locale('tr', 'TR')),
      ]) {
        for (final picked in const [<FocusRegion>[], [FocusRegion.glutes], [FocusRegion.chest, FocusRegion.arms, FocusRegion.back]]) {
          await pumpUx(
            t,
            Builder(
              builder:
                  (c) => MediaQuery(
                    data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
                    child: EvPage(title: '', bottom: EvButton('ev.common.continue'.tr(), onPressed: () {}), child: FocusStep(selected: picked, onChanged: (_) {}, user: (_) => u, figure: scale > 1 ? FigureKind.man : FigureKind.woman, onFigure: (_) {})),
                  ),
            ),
            size: size,
            locale: locale,
          );
          for (var i = 0; i < 6; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await t.pump(const Duration(milliseconds: 400));
          }
          expect(t.takeException(), isNull, reason: '$size x$scale $locale ${picked.length}');
          expect(find.textContaining('ev.'), findsNothing);
          await closeOnb(t);
        }
      }
    });
  });
}
