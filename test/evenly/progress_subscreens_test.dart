// İlerleme alt ekranları: rozet penceresi, seans ayrıntısı ve test satırlarının
// gerçek değerleri (gerileme dahil) göstermesi.
import 'package:breathe_flow/evenly/progress/history_screen.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/gains_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(uxSetUpAll);

  testWidgets('test satırı başlangıcı ve bugünü yazar; gerileme gizlenmez', (t) async {
    await pumpUx(
      t,
      const Column(
        children: [
          CheckResultRow(test: CheckTest.plank, value: 45, delta: CheckDelta(CheckTest.plank, 30, 45)),
          CheckResultRow(test: CheckTest.sitToStand, value: 7, delta: CheckDelta(CheckTest.sitToStand, 9, 7)),
          CheckResultRow(test: CheckTest.ytw, value: 6),
        ],
      ),
    );
    expect(find.text('30 sn → 45 sn'), findsOneWidget);
    expect(find.text('9 tekrar → 7 tekrar'), findsOneWidget);
    expect(find.text('ev.check.lower'.tr()), findsOneWidget);
    expect(find.text('6 tekrar'), findsOneWidget, reason: 'karşılaştırma yoksa yalnız değer');
  });

  testWidgets('rozete dokununca koşulu ve gerçek ilerlemesi açılır', (t) async {
    await pumpUx(t, const BadgesScreen());
    await _settle(t);
    final name = 'ev.badge.ten'.tr();
    await t.ensureVisible(find.text(name));
    await t.tap(find.text(name));
    await _settle(t);
    expect(find.text(name), findsNWidgets(2));
    expect(find.text('ev.badge.tenSub'.tr()), findsNWidgets(2));
  });

  testWidgets('seans ayrıntısı: kalori kilitliyse yazılmaz, yarım seans söylenir', (t) async {
    final r = SessionRecord(at: DateTime(2026, 5, 4, 18), title: 'Alt vücut', seconds: 900, exercises: 6, kcal: 80, full: false);
    await pumpUx(t, Builder(builder: (c) => TextButton(onPressed: () => showSessionSheet(c, r), child: const Text('aç'))));
    await t.tap(find.text('aç'));
    await _settle(t);
    expect(find.text('Alt vücut'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('ev.history.detailPartial'.tr()), findsOneWidget);
    expect(find.text('ev.history.detailEnergy'.tr()), findsNothing);
  });
}
