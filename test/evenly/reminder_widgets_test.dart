// Bildirimlerin cümleleri ve takvimin güncel kalması.
import 'dart:async';

import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_reminder.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/coach_message_widgets.dart' show coachStateOf;
import 'package:breathe_flow/features/body/ui/reminder_widgets.dart';
import 'package:breathe_flow/services/notification_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'ux_harness.dart';

/// Telefonda bekleyen bildirimler: kimlik → (başlık, cümle, sekme, an).
final _pending = <int, ({String title, String body, String? tab, DateTime at})>{};

void _mockPhone() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('dexterous.com/flutter/local_notifications'), (c) async {
    final a = c.arguments;
    switch (c.method) {
      case 'initialize':
        return true;
      case 'getNotificationAppLaunchDetails':
        return null;
      case 'cancel':
        _pending.remove((a as Map)['id']);
      case 'zonedSchedule':
        final j = a as Map;
        _pending[j['id'] as int] = (
          title: j['title'] as String,
          body: j['body'] as String,
          tab: j['payload'] as String?,
          at: DateTime.parse('${j['scheduledDateTime']}Z').toLocal(),
        );
    }
    return null;
  });
  m.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (c) async => c.method == 'checkPermissionStatus' ? 1 : {17: 1});
}

void main() {
  setUpAll(() async {
    tzdata.initializeTimeZones();
    await uxSetUpAll();
    FlutterLocalNotificationsPlatform.instance = AndroidFlutterLocalNotificationsPlugin();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _pending.clear();
    resetReminderQueue();
    _mockPhone();
  });

  for (final loc in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
    testWidgets('her türün cümlesi dolu, kısa ve yer tutucusuz ($loc)', (t) async {
      await pumpUx(t, const SizedBox(), locale: loc);
      final unit = 'ev.unit.reps'.tr(args: ['12']);
      for (final f in [
        ReminderFacts(session: 'Üst vücut', minutes: 28, moves: [('Şınav', unit, 'ev.unit.reps'.tr(args: ['10']))]),
        const ReminderFacts(session: 'Üst vücut', minutes: 28),
        const ReminderFacts(),
      ]) {
        for (final k in ReminderKind.values) {
          for (var v = 0; v < 6; v++) {
            final x = ReminderText.of(Reminder(DateTime(2026, 12, 7, 19), k, variant: v, weekDone: 2, weekMinutes: 57), f);
            for (final s in [x.title, x.body]) {
              expect(s, isNotEmpty);
              expect(s, isNot(contains('ev.')), reason: '$k');
              expect(s, isNot(matches(r'[{}]')), reason: s);
              expect(s, isNot(contains('..')), reason: s);
              expect(s, isNot(matches(r'(^|\s)[,.:]')), reason: 'boş değer kalmış: $s');
            }
            // Kilit ekranında kesilmesin.
            expect(x.title.length, lessThanOrEqualTo(45), reason: x.title);
            expect(x.body.length, lessThanOrEqualTo(110), reason: x.body);
          }
        }
      }
      final f = ReminderFacts(session: 'Üst vücut', minutes: 28, moves: [('Şınav', unit, 'x')]);
      Reminder r(ReminderKind k, int v) => Reminder(DateTime(2026), k, variant: v);
      expect(ReminderText.of(r(ReminderKind.train, 0), f).body, contains(unit.replaceAll(RegExp(r'\.$'), '')));
      expect(ReminderText.of(r(ReminderKind.breath, 0), f).tab, EvenlyTabs.mind);
      expect(ReminderText.of(r(ReminderKind.week, 0), f).tab, EvenlyTabs.progress);
      expect(ReminderText.of(r(ReminderKind.train, 0), f).tab, EvenlyTabs.today);
    });
  }

  testWidgets('kayıt eklenince takvim yeniden kurulur: o günün bildirimi silinir', (t) async {
    final now = DateTime.now();
    // Saat 23.59'a kurulur ki test günün her saatinde aynı sonucu versin.
    await const JourneyReminderPrefs(on: true, hour: 23, minute: 59).save();
    final profile = BodyProfile()
      ..onboardingDone = true
      ..daysPerWeek = 7
      ..trainingDays = const [1, 2, 3, 4, 5, 6, 7];
    final progress = BodyProgress(persist: false);
    await t.runAsync(NotificationService.instance.initialize);
    await pumpUx(t, const ReminderKeeper(child: Scaffold()), profile: profile, progress: progress);
    final context = t.element(find.byType(Scaffold));
    await t.runAsync(() => refreshJourneyReminder(context));
    bool today() => _pending.values.any((n) => n.at.day == now.day && n.at.month == now.month);
    expect(today(), isTrue);
    final before = _pending.length;

    Future<void> record(SessionRecord r) async {
      unawaited(progress.recordSession(r));
      await t.pump(const Duration(seconds: 3));
      // Sıra gerçek zamanda kurulmuştu: iki saat de ilerletilir.
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump();
      }
    }

    await record(SessionRecord(at: now, title: 'm', programId: 'desk_break', seconds: 240, exercises: 4));
    expect(today(), isTrue, reason: 'kısa mola antrenmanın yerine geçmez');
    expect(_pending.length, before);
    await record(SessionRecord(at: now, title: 'x', seconds: 1500, exercises: 5));
    expect(today(), isFalse, reason: 'yapılan gün susar');
    expect(_pending.length, before - 1);
  });

  testWidgets('koç kısa mola gününe "bugün tamam" demez', (t) async {
    final now = DateTime.now(), profile = BodyProfile()
      ..onboardingDone = true
      ..daysPerWeek = 3;
    final progress = BodyProgress(persist: false)
      ..activeProgramId = BodyProgress.journeyId
      ..journeyAt = now.subtract(const Duration(days: 1))
      ..history.add(SessionRecord(at: now, title: 'm', programId: 'desk_break', seconds: 240, exercises: 4));
    await pumpUx(t, const Scaffold(), profile: profile, progress: progress);
    final context = t.element(find.byType(Scaffold));
    expect(coachStateOf(context).sessionToday, isFalse);
    expect(coachStateOf(context).sessionsThisWeek, 0);
    progress.history.insert(0, SessionRecord(at: now, title: 'x', seconds: 1500, exercises: 5));
    expect(coachStateOf(context).sessionToday, isTrue);
    expect(coachStateOf(context).sessionsThisWeek, 1);
  });

  testWidgets('kapatınca bekleyen bildirim kalmaz; arada gelen yenileme geri açmaz', (t) async {
    await const JourneyReminderPrefs(on: true, hour: 23, minute: 59).save();
    await t.runAsync(NotificationService.instance.initialize);
    await pumpUx(t, const Scaffold(), profile: BodyProfile()..onboardingDone = true);
    final context = t.element(find.byType(Scaffold));
    await t.runAsync(() async {
      await refreshJourneyReminder(context);
      expect(_pending, isNotEmpty);
      final off = applyJourneyReminder(context, const JourneyReminderPrefs());
      final again = refreshJourneyReminder(context);
      await Future.wait([off, again]);
    });
    expect(_pending, isEmpty);
    expect((await JourneyReminderPrefs.load()).on, isFalse);
  });

  testWidgets('cümledeki sayılar sıradaki antrenmanın hareketlerinden ve kişinin kayıtlarından', (t) async {
    final profile = BodyProfile()
      ..onboardingDone = true
      ..equipment = {};
    final progress = BodyProgress(persist: false);
    progress.screening = 'clear';
    await t.runAsync(progress.startJourney);
    await pumpUx(t, const Scaffold(), profile: profile, progress: progress);
    final context = t.element(find.byType(Scaffold));
    final empty = ReminderFacts.of(context);
    final session = buildJourneySession(context);
    expect(empty.session, isNotNull);
    expect(empty.session, isNot(contains('(')));
    expect(empty.minutes, session.totalMinutes);
    expect(empty.moves, isEmpty, reason: 'yapılmamış hareket için sayı uydurulmaz');

    final e = session.items.firstWhere((i) => i.block == BlockKind.main && !isGuided(i.exercise) && i.dosage.type == DosageType.reps).exercise;
    ExerciseLog log(int day, int reps) => ExerciseLog(
      exerciseId: e.id, at: DateTime(2026, 12, day), index: 0, setsPlanned: 1, setsDone: 1, //
      target: reps, done: reps, timed: false, sets: [SetResult(reps)],
    );
    await t.runAsync(() => progress.recordExerciseLogs([log(1, 14), log(3, 12)]));
    if (!context.mounted) return;
    final f = ReminderFacts.of(context);
    expect(f.moves, [(e.name.of('tr'), '14 tekrar', '12 tekrar')]);
  });

  testWidgets('kilitli antrenmana çağrılmaz', (t) async {
    final progress = BodyProgress(persist: false);
    progress.screening = 'clear';
    await t.runAsync(progress.startJourney);
    for (var i = 0; i < 40; i++) {
      final at = DateTime(2026, 10, 1 + i);
      await t.runAsync(() => progress.recordSession(SessionRecord(at: at, title: 'x', programId: BodyProgress.journeyId, sessionIndex: i, seconds: 1500, exercises: 5)));
    }
    await pumpUx(t, const Scaffold(), profile: BodyProfile()..onboardingDone = true, progress: progress);
    final context = t.element(find.byType(Scaffold));
    expect(journeySessionOpen(context), isFalse);
    expect(ReminderFacts.of(context).session, isNull);
  });
}
