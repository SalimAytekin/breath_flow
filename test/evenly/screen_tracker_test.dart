import 'dart:io';

import 'package:breathe_flow/core/analytics/analytics_privacy.dart';
import 'package:breathe_flow/core/analytics/analytics_service.dart';
import 'package:breathe_flow/evenly/analytics/screen_tracker.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/first_workout.dart';
import 'package:breathe_flow/features/body/ui/programs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Analytics: hangi ekranın ne zaman bildirildiği ve değerlerin türü.
void main() {
  late List<String> screens;
  setUp(() {
    screens = [];
    AnalyticsService.debugSink = (n, p) {
      if (n == 'screen_view') screens.add('${p['screen_name']}');
    };
    ScreenTracker.instance.reset();
    EvPageRoute.onOpened = ScreenTracker.instance.opened;
  });
  tearDown(() {
    AnalyticsService.debugSink = null;
    EvPageRoute.onOpened = null;
  });

  test('açılan her ekranın Analytics adı var, adlar tekil ve kısa', () {
    final opened = <String>{};
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.contains('ai_fitness')) continue;
      final src = f.readAsStringSync();
      for (final m in RegExp(r'EvPageRoute(?:<[^(]*>)?\(\s*builder:\s*\(\w*\)\s*=>\s*(?:const\s+)?([A-Z]\w+)').allMatches(src)) {
        opened.add(m[1]!);
      }
    }
    expect(opened.length, greaterThan(25));
    final known = {for (final t in ScreenTracker.names.keys) '$t'};
    expect(opened.difference(known), {'CoachDevScreen', 'EvPage'}, reason: 'geliştirici ekranı ve hukuki metin dışında yeni ekranı ScreenTracker.names içine ekle');
    final names = ScreenTracker.names.values.toList();
    expect(names.toSet().length, names.length);
    for (final n in names) {
      expect(n, matches(RegExp(r'^[a-z_]{4,30}$')));
    }
  });

  testWidgets('açılınca, geri dönünce ve birkaç ekran birden kapanınca doğru ekran bildirilir', (t) async {
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(MaterialApp(navigatorKey: nav, navigatorObservers: [ScreenTracker.instance], home: const SizedBox()));
    ScreenTracker.instance.tab('body');
    await t.pump();
    // Ekranın kendisi değil yalnız türü önemli: içerik çizilmesin diye doğrudan bildirilir.
    Route<void> page(Type type) {
      var told = false;
      return EvPageRoute<void>(
        builder: (_) => Builder(
          builder: (c) {
            if (!told) ScreenTracker.instance.opened(ModalRoute.of(c)!, type);
            told = true;
            return const SizedBox();
          },
        ),
      );
    }

    nav.currentState!.push(page(ProgramsScreen));
    await t.pumpAndSettle();
    showDialog<void>(context: nav.currentContext!, builder: (_) => const SizedBox());
    await t.pumpAndSettle();
    nav.currentState!.pop(); // pencere: ekran değişmedi
    await t.pumpAndSettle();
    expect(screens, ['body', 'programs']);
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(screens, ['body', 'programs', 'body']);
    nav.currentState!.push(page(ProgramsScreen));
    await t.pumpAndSettle();
    nav.currentState!.push(page(ScreenTracker.names.keys.first));
    await t.pumpAndSettle();
    nav.currentState!.popUntil((r) => r.isFirst);
    await t.pumpAndSettle();
    expect(screens, ['body', 'programs', 'body', 'programs', 'account_gate', 'body']);
  });

  test('sayılar sayı kalır (ortalama alınabilsin), sonsuz değer gönderilmez', () {
    expect(AnalyticsPrivacy.sanitize({'duration_s': 900, 'full': 1, 'kind': 'journey', 'x': double.nan}), {'duration_s': 900, 'full': 1, 'kind': 'journey'});
  });

  test('kaç antrenman yapıldığı yalnız kaba basamak olarak gider; nefes sayılmaz', () async {
    SharedPreferences.setMockInitialValues({});
    final sent = <Object?>[];
    AnalyticsService.debugSink = (n, p) => sent.add(p['workouts_done']);
    final progress = BodyProgress();
    await progress.ready;
    FirstWorkout.reportStage(progress);
    await progress.recordSession(SessionRecord(at: DateTime(2026, 12, 1), title: 'n', seconds: 60, exercises: 1, kind: SessionRecord.kindMind));
    for (var i = 0; i < 6; i++) {
      FirstWorkout.reportStage(progress);
      await progress.recordSession(SessionRecord(at: DateTime(2026, 12, 2 + i), title: 'a', seconds: 600, exercises: 6));
    }
    expect(sent, ['0', '0', '1', '2-4', '2-4', '2-4', '5-9']);
  });
}
