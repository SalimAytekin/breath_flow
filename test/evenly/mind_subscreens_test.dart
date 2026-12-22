// Mind alt ekranlarının davranışı: saat tekerleği, rüya girişinden çıkış ve
// nefes tekniklerinin sahneleri.
import 'dart:io';

import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_scene.dart';
import 'package:breathe_flow/evenly/mind/sleep/dream_journal_screen.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_log_screen.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart' show CupertinoPicker;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _open(WidgetTester t, Widget screen) async {
  await pumpUx(
    t,
    Builder(
      builder: (c) => TextButton(onPressed: () => Navigator.of(c).push(EvPageRoute(builder: (_) => screen)), child: const Text('ana')),
    ),
  );
  await t.pump();
  await t.tap(find.text('ana'));
  await _settle(t);
}

void main() {
  setUpAll(uxSetUpAll);

  testWidgets('saat tekerleği: seçilen saat yazılır, dışarı dokununca değişmez', (t) async {
    await _open(t, const SleepLogScreen());
    expect(find.text('23:00'), findsOneWidget);
    await t.tap(find.text('23:00'));
    await _settle(t);
    expect(find.text('ev.sleep.bedTitle'.tr()), findsOneWidget);
    await t.drag(find.byType(CupertinoPicker).first, const Offset(0, 40));
    await _settle(t);
    await t.tap(find.text('ev.sleep.pick'.tr()));
    await _settle(t);
    expect(find.text('23:00'), findsNothing);
    final shown = t.widgetList<Text>(find.textContaining(RegExp(r'^\d\d:\d\d$'))).map((w) => w.data!).toList();
    expect(shown, contains('07:00'), reason: 'kalkış saati değişmez');

    await t.tap(find.text('07:00'));
    await _settle(t);
    await t.drag(find.byType(CupertinoPicker).first, const Offset(0, 40));
    await t.tapAt(const Offset(200, 20));
    await _settle(t);
    expect(find.text('07:00'), findsOneWidget, reason: 'vazgeçilince eski saat kalır');
  });

  testWidgets('rüya girişi: boşken sormadan çıkar, yazılmışken sorar', (t) async {
    await _open(t, const DreamEntryScreen());
    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(t);
    expect(find.byType(DreamEntryScreen), findsNothing);

    await t.tap(find.text('ana'));
    await _settle(t);
    await t.enterText(find.byType(TextField).first, 'deniz');
    await _settle(t);
    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(t);
    expect(find.text('ev.journal.leaveBody'.tr()), findsOneWidget);
    await t.tap(find.text('ev.custom.keepEditing'.tr()));
    await _settle(t);
    expect(find.text('deniz'), findsOneWidget);
    await t.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(t);
    await t.tap(find.text('ev.custom.discard'.tr()));
    await _settle(t);
    expect(find.byType(DreamEntryScreen), findsNothing);
  });

  test('her nefes tekniğinin sahnesi var ve hepsi aynı orman değil', () {
    final scenes = {for (final e in MindCatalog.exercises()) MindScenes.breath(e.type)};
    expect(scenes.length, greaterThan(2));
    for (final s in scenes) {
      expect(File(s).existsSync(), isTrue, reason: s);
    }
  });
}
