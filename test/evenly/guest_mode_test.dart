// Hesapsız ilk antrenman: ilk tam antrenman hesap istemez, ikincisi ister;
// sonuçta yalnız ertelenebilir hesap önerisi çıkar, Premium üstüne binmez.
// Mind, kütüphane ve kısa molalar hesap istemez; sayaç çıkışta silinmez.
import 'dart:async';

import 'package:breathe_flow/core/analytics/analytics_service.dart';
import 'package:breathe_flow/evenly/account/account_gate_screen.dart';
import 'package:breathe_flow/evenly/account/guest_mode.dart';
import 'package:breathe_flow/evenly/premium/evenly_paywall.dart';
import 'package:breathe_flow/evenly/premium/intro_paywall.dart';
import 'package:breathe_flow/evenly/profile/evenly_profile_screen.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/first_workout.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/providers/auth_provider.dart';
import 'package:breathe_flow/providers/premium_provider.dart';
import 'package:breathe_flow/services/payment_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

class _Auth extends ChangeNotifier implements AuthProvider {
  bool signedIn;
  bool ok;
  bool fresh;
  _Auth({this.signedIn = false, this.ok = true, this.fresh = true});
  @override
  bool get isSignedIn => signedIn;
  @override
  bool get isAuthenticated => signedIn;
  @override
  bool get isLoading => false;
  @override
  bool get isGoogleOnly => false;
  @override
  bool get isNewAccount => fresh;
  Future<bool> _in() async {
    signedIn = ok;
    return ok;
  }

  @override
  Future<bool> signUpWithEmail(String email, String password, {String? displayName}) => _in();
  @override
  Future<bool> signInWithEmail(String email, String password) => _in();
  @override
  Future<bool> signInWithGoogle() => _in();
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Prem extends ChangeNotifier implements PremiumProvider {
  @override
  bool get isPremiumUser => false;
  @override
  bool get isTestMode => false;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

final _events = <(String, Map<String, String>)>[];
List<String> get _names => [for (final e in _events) e.$1];

BuiltSession _session(int n, {String? programId = BodyProgress.journeyId}) => BuiltSession(
  programId: programId,
  sessionIndex: 0,
  title: const LText({'tr': 'Deneme', 'en': 'Trial'}),
  items: [
    for (final e in uxContent.exerciseList.where((e) => !e.isBreathing).take(n))
      BuiltItem(exercise: e, block: BlockKind.main, sets: 1, dosage: e.dosage, restSeconds: 10),
  ],
);

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    runZonedGuarded(() => PaymentService.instance, (_, __) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ResumeStore.instance.debugReset();
    IntroPaywall.accountStepSeen = false;
    _events.clear();
    AnalyticsService.debugSink = (e, p) => _events.add((e, p));
  });
  tearDown(() => AnalyticsService.debugSink = null);

