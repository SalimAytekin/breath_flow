import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/ui/coach_result_screen.dart';
import 'package:breathe_flow/utils/locale_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// F12: kamera sonucu ekranı. Yüzde dile göre, kutular eşit yükseklikte,
/// "düşük güven" yerine sade ifade.
void main() {
  setUpAll(uxSetUpAll);

  MovementSummary summary({int partials = 2}) => MovementSummary(
        specId: 'squat',
        reps: 8,
        partialAttempts: partials,
        durationMs: 64000,
        activeMs: 60000,
        trackingCoverage: 0.92,
        repRecords: const [],
        faultCounts: const {'chestUp': 3, 'heelsDown': 1},
        lowConfidenceFaults: const {'heelsDown'},
        romMetric: 'knee',
        romValues: const [72, 80, 78],
      );

  Widget screen({int partials = 2}) =>
      CoachResultScreen(exercise: uxContent.exercise('squat')!, spec: CoachSpecs.squat, summary: summary(partials: partials));

  test('yüzde biçimi dile göre', () {
    expect(percentForLocale(0.92, 'tr_TR'), '%92');
    expect(percentForLocale(0.92, 'en_US'), '92%');
    expect(percentForLocale(0.92, 'de_DE'), '92\u00A0%');
    expect(percentForLocale(0.92, 'es_ES'), '92\u00A0%');
  });

  testWidgets('TR: "%92", sade belirsizlik etiketi, "düşük güven" yok', (t) async {
    await pumpUx(t, screen());
    expect(find.text('%92'), findsOneWidget);
    expect(find.text('92%'), findsNothing);
    expect(find.textContaining('kesin değil', findRichText: true), findsOneWidget);
    expect(find.textContaining('düşük güven'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('EN: "92%", "not certain"', (t) async {
    await pumpUx(t, screen(), locale: const Locale('en', 'US'));
    expect(find.text('92%'), findsOneWidget);
    expect(find.textContaining('not certain', findRichText: true), findsOneWidget);
    expect(find.textContaining('low confidence'), findsNothing);
  });

  for (final partials in [2, 0]) {
    testWidgets('kutusuz sonuç: tekrar öne çıkar, değerler sağda hizalı (kısmi deneme: $partials)', (t) async {
      await pumpUx(t, screen(partials: partials));
      expect(find.byType(EvCard), findsNothing);
      final main = t.getSize(find.text('8')).height;
      final rights = [
        for (final v in ['1:04', '%92', if (partials > 0) '$partials']) t.getRect(find.text(v)).right,
      ];
      expect(rights.toSet().length, 1, reason: 'değerler aynı sütunda');
      expect(main, greaterThan(t.getSize(find.text('1:04')).height * 2));
      expect(find.text('Yarım kalan deneme'), partials > 0 ? findsOneWidget : findsNothing);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('kişi görülmediyse sayı ve "sorun görülmedi" yok, yol gösterilir', (t) async {
    const none = MovementSummary(
      specId: 'squat',
      reps: 0,
      partialAttempts: 0,
      durationMs: 64000,
      activeMs: 60000,
      trackingCoverage: 0.2,
      repRecords: [],
      faultCounts: {},
      lowConfidenceFaults: {},
      romMetric: 'knee',
      romValues: [],
    );
    await pumpUx(t, CoachResultScreen(exercise: uxContent.exercise('squat')!, spec: CoachSpecs.squat, summary: none));
    expect(find.textContaining('net göremedim'), findsOneWidget);
    expect(find.textContaining('sorun görülmedi'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('dar ekran (320 dp) ve büyük yazı: taşma yok', (t) async {
    await pumpUx(t, MediaQuery(data: const MediaQueryData(textScaler: TextScaler.linear(1.4)), child: screen()), size: const Size(320, 700));
    expect(t.takeException(), isNull);
  });
}
