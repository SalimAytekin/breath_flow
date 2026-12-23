import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:breathe_flow/features/body/domain/session_options.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/features/coach/application/coach_support.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// Sonuç ekranı: gerçek süre, tekil/çoğul, yarım seansın ne olduğu.
void main() {
  setUpAll(uxSetUpAll);

  BuiltSession session(int n) {
    final ex = uxContent.exerciseList.where((e) => !e.isBreathing).take(n).toList();
    return BuiltSession(
      title: const LText({'tr': 'Deneme', 'en': 'Trial'}),
      items: [for (final e in ex) BuiltItem(exercise: e, block: BlockKind.main, sets: 1, dosage: e.dosage, restSeconds: 10)],
    );
  }

  Future<void> pump(WidgetTester t, Widget w, {Locale locale = const Locale('tr', 'TR')}) async {
    await pumpUx(t, w, locale: locale);
    await t.pump(const Duration(seconds: 2));
  }

  testWidgets('35 sn kısa seans: "35 sn", tekil hareket, kaydedilmedi + cihazda saklanan yer', (t) async {
    // "Kaldığın yer saklanıyor" yalnız cihazda gerçekten devam kaydı varsa yazılır (F2).
    final s = session(4);
    ResumeStore.instance.debugReset();
    await t.runAsync(() => ResumeStore.instance.save(ResumePoint(
          key: ResumePoint.keyOf(s),
          title: s.title,
          items: s.items,
          itemIndex: 1,
          seconds: 35,
          workSeconds: 30,
          completedItems: 1,
          savedAt: DateTime.now(),
        )));
    await pump(t, SessionSummaryScreen(session: s, seconds: 35, workSeconds: 30, completedItems: 1, resumeKey: ResumePoint.keyOf(s)));
    expect(find.text('35 sn'), findsOneWidget);
    expect(find.text('1 dk'), findsNothing);
    expect(find.text('hareket'), findsOneWidget);
    expect(find.textContaining('geçmişe kaydedilmedi'), findsOneWidget);
    expect(find.textContaining('yalnız bu cihazda'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('İngilizce: "1 exercise", "1 min 30 sec"; yarım seans geçmişe yazıldı', (t) async {
    await pump(t, SessionSummaryScreen(session: session(4), seconds: 90, workSeconds: 60, completedItems: 1), locale: const Locale('en', 'US'));
    expect(find.text('1 min 30 sec'), findsOneWidget);
    expect(find.text('exercise'), findsOneWidget);
    expect(find.text('exercises'), findsNothing);
    expect(find.textContaining('partial session'), findsOneWidget);
  });

  testWidgets('tam seansta devam/yarım notu yok; çoğul', (t) async {
    final s = session(4);
    await pump(t, SessionSummaryScreen(session: s, seconds: 600, workSeconds: 400, completedItems: 4), locale: const Locale('en', 'US'));
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('exercises'), findsOneWidget);
    expect(find.textContaining('this device'), findsNothing);
  });

  testWidgets('aynı seansı veren Standart/Uzun "Önerilen" olur; farklılar korunur', (t) async {
    final a = session(3), b = session(5);
    late List<String> labels;
    await pumpUx(t, Builder(builder: (c) {
      final merged = distinctLengths({SessionLength.short: a, SessionLength.standard: b, SessionLength.long: b});
      final single = distinctLengths({SessionLength.standard: a, SessionLength.long: a});
      final apart = distinctLengths({SessionLength.short: a, SessionLength.standard: b});
      labels = [
        for (final x in merged) lengthChoiceLabel(x, single: merged.length == 1),
        '|',
        for (final x in single) lengthChoiceLabel(x, single: single.length == 1),
        '|',
        for (final x in apart) lengthChoiceLabel(x, single: apart.length == 1),
      ];
      return const SizedBox();
    }));
    expect(labels, ['Kısa', 'Önerilen', '|', 'Önerilen', '|', 'Kısa', 'Standart']);
  });

  testWidgets('Kamera koçu etiketi yalnız kamera koçu açılabilen hareket varsa', (t) async {
    CoachLauncher.debugPlatform = 'android';
    addTearDown(() => CoachLauncher.debugPlatform = null);
    final squat = uxContent.exercise('squat')!;
    final guided = uxContent.exerciseList.firstWhere((e) => coachSupportOf(e) == CoachSupport.none && !e.isBreathing);
    await pumpUx(t, Column(children: [CoachAvailableTag(exercises: [squat, guided]), CoachAvailableTag(exercises: [guided])]));
    expect(find.text('Kamera koçuyla'), findsOneWidget);
    CoachLauncher.debugPlatform = 'web';
    await pumpUx(t, CoachAvailableTag(exercises: [squat]));
    expect(find.text('Kamera koçuyla'), findsNothing);
  });
}
