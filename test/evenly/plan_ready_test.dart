// "Planın hazır": gösterilen her şey motorun kurduğu seanstan gelir ve
// "Başla"dan sonra açılan seansla aynıdır; sağlık engelinde antrenman sunulmaz.
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/first_session.dart';
import 'package:breathe_flow/features/body/application/journey_reminder.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/screening.dart';
import 'package:breathe_flow/features/body/domain/plan_reasons.dart';
import 'package:breathe_flow/features/body/domain/session_options.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/body_info_screen.dart';
import 'package:breathe_flow/features/body/ui/reminder_widgets.dart';
import 'package:breathe_flow/features/body/ui/exercise_media.dart';
import 'package:breathe_flow/features/body/ui/plan_ready_view.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding_helpers.dart';
import 'ux_harness.dart';

PlanReadyData _data(WidgetTester t) => t.widget<PlanReadyView>(find.byType(PlanReadyView)).data;

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    CoachLauncher.debugPlatform = 'android';
  });
  tearDownAll(() => CoachLauncher.debugPlatform = null);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FirstSession.openOnHome = false;
  });

  testWidgets('hareket içeriği gelmeden plan 0 hareketle gösterilmez, başlatma kapalı kalır', (t) async {
    final loaded = uxContent;
    final pending = BodyContent.pending();
    uxContent = pending;
    addTearDown(() => uxContent = loaded);
    final profile = BodyProfile(), progress = BodyProgress(persist: false);
    await pumpOnboarding(t, profile: profile, progress: progress);
    await toPlan(t);
    expect(find.byType(PlanReadyView), findsNothing);
    expect(mainButton(t).onPressed, isNull);
    pending.debugFill(loaded.exerciseList, loaded.programs);
    await settleOnb(t);
    final d = _data(t);
    expect(d.moves, isNotEmpty);
    expect(d.first.totalMinutes, greaterThan(1));
    expect(mainButton(t).onPressed, isNotNull);
    await closeOnb(t);
  });

  testWidgets('ana ekran kurulduğu anda ilk antrenman isteği ve yolculuk hazırdır', (t) async {
    final profile = BodyProfile(), progress = BodyProgress(persist: false), prefs = FakePrefs();
    await pumpOnboarding(t, profile: profile, progress: progress, prefs: prefs);
    await toPlan(t);
    // Ana ekran "tanışma bitti" bildirimiyle kurulur; o an ne gördüğü kaydedilir.
    bool? flag, screened;
    profile.addListener(() {
      if (profile.onboardingDone && flag == null) {
        flag = FirstSession.openOnHome;
        screened = progress.screening != null;
      }
    });
    await t.runAsync(() async {
      mainButton(t).onPressed!();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    expect(flag, isTrue);
    expect(screened, isTrue);
    expect(prefs.first, isFalse);
    FirstSession.openOnHome = false;
    await closeOnb(t);
  });

  testWidgets('gösterilen seans, başlayınca açılan seansın aynısı', (t) async {
    final profile = BodyProfile(), progress = BodyProgress(persist: false), prefs = FakePrefs();
    await pumpOnboarding(t, profile: profile, progress: progress, prefs: prefs);
    await toPlan(t, goals: ['buildMuscle', 'posture'], exp: 'returning', days: 4, gear: ['dumbbell'], prefs: ['kneeFriendly']);
    final d = _data(t);
    expect(d.moves, isNotEmpty);
    expect(find.textContaining('${d.first.totalMinutes}'), findsWidgets);
    expect(find.byType(ExerciseMedia), findsWidgets);
    expect(t.widgetList<ExerciseMedia>(find.byType(ExerciseMedia)).map((m) => m.exercise.id).toList(), d.moves.map((e) => e.id).toList());

    final ctx = t.element(find.byType(PlanReadyView));
    expect(profile.onboardingDone, isFalse, reason: 'başlamadan plan kaydedilmez');
    await t.runAsync(() async {
      mainButton(t).onPressed!();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    expect(profile.onboardingDone, isTrue);
    expect(prefs.first, isFalse);
    expect(FirstSession.take(), isTrue);
    expect(FirstSession.take(), isFalse, reason: 'bir kez açılır');
    // Ölçü sorulmadı: hiçbir varsayım kaydedilmedi.
    expect([profile.weightKg, profile.heightCm, profile.birthYear, profile.sex, profile.targetWeightKg], everyElement(isNull));
    expect(profile.weightLog, isEmpty);
    expect(await JourneyReminderPrefs.asked(), isFalse, reason: 'bildirim izni tanışmada istenmez');
    final real = buildJourneySession(ctx);
    expect(sessionSignature(real), sessionSignature(d.first));
    expect(real.totalMinutes, d.first.totalMinutes);
    await closeOnb(t);
  });

  testWidgets('sağlık engeli: açıkça yazar, antrenman düğmesi ve hareketler yok', (t) async {
    final profile = BodyProfile(), progress = BodyProgress(persist: false);
    await pumpOnboarding(t, profile: profile, progress: progress);
    final q = ScreeningQ.values.firstWhere((q) => evaluateScreening({q}).blocksSessions);
    await toPlan(t, yes: q.name);
    expect(find.text('ev.screen.blocked'.tr()), findsOneWidget);
    expect(find.byType(ExerciseMedia), findsNothing);
    expect(find.text('ev.plan.start'.tr()), findsNothing);
    expect(mainButton(t).label, 'ev.plan.open'.tr());
    await t.runAsync(() async {
      mainButton(t).onPressed!();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    expect(FirstSession.openOnHome, isFalse);
    expect(progress.screening, ScreeningResult.needsClearance.name);
    await closeOnb(t);
  });

  testWidgets('evdeki ağırlıklar kendi adımında: cevap profile yazılır, ağırlık yoksa adım gelmez', (t) async {
    for (final (gear, home, bar, kgs, kept) in const [
      (['dumbbell'], 'adjust', null, (2.0, 20.0, 19), null),
      (['dumbbell', 'barbell'], 'fixed', '20 kg', (5.0, 5.0, 1), 20.0),
    ]) {
      SharedPreferences.setMockInitialValues({});
      final profile = BodyProfile(), ev = captureEvents();
      await pumpOnboarding(t, profile: profile, progress: BodyProgress(persist: false));
      await toPlan(t, goals: ['buildMuscle'], gear: gear, home: home, bar: bar);
      expect(ev.map((e) => e.$2['step_id']), contains('home_weights'));
      expect(profile.dumbbells, isNull, reason: 'bitmeden kaydedilmez');
      await t.runAsync(() async {
        mainButton(t).onPressed!();
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      expect((profile.dumbbells!.first, profile.dumbbells!.last, profile.dumbbells!.length), kgs);
      expect(profile.barKg, kept);
      await closeOnb(t);
    }
    SharedPreferences.setMockInitialValues({});
    final ev = captureEvents();
    await pumpOnboarding(t, profile: BodyProfile(), progress: BodyProgress(persist: false));
    await toPlan(t, gear: ['band']);
    expect(ev.map((e) => e.$2['step_id']), isNot(contains('home_weights')));
    await closeOnb(t);
  });

  testWidgets('Analytics: yalnız adım ve yön; hiçbir cevap gitmez', (t) async {
    final ev = captureEvents();
    await pumpOnboarding(t, profile: BodyProfile(), progress: BodyProgress(persist: false));
    final q = ScreeningQ.values.firstWhere((q) => evaluateScreening({q}).blocksSessions);
    await toPlan(t, goals: ['loseWeight'], gear: ['band'], yes: q.name, focus: ['chest']);
    await t.tap(find.text('ev.plan.full'.tr()));
    await settleOnb(t);
    final names = ev.map((e) => e.$1).toList();
    expect(names.where((n) => n == 'onboarding_step').length, 8);
    expect(names, containsAll(['onboarding_plan_ready', 'onboarding_plan_full']));
    for (final (n, p) in ev.where((e) => e.$1.startsWith('onboarding'))) {
      expect(p.keys.toSet().difference({'step', 'of', 'step_id', 'dir', 'start_now'}), isEmpty, reason: n);
      expect('$p', isNot(matches(RegExp('loseWeight|band|newcomer|clear|chest|${q.name}'))));
    }
    await closeOnb(t);
  });

  for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
    testWidgets('plan ekranı ve planın tamamı taşmaz: $l', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpOnboarding(t, profile: BodyProfile(), progress: BodyProgress(persist: false), size: const Size(320, 640), locale: l);
      expect(t.takeException(), isNull, reason: 'karşılama');
      await toPlan(t, goals: ['loseWeight', 'conditioning'], days: 5, gear: ['dumbbell', 'barbell', 'band'], prefs: ['kneeFriendly', 'noFloor']);
      for (var i = 0; i < 10; i++) {
        await t.drag(find.byType(PlanReadyView), const Offset(0, -350));
        await t.pump(const Duration(milliseconds: 200));
        expect(t.takeException(), isNull);
        expect(find.textContaining(RegExp(r'\bev\.[a-z]')), findsNothing);
      }
      await t.tap(find.text('ev.plan.full'.tr()));
      await settleOnb(t);
      expect(find.byType(FullPlanScreen), findsOneWidget);
      expect(t.takeException(), isNull);
      await closeOnb(t);
    });
  }

  testWidgets('cevap satırları gerçek seansla tutar', (t) async {
    late BuildContext ctx;
    await pumpUx(t, Builder(builder: (c) => (ctx = c, const SizedBox()).$2), progress: BodyProgress(persist: false));
    var checked = 0;
    for (final goal in Goal.values) {
      for (final exp in Experience.values) {
        final p =
            BodyProfile()
              ..goals = [goal]
              ..experience = exp
              ..minutes = 20
              ..daysPerWeek = 3
              ..equipment = {Equipment.dumbbell, Equipment.barbell}
              ..preferences = {MovementPreference.noFloor, MovementPreference.noJumping};
        final d = PlanReadyData.of(ctx, user: journeyUserOf(p), screening: ScreeningResult.clear, weekdays: const [1, 3, 5]);
        final ex = {for (final i in d.first.items) i.exercise.id: i.exercise}.values;
        for (final r in d.reasons) {
          checked++;
          switch (r.why) {
            case PlanWhy.gear:
              expect(r.count, ex.where((e) => e.equipment.contains(r.gear)).length);
              expect(r.count, greaterThan(0), reason: 'kullanılmayan ekipman için söz verilmez');
            case PlanWhy.preference when r.count == 0:
              expect(ex.any((e) => e.avoidFor.contains(r.pref)), isFalse);
            case PlanWhy.time:
              expect(r.count, d.first.totalMinutes);
            case PlanWhy.careful:
              fail('sağlık engeli yokken temkinli satırı çıkmaz');
            default:
          }
        }
        expect(d.firstCheckWeek, greaterThan(0));
        expect(d.plan.isCheckpointWeek(d.firstCheckWeek), isTrue);
      }
    }
    expect(checked, greaterThan(50));
  });

  testWidgets('hatırlatma ilk sonuçta sorulur; "Şimdi değil" bir daha sormaz', (t) async {
    Future<void> open() async {
      await pumpUx(t, const Scaffold(body: ReminderOffer()), profile: BodyProfile()..onboardingDone = true);
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settleOnb(t);
    }

    await open();
    expect(find.text('ev.reminder.ask'.tr()), findsOneWidget);
    await t.runAsync(() async {
      t.widget<EvChip>(find.widgetWithText(EvChip, 'ev.reminder.later'.tr())).onTap!();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await settleOnb(t);
    expect(find.text('ev.reminder.ask'.tr()), findsNothing);
    expect((await JourneyReminderPrefs.load()).on, isFalse);
    await t.pumpWidget(const SizedBox());
    await open();
    expect(find.text('ev.reminder.ask'.tr()), findsNothing);
  });

  testWidgets('vücut bilgileri: yalnız dokunulan alan kaydedilir', (t) async {
    final p = BodyProfile()..onboardingDone = true;
    await pumpUx(t, const BodyInfoScreen(), profile: p, size: const Size(412, 1200));
    expect(find.text('ev.bodyInfo.empty'.tr()), findsNWidgets(3));
    expect(mainButton(t).onPressed, isNull);
    await t.tap(find.byTooltip('+1').at(1));
    await t.pump();
    await t.runAsync(() async {
      mainButton(t).onPressed!();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    expect(p.heightCm, 168);
    expect([p.weightKg, p.birthYear, p.sex], everyElement(isNull));
    expect(p.weightLog, isEmpty);
  });
}