  /// Kök ekran + üstüne [push] edilen ekran.
  Future<BuildContext> root(
    WidgetTester t,
    _Auth auth, {
    Widget? push,
    BodyProgress? progress,
    Locale locale = const Locale('tr', 'TR'),
    Size size = const Size(412, 915),
  }) async {
    late BuildContext ctx;
    // Rotalar da görsün diye sağlayıcılar MaterialApp'in üstünde olmalı.
    await pumpUx(
      t,
      Builder(
        builder: (c) {
          ctx = c;
          return const Scaffold(body: Text('kök'));
        },
      ),
      progress: progress,
      locale: locale,
      size: size,
      extra: [ChangeNotifierProvider<AuthProvider>.value(value: auth), ChangeNotifierProvider<PremiumProvider>(create: (_) => _Prem())],
    );
    if (push != null) {
      Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => push));
      await _settle(t);
    }
    return ctx;
  }

  testWidgets('hangi başlatma hesap ister', (t) async {
    final ctx = await root(t, _Auth());
    final full = _session(6);
    expect(await t.runAsync(() => GuestMode.mayStart(ctx, full)), isTrue, reason: 'ilk antrenman hesapsız');
    await t.runAsync(GuestMode.record);
    final breakP = uxContent.programs.firstWhere((p) => !p.isPlan);
    final planP = uxContent.programs.firstWhere((p) => p.isPlan);
    expect(await t.runAsync(() => GuestMode.mayStart(ctx, _session(1, programId: null))), isTrue, reason: 'kütüphanede tek hareket');
    expect(await t.runAsync(() => GuestMode.mayStart(ctx, _session(6, programId: breakP.id))), isTrue, reason: 'kısa mola');
    expect(GuestMode.isWorkout(ctx, _session(6, programId: planP.id)), isTrue);
    expect(GuestMode.isWorkout(ctx, _session(6, programId: null)), isTrue, reason: 'özel seans');

    bool? started;
    unawaited(GuestMode.mayStart(ctx, full).then((v) => started = v));
    await _settle(t);
    expect(find.text('ev.account.nextTitle'.tr()), findsOneWidget);
    await _tapLater(t);
    expect(started, isFalse, reason: 'ertelenirse antrenman başlamaz');
    expect(find.text('kök'), findsOneWidget);
    expect(_names, containsAllInOrder(['account_prompt_shown', 'account_prompt_postponed']));
    expect(_events.firstWhere((e) => e.$1 == 'account_prompt_postponed').$2, {'source': 'next_workout'});
  });

  testWidgets('hesabı olan kullanıcıya hiçbir şey sorulmaz', (t) async {
    final ctx = await root(t, _Auth(signedIn: true));
    await t.runAsync(GuestMode.record);
    await t.runAsync(GuestMode.record);
    expect(await t.runAsync(() => GuestMode.mayStart(ctx, _session(6))), isTrue);
  });

  testWidgets('ilk sonuç: yalnız hesap önerilir, erteleyince ana ekrana dönülür', (t) async {
    final progress = BodyProgress(persist: false);
    await root(t, _Auth(), progress: progress, push: SessionSummaryScreen(session: _session(4), seconds: 600, workSeconds: 400, completedItems: 4));
    expect(await t.runAsync(GuestMode.done), 1);
    expect(progress.history.length, 1, reason: 'sonuç hesap beklemeden kaydedildi');
    await _tapDone(t);
    expect(find.byType(AccountGateScreen), findsOneWidget);
    expect(find.text('ev.account.saveTitle'.tr()), findsOneWidget);
    expect(find.byType(EvenlyPaywall), findsNothing);
    await _tapLater(t);
    await _settle(t);
    expect(find.byType(EvenlyPaywall), findsNothing, reason: 'hesaptan sonra Premium üstüne binmez');
    expect(find.text('kök'), findsOneWidget);
    expect(progress.history.length, 1);
    final p = await SharedPreferences.getInstance();
    expect(p.getBool(IntroPaywall.shownKey), isNull, reason: 'Premium tanıtımı harcanmadı');
  });

  testWidgets('yarım bırakılan antrenman hakkı harcamaz, hesap önermez', (t) async {
    await root(t, _Auth(), push: SessionSummaryScreen(session: _session(5), seconds: 300, workSeconds: 200, completedItems: 2));
    expect(await t.runAsync(GuestMode.done), 0);
    await _tapDone(t);
    expect(find.byType(AccountGateScreen), findsNothing);
  });

  testWidgets('Premium tanıtımı: misafire ve hesap adımının ardından açılmaz, sonraki açılışta çıkar', (t) async {
    await t.runAsync(IntroPaywall.markFirstFullResult);
    final auth = _Auth();
    final ctx = await root(t, auth);
    await t.runAsync(() => IntroPaywall.maybeShow(ctx, atLaunch: true));
    await _settle(t);
    expect(find.byType(EvenlyPaywall), findsNothing);
    auth.signedIn = true;
    IntroPaywall.accountStepSeen = true;
    await t.runAsync(() => IntroPaywall.maybeShow(ctx, atLaunch: true));
    await _settle(t);
    expect(find.byType(EvenlyPaywall), findsNothing);
    IntroPaywall.accountStepSeen = false; // uygulama yeniden açıldı
    unawaited(IntroPaywall.maybeShow(ctx, atLaunch: true));
    await _settle(t);
    final e = t.takeException();
    if (e != null && !'$e'.contains('in_app_purchase')) fail('$e');
    expect(find.byType(EvenlyPaywall), findsOneWidget);
  });

  testWidgets('hesap açma, giriş ve erteleme ayrı olaylar; e-posta gönderilmez', (t) async {
    Future<void> submit(_Auth auth, {required bool signup}) async {
      _events.clear();
      await root(t, auth, push: const AccountGateScreen(prompt: AccountPrompt.firstResult));
      if (!signup) {
        await t.tap(find.text('ev.account.loginTab'.tr()));
        await t.pump();
      }
      await t.enterText(find.byType(TextField).first, 'deniz@example.com');
      await t.enterText(find.byType(TextField).last, 'gizli123');
      if (signup) {
        await t.ensureVisible(find.byType(Checkbox).first);
        await t.pump();
        await t.tap(find.byType(Checkbox).first);
        await t.pump();
      }
      final b = find.widgetWithText(EvButton, (signup ? 'ev.account.submitSignup' : 'ev.account.submitLogin').tr());
      await t.ensureVisible(b);
      await t.pump();
      await t.tap(b);
      await _settle(t);
    }

    await submit(_Auth(), signup: true);
    expect(_names, contains('account_created'));
    expect(_names, isNot(contains('account_prompt_postponed')), reason: 'ekran başarıyla kapandı');
    expect(_events.firstWhere((e) => e.$1 == 'account_created').$2, {'method': 'email', 'source': 'first_result'});
    expect('$_events', isNot(contains('deniz')));
    expect('$_events', isNot(contains('gizli')));
    await submit(_Auth(), signup: false);
    expect(_names, isNot(contains('account_created')));
    await submit(_Auth(ok: false), signup: true);
    expect(_names, contains('auth_failed'));
    expect(_names, isNot(contains('account_created')));
  });

  test('ilk antrenman hunisi: başladı, erken bitti, tamamlandı; her biri doğru sayıda', () async {
    final p = BodyProgress(persist: false);
    await FirstWorkout.ended(p, full: true, seconds: 5, guest: true);
    expect(_events, isEmpty, reason: 'başlamadan bitmez');
    await FirstWorkout.started(p, guest: true);
    await FirstWorkout.started(p, guest: true);
    await FirstWorkout.ended(p, full: false, seconds: 60, guest: true);
    await FirstWorkout.ended(p, full: true, seconds: 900, guest: true);
    await FirstWorkout.ended(p, full: true, seconds: 900, guest: true);
    expect(_names, ['first_workout_start', 'first_workout_early_finish', 'first_workout_complete']);
    expect(_events.last.$2, {'duration_s': '900', 'guest': '1'});
  });

  test('daha önce antrenman yapmış kullanıcı ilk antrenman sayılmaz', () async {
    final p = BodyProgress(persist: false);
    await p.recordSession(
      SessionRecord(at: DateTime(2026, 12, 1), title: 'x', programId: BodyProgress.journeyId, sessionIndex: 0, seconds: 900, exercises: 6),
    );
    await FirstWorkout.started(p, guest: false);
    expect(_events, isEmpty);
  });

  for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
    testWidgets('${l.languageCode}: hesap önerisi ve misafir profili küçük ekranda taşmaz', (t) async {
      for (final p in AccountPrompt.values) {
        await root(t, _Auth(), push: AccountGateScreen(prompt: p), locale: l, size: const Size(320, 640));
        expect(t.takeException(), isNull, reason: p.id);
        await t.scrollUntilVisible(find.text('ev.account.later'.tr()), 200, scrollable: find.byType(Scrollable).first);
        expect(t.takeException(), isNull, reason: p.id);
      }
      await root(t, _Auth(), push: const EvenlyProfileScreen(), locale: l, size: const Size(320, 640));
      expect(t.takeException(), isNull);
      expect(find.text('ev.account.guestTitle'.tr()), findsOneWidget);
      await t.scrollUntilVisible(find.text('ev.pay.restore'.tr()), 300, scrollable: find.byType(Scrollable).first);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await t.pump();
      expect(find.text('ev.profile.logout'.tr(), skipOffstage: false), findsNothing);
      expect(find.text('ev.profile.delete'.tr(), skipOffstage: false), findsNothing);
      expect(t.takeException(), isNull);
    });
  }
}

Future<void> _settle(WidgetTester t) async {
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 250));
  }
}

Future<void> _tapLater(WidgetTester t) async {
  final f = find.text('ev.account.later'.tr());
  await t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await _settle(t);
}

Future<void> _tapDone(WidgetTester t) async {
  final f = find.widgetWithText(EvButton, 'ev.summary.done'.tr());
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await _settle(t);
}
