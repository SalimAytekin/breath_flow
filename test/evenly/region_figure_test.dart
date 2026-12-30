import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/evenly/progress/move_progress.dart';
import 'package:breathe_flow/evenly/progress/muscle_grid.dart';
import 'package:breathe_flow/evenly/progress/muscle_map.dart';
import 'package:breathe_flow/evenly/progress/progress_tab.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/body_regions.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart' show ExerciseLog;
import 'package:breathe_flow/features/body/domain/session_maker.dart' show MakerMode;
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/ui/focus/figure_pack.dart';
import 'package:breathe_flow/features/body/ui/focus/figure_zone.dart';
import 'package:breathe_flow/features/body/ui/focus/focus_figure.dart';
import 'package:breathe_flow/features/body/ui/focus/region_figure.dart';
import 'package:breathe_flow/features/body/ui/make_session_screen.dart';
import 'package:breathe_flow/features/body/ui/make_session_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../design_prototypes/proto_harness.dart' show brokenWords;
import 'today_fixtures.dart';
import 'ux_harness.dart';

/// "Bölge Bölge Çalış" ve İlerleme'deki dönen vücut (K-65).
void main() {
  setUpAll(uxSetUpAll);
  setUp(() => BodyV2Access.debugOverride = true);
  tearDown(() => BodyV2Access.debugOverride = null);

  Future<void> tick(WidgetTester t, [int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> open(WidgetTester t, Widget child, {BodyProfile? profile, BodyProgress? progress, Size size = const Size(412, 915), Locale locale = const Locale('tr', 'TR')}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      for (final k in FigureKind.values) {
        await FigurePack.of(k);
      }
    });
    await pumpUx(t, child, profile: profile ?? (BodyProfile()..onboardingDone = true), progress: progress ?? (BodyProgress(persist: false)..screening = 'clear'), size: size, locale: locale);
    await tick(t);
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  }

  Finder label(String s) => find.descendant(of: find.byType(FocusFigure), matching: find.text(s));
  FocusFigure figure(WidgetTester t) => t.widget(find.byType(FocusFigure));

  Future<void> toMap(WidgetTester t) async {
    await t.scrollUntilVisible(find.byType(RegionFigure), 300, scrollable: find.byType(Scrollable).first);
    Scrollable.ensureVisible(t.element(find.byType(RegionFigure)), alignment: 0.4);
    await tick(t);
  }

  group('bölgenin geçmişi', () {
    ExerciseLog log(String id, int daysAgo, List<(int, double?)> sets) => ExerciseLog(
      exerciseId: id,
      at: DateTime.now().subtract(Duration(days: daysAgo)),
      setsPlanned: sets.length,
      setsDone: sets.length,
      index: 0,
      target: 10,
      done: sets.first.$1,
      sets: [for (final (n, kg) in sets) SetResult(n, kg: kg)],
    );

    test('gün gün, yeniden eskiye; doğrudan çalıştıran önce, yardımcı olan işaretli', () {
      final p = BodyProgress(persist: false)
        ..exerciseLog.addAll([
          log('dumbbell_floor_press', 20, [(10, 8), (10, 8)]),
          log('dumbbell_floor_press', 10, [(10, 10), (9, 10)]),
          log('push_up', 10, [(12, null)]),
          log('goblet_squat', 10, [(12, 10)]),
          log('dumbbell_floor_press', 2, [(10, 12)]),
        ]);
      final book = MoveBook.of(p, uxContent.exercises), chest = book.region(BodyRegion.chest), triceps = book.region(BodyRegion.triceps);
      expect([for (final d in chest.days) d.moves.map((m) => m.log.exerciseId).toSet()], [
        {'dumbbell_floor_press'},
        {'dumbbell_floor_press', 'push_up'},
        {'dumbbell_floor_press'},
      ]);
      expect(chest.days.first.moves.single.point!.top.kg, 12);
      expect(chest.moves.first.now.kg, 12);
      expect(chest.hasRecord, isTrue);
      expect(triceps.days.expand((d) => d.moves).every((m) => m.helped), isTrue, reason: 'preste ve şınavda triceps yardım eder');
      expect(book.region(BodyRegion.calves).days, isEmpty);
    });

    test('ilk hafta dolmadıysa toplam, sonra haftalık ortalama; ışık yalnız çalışan yerde', () {
      final p = BodyProgress(persist: false)..exerciseLog.addAll([log('push_up', 2, [(10, null), (10, null)])]);
      final week = MoveBook.of(p, uxContent.exercises).muscleSets(DateTime.now());
      expect((week.weeks, week.sets['chest']), (0, 2));
      p.exerciseLog.insert(0, log('push_up', 13, [(8, null), (8, null)]));
      final avg = MoveBook.of(p, uxContent.exercises).muscleSets(DateTime.now());
      expect((avg.weeks, avg.sets['chest']), (2, 2));
      final light = MuscleMap.lightOf(avg);
      expect(light[BodyRegion.chest], 1);
      expect(light[BodyRegion.triceps], inExclusiveRange(0.2, 1));
      expect(light.containsKey(BodyRegion.calves), isFalse);
      expect(MuscleMap.lightOf((sets: const {}, weeks: 0)), isEmpty);
    });
  });

  testWidgets('Bölge Bölge Çalış: vücuttan seçilir, arkası çevrilir, dördüncü alınmaz', (t) async {
    await open(t, const MakeSessionScreen(mode: MakerMode.region));
    expect(find.byType(MakeTile), findsNothing);
    expect(label('Sırt'), findsNothing);
    await t.tap(label('Göğüs').first);
    await tick(t, 14);
    expect(figure(t).selected, [FigureZone.chest]);
    await t.tap(find.text('Arkadan gör'));
    await tick(t, 10);
    expect(find.text('Önden gör'), findsOneWidget);
    for (final r in ['Sırt', 'Arka bacak']) {
      await t.tap(label(r).first);
      await tick(t, 14);
    }
    await t.tap(label('Kalça').first);
    await tick(t, 4);
    expect(figure(t).selected, [FigureZone.chest, FigureZone.back, FigureZone.hamstrings]);
    expect(find.text('Göğsü çıkar', skipOffstage: false), findsNothing);
    await close(t);
  });

  testWidgets('İlerleme: bölgeye dokununca son setler ve ağırlıklar açılır, hepsi ve antrenman oradan', (t) async {
    final f = progressFixture(ProgressCase.trained);
    await open(t, const Scaffold(body: ProgressTab()), profile: f.profile..sex = Sex.female, progress: f.progress);
    await toMap(t);
    expect(figure(t).light, isNotEmpty);
    expect(find.text('Bir bölgeye dokun, yaptığın setleri gör.'), findsOneWidget);
    await t.tap(label('Göğüs').first);
    await tick(t, 14);
    expect(figure(t).selected, [FigureZone.chest]);
    expect(find.text('Son setlerin', skipOffstage: false), findsOneWidget);
    expect(find.byType(RegionMoveLine, skipOffstage: false), findsWidgets);
    final all = find.text('Tüm geçmişi gör', skipOffstage: false);
    await t.ensureVisible(all);
    await tick(t, 2);
    await t.tap(all);
    await tick(t, 4);
    expect(find.byType(RegionScreen), findsOneWidget);
    expect(find.text('Hareketlerin'), findsOneWidget);
    await t.tap(find.text('Bu bölgeyi çalıştır').last);
    await tick(t, 6);
    expect(find.byType(MakeSessionScreen), findsOneWidget);
    expect(t.widget<FocusFigure>(find.descendant(of: find.byType(MakeSessionScreen), matching: find.byType(FocusFigure))).selected, [FigureZone.chest]);
    await close(t);
  });

  testWidgets('arkadaki bölgeyle açılınca vücut arkadan başlar', (t) async {
    await open(t, Builder(builder: (c) => TextButton(onPressed: () => trainRegion(c, BodyRegion.back), child: const Text('aç'))));
    await t.tap(find.text('aç'));
    await tick(t);
    expect(figure(t).selected, [FigureZone.back]);
    expect(label('Sırt'), findsOneWidget);
    expect(find.text('Önden gör'), findsOneWidget);
    await close(t);
  });

  testWidgets('ilk gün vücut karanlık değildir; dokunulan bölge henüz çalışmadığını söyler', (t) async {
    final f = progressFixture(ProgressCase.fresh);
    await open(t, const Scaffold(body: ProgressTab()), profile: f.profile, progress: f.progress);
    await toMap(t);
    expect(figure(t).light, isEmpty);
    await t.tap(label('Karın').first);
    await tick(t, 14);
    expect(find.text('Bu bölgeyi henüz çalıştırmadın.', skipOffstage: false), findsOneWidget);
    await close(t);
  });

  testWidgets('ekran okuyucuda ve kapalıyken liste durur; kas satırı geçmişini açar', (t) async {
    final f = progressFixture(ProgressCase.trained);
    FocusAccess.debugOverride = false;
    addTearDown(() => FocusAccess.debugOverride = null);
    await open(t, const Scaffold(body: ProgressTab()), profile: f.profile, progress: f.progress);
    await t.scrollUntilVisible(find.byType(MuscleGrid), 300, scrollable: find.byType(Scrollable).first);
    expect(find.byType(FocusFigure), findsNothing);
    final chest = find.descendant(of: find.byType(MuscleGrid), matching: find.text('Göğüs'));
    await t.ensureVisible(chest);
    await t.pump();
    await t.tap(chest);
    await tick(t, 3);
    expect(find.byType(RegionScreen), findsOneWidget);
    await close(t);
  });

  for (final (size, scale, locale) in const [
    (Size(360, 640), 1.0, Locale('de', 'DE')),
    (Size(320, 640), 1.4, Locale('de', 'DE')),
    (Size(360, 780), 1.15, Locale('es', 'ES')),
    (Size(412, 915), 1.0, Locale('en', 'US')),
  ]) {
    testWidgets('taşmaz: $size x$scale ${locale.languageCode}', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      void clean(String at) {
        expect(t.takeException(), isNull, reason: at);
        expect(brokenWords(), isEmpty, reason: at);
        expect(find.textContaining('ev.'), findsNothing, reason: at);
      }

      Future<void> show(Widget child) {
        final f = progressFixture(ProgressCase.trained);
        return open(t, child, profile: f.profile, progress: f.progress, size: size, locale: locale);
      }

      await show(const RegionScreen(region: BodyRegion.triceps));
      clean('geçmiş');
      await show(const MakeSessionScreen(mode: MakerMode.region));
      clean('bölge');
      await show(const Scaffold(body: ProgressTab()));
      if (RegionFigure.fits(t.element(find.byType(ProgressTab)))) {
        await toMap(t);
        await t.tap(label('ev.make.region.quads'.tr()).first);
        await tick(t, 14);
        await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tick(t, 2);
      }
      clean('ilerleme');
      await close(t);
    });
  }
}
