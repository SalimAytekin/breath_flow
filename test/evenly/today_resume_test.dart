import 'dart:convert';

import 'package:breathe_flow/evenly/today/today_tab.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// Bugün: yarım kalan seansta "Kaldığın yerden devam et (4/6)" ve "Baştan başla".
void main() {
  setUpAll(uxSetUpAll);

  ResumePoint point(DateTime savedAt) {
    final ex = uxContent.exerciseList.where((e) => !e.isBreathing).take(6).toList();
    final items = [
      for (var i = 0; i < ex.length; i++)
        BuiltItem(exercise: ex[i], block: i == 0 ? BlockKind.warmup : BlockKind.main, sets: 2, dosage: ex[i].dosage, restSeconds: 20),
    ];
    return ResumePoint(
      key: 'k',
      title: const LText({'tr': 'Sabah seansı', 'en': 'Morning'}),
      items: items,
      itemIndex: 3,
      seconds: 300,
      workSeconds: 150,
      completedItems: 3,
      savedAt: savedAt,
    );
  }

  Future<void> pumpWith(WidgetTester tester, ResumePoint? p, {BodyProgress? progress}) async {
    SharedPreferences.setMockInitialValues({if (p != null) ResumeStore.prefKey: jsonEncode(p.toJson())});
    ResumeStore.instance.debugReset();
    await tester.runAsync(() => ResumeStore.instance.load());
    await pumpUx(tester, const TodayTab(), profile: BodyProfile()..onboardingDone = true, progress: progress);
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('kısa aradan sonra: devam butonu ve kalınan hareketten devam notu', (tester) async {
    await pumpWith(tester, point(DateTime.now().subtract(const Duration(minutes: 3))));
    expect(find.text('Kaldığın yerden devam et (4/6)'), findsOneWidget);
    expect(find.text('Baştan başla'), findsOneWidget);
    expect(find.textContaining('Kaldığın hareketin başından'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dünden kalan kayıt devam teklif etmez', (tester) async {
    await pumpWith(tester, point(DateTime.now().subtract(const Duration(days: 1))));
    expect(find.textContaining('Kaldığın yerden devam et'), findsNothing);
  });

  Future<BodyProgress> firstDay(WidgetTester tester) async {
    final progress = BodyProgress(persist: false);
    await tester.runAsync(() => progress.startJourney(at: DateTime.now()));
    return progress;
  }

  testWidgets('başlangıç testi beklerken de devam kartı görünür; test ikincil kalır', (tester) async {
    await pumpWith(tester, null, progress: await firstDay(tester));
    expect(find.textContaining('Başlangıç testi'), findsOneWidget, reason: 'ilk gün test isteğe bağlı durur');

    await pumpWith(tester, point(DateTime.now().subtract(const Duration(minutes: 3))), progress: await firstDay(tester));
    expect(find.text('Kaldığın yerden devam et (4/6)'), findsOneWidget);
    expect(find.text('Teste başla'), findsOneWidget);
    expect(find.textContaining('Başlangıç testi'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
