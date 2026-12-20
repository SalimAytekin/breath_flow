import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_summary_screen.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// UX V2 · D5: nefes sonucu gerçek geçen süreyi gösterir; 29 sn kaydedilmez.
void main() {
  setUpAll(uxSetUpAll);

  for (final (secs, label, cycles) in [(5, '5 sn', 0), (25, '25 sn', 2), (60, '1 dk', 5), (90, '1 dk 30 sn', 7), (0, '0 sn', 0)]) {
    testWidgets('$secs sn → "$label", $cycles tur', (tester) async {
      final progress = BodyProgress(persist: false);
      await pumpUx(tester, MindSummaryScreen(exercise: MindCatalog.exercises().first, seconds: secs, cycles: cycles), progress: progress);
      expect(find.text(label), findsOneWidget);
      expect(find.text('$cycles'), findsOneWidget);
      expect(progress.history.length, secs >= 30 ? 1 : 0);
      if (secs >= 30) {
        expect(progress.history.first.seconds, secs);
        expect(progress.history.first.isMind, isTrue);
      }
    });
  }

  test('kayıt eşiği 30 sn: 29 kaydedilmez, 30 kaydedilir', () {
    expect(MindSummaryScreen.counts(29), isFalse);
    expect(MindSummaryScreen.counts(30), isTrue);
  });
}
