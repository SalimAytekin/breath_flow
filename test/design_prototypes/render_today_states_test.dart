import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../evenly/today_fixtures.dart';
import 'proto_harness.dart';

/// Gerçek Bugün ekranının bütün durumları. `PROTO_WRITE=1 OUT=<klasör>` ile
/// görüntü yazar; `ONLY=planned,rest` ile daraltılır.
Widget _shell(Widget child, int tab) => EvenlyShellScope(
  currentTab: tab,
  goTab: (_) {},
  openProfile: () {},
  child: Scaffold(
    backgroundColor: EvenlyColors.background,
    extendBody: Platform.environment['OLD'] != '1',
    body: child,
    bottomNavigationBar: EvenlyNavBar(currentIndex: tab, onTap: (_) {}),
  ),
);

void main() {
  final only = Platform.environment['ONLY']?.split(',');
  setUpAll(() async {
    await protoSetUpAll();
    outDir = Directory(Platform.environment['OUT'] ?? 'docs/review/liquid_glass');
  });

  for (final c in TodayCase.values) {
    if (!c.possibleToday || (only != null && !only.contains(c.name))) continue;
    testWidgets('today ${c.name}', (t) async {
      debugDisableShadows = false;
      try {
        final f = todayFixture(c);
        SharedPreferences.setMockInitialValues({if (f.resume != null) ResumeStore.prefKey: jsonEncode(f.resume!.toJson())});
        ResumeStore.instance.debugReset();
        await t.runAsync(() => ResumeStore.instance.load());
        await captureBoth(
          t,
          () => _shell(const TodayTab(), EvenlyTabs.today),
          ProtoState.first,
          c.name,
          data: () {
            final f = todayFixture(c);
            return (f.profile, f.progress);
          },
        );
        expect(t.takeException(), isNull);
      } finally {
        debugDisableShadows = true;
      }
    });
  }
  // Dar ekran + büyük yazı (`ONLY=stress`): gözle kontrol için.
  if (only != null && only.contains('stress')) {
    for (final (c, l) in [
      (TodayCase.planned, 'tr'),
      (TodayCase.planned, 'de'),
      (TodayCase.checkpoint, 'en'),
      (TodayCase.resume, 'de'),
      (TodayCase.completed, 'es'),
      (TodayCase.onboarding, 'es'),
    ]) {
      testWidgets('stress ${c.name} $l', (t) async {
        t.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final locale =
            {'tr': const Locale('tr', 'TR'), 'en': const Locale('en', 'US'), 'de': const Locale('de', 'DE'), 'es': const Locale('es', 'ES')}[l]!;
        if (c == TodayCase.resume) {
          SharedPreferences.setMockInitialValues({ResumeStore.prefKey: jsonEncode(todayFixture(c).resume!.toJson())});
          ResumeStore.instance.debugReset();
          await t.runAsync(() => ResumeStore.instance.load());
        } else {
          ResumeStore.instance.debugReset();
          SharedPreferences.setMockInitialValues({});
        }
        await pumpProto(
          t,
          _shell(const TodayTab(), 0),
          ProtoState.first,
          size: const Size(320, 1000),
          locale: locale,
          data: () {
            final f = todayFixture(c);
            return (f.profile, f.progress);
          },
        );
        await capture(t, 'stress_${c.name}_$l');
        expect(t.takeException(), isNull);
      });
    }
  }
  // Sadeleştirilmiş kademeler ve hareket kareleri (`ONLY=extra`).
  if (only != null && only.contains('extra')) {
    for (final q in ['lite', 'contrast']) {
      testWidgets('kademe $q', (t) async {
        GlassPerformance.instance.value = q == 'lite';
        addTearDown(() => GlassPerformance.instance.value = false);
        await pumpProto(
          t,
          Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(highContrast: q == 'contrast'), child: _shell(const TodayTab(), 0))),
          ProtoState.first,
          data: () {
            final f = todayFixture(TodayCase.planned);
            return (f.profile, f.progress);
          },
        );
        await capture(t, 'tier_$q');
      });
    }
    testWidgets('hareket: menü ve gün', (t) async {
      final tab = ValueNotifier(0);
      final f = todayFixture(TodayCase.planned);
      await pumpProto(
        t,
        ValueListenableBuilder(valueListenable: tab, builder: (_, i, __) => _shell(const TodayTab(), i)),
        ProtoState.first,
        data: () => (f.profile, f.progress),
      );
      tab.value = 2;
      await t.pump();
      for (final (i, ms) in [0, 70, 70, 100, 260].indexed) {
        await t.pump(Duration(milliseconds: ms));
        await capture(t, 'move_nav_$i');
      }
      tab.value = 0;
      await t.pump(const Duration(seconds: 1));
      f.progress.history.insert(
        0,
        SessionRecord(at: DateTime.now(), title: 'x', programId: BodyProgress.journeyId, sessionIndex: 13, seconds: 900, exercises: 6),
      );
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      f.progress.notifyListeners();
      await t.pump();
      for (final (i, ms) in [0, 110, 150, 130, 300].indexed) {
        await t.pump(Duration(milliseconds: ms));
        await capture(t, 'move_day_$i');
      }
    });
  }
  for (final (name, tab, w) in [
    ('tab_body', EvenlyTabs.body, const BodyTab()),
    ('tab_mind', EvenlyTabs.mind, const MindTab()),
    ('tab_progress', EvenlyTabs.progress, const ProgressTab()),
  ]) {
    if (only != null && !only.contains(name)) continue;
    testWidgets(name, (t) async {
      await captureBoth(t, () => _shell(w, tab), ProtoState.journey, name);
      expect(t.takeException(), isNull);
    });
  }
}
