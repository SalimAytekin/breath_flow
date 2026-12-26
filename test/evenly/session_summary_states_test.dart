import 'package:breathe_flow/evenly/progress/progress_meadow.dart';
import 'package:breathe_flow/evenly/widgets/ev_celebration.dart';
import 'package:breathe_flow/evenly/widgets/ev_coach.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/coach_message_widgets.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// F2: özet ekranının başlığı, yarım/devam notu ve hafta kutlaması aynı
/// gerçeğe bakar (tam seans mı, kayda girdi mi, cihazda devam kaydı var mı).
void main() {
  setUpAll(uxSetUpAll);
  setUp(() => ResumeStore.instance.debugReset());

  const key = 'journey|14|test';

  BuiltSession session(int n, {String? programId, int? index}) {
    final ex = uxContent.exerciseList.where((e) => !e.isBreathing).take(n).toList();
    return BuiltSession(
      programId: programId,
      sessionIndex: index,
      title: const LText({'tr': 'Deneme', 'en': 'Trial'}),
      items: [for (final e in ex) BuiltItem(exercise: e, block: BlockKind.main, sets: 1, dosage: e.dosage, restSeconds: 10)],
    );
  }

  Future<void> saveResume(WidgetTester t, BuiltSession s, {int at = 2}) => t.runAsync(() => ResumeStore.instance.save(ResumePoint(
        key: key,
        programId: s.programId,
        sessionIndex: s.sessionIndex,
        title: s.title,
        items: s.items,
        itemIndex: at,
        seconds: 300,
        workSeconds: 200,
        completedItems: at,
        savedAt: DateTime.now(),
      )));

  BodyProfile journeyProfile() => BodyProfile()
    ..goals = [Goal.buildMuscle, Goal.loseWeight]
    ..onboardingDone = true
    ..daysPerWeek = 3
    ..minutes = 20;

  // 5. haftanın son seansı (sıra 14): tamamlanınca "5. hafta tamam" türü kutlama gelir.
  BodyProgress journeyProgress() => BodyProgress(persist: false)
    ..activeProgramId = BodyProgress.journeyId
    ..journeyAt = DateTime.now().subtract(const Duration(days: 30))
    ..completed[BodyProgress.journeyId] = 14;

  Future<void> pump(WidgetTester t, Widget w, {BodyProgress? progress, BodyProfile? profile}) async {
    await pumpUx(t, w, progress: progress, profile: profile);
    await t.pump(const Duration(seconds: 2));
  }

  const resumeText = 'yalnız bu cihazda';
  const partialText = 'yarım seans olarak kaydedildi';

  testWidgets('tamamlanan seans: "Seans tamamlandı", yarım/devam notu yok', (t) async {
    final s = session(4);
    await pump(t, SessionSummaryScreen(session: s, seconds: 600, workSeconds: 400, completedItems: 4, resumeKey: key));
    expect(find.text('Seans tamamlandı'), findsOneWidget);
    expect(find.text('Seansın bir kısmını yaptın'), findsNothing);
    expect(find.textContaining(partialText), findsNothing);
    expect(find.textContaining(resumeText), findsNothing);
  });

  testWidgets('yarım bırakılan ve devam kaydı olan seans: "bir kısmını yaptın" + yarım kayıt + kaldığın yer notu', (t) async {
    final s = session(5);
    await saveResume(t, s);
    await pump(t, SessionSummaryScreen(session: s, seconds: 300, workSeconds: 200, completedItems: 2, resumeKey: key));
    expect(find.text('Seansın bir kısmını yaptın'), findsOneWidget);
    expect(find.text('Seans tamamlandı'), findsNothing, reason: 'başlık yarım kartla çelişmez');
    expect(find.textContaining(partialText), findsOneWidget);
    expect(find.textContaining(resumeText), findsOneWidget);
  });

  testWidgets('yarım bırakılan ama devam kaydı olmayan seans: yalnız yarım kayıt notu', (t) async {
    final s = session(5);
    await pump(t, SessionSummaryScreen(session: s, seconds: 300, workSeconds: 200, completedItems: 2, resumeKey: key));
    expect(find.text('Seansın bir kısmını yaptın'), findsOneWidget);
    expect(find.textContaining(partialText), findsOneWidget);
    expect(find.textContaining(resumeText), findsNothing, reason: 'anahtar var ama kayıt yok');
  });

  testWidgets('başka seansın devam kaydı bu seans için not çıkarmaz', (t) async {
    final s = session(5);
    await saveResume(t, s);
    await pump(t, SessionSummaryScreen(session: s, seconds: 300, workSeconds: 200, completedItems: 2, resumeKey: 'baska|1|x'));
    expect(find.textContaining(resumeText), findsNothing);
  });

  testWidgets('güvenlik nedeniyle durdurulan seans: "Seans durduruldu", güvenlik mesajı, devam notu yok', (t) async {
    final s = session(5);
    await saveResume(t, s); // kayıt kalmış olsa bile
    await pump(t, SessionSummaryScreen(session: s, seconds: 300, workSeconds: 200, completedItems: 2, resumeKey: key, stoppedForSafety: true));
    expect(find.text('Seans durduruldu'), findsOneWidget);
    expect(find.text('Seans tamamlandı'), findsNothing);
    expect(find.textContaining(resumeText), findsNothing);
    expect(find.textContaining(partialText), findsNothing);
  });

  testWidgets('kayıt süresine ulaşmayan seans: "Seans sona erdi", kaydedilmedi; devam kaydı varsa not', (t) async {
    final s = session(5);
    await saveResume(t, s);
    await pump(t, SessionSummaryScreen(session: s, seconds: 40, workSeconds: 30, completedItems: 1, resumeKey: key));
    expect(find.text('Seans sona erdi'), findsOneWidget);
    expect(find.textContaining('geçmişe kaydedilmedi'), findsOneWidget);
    expect(find.textContaining(partialText), findsNothing);
    expect(find.textContaining(resumeText), findsOneWidget);
  });

  testWidgets('kayıt süresine ulaşmayan ve devam kaydı olmayan seans: not kartı yok', (t) async {
    final s = session(5);
    await pump(t, SessionSummaryScreen(session: s, seconds: 40, workSeconds: 30, completedItems: 1, resumeKey: key));
    expect(find.text('Seans sona erdi'), findsOneWidget);
    expect(find.textContaining(resumeText), findsNothing);
    expect(find.byIcon(Icons.bookmark_outline_rounded), findsNothing);
  });

  testWidgets('minItems altındaki seans: yarım olsa da devam/yarım kartı yok', (t) async {
    final s = session(ResumePoint.minItems - 1);
    await saveResume(t, s, at: 1);
    await pump(t, SessionSummaryScreen(session: s, seconds: 300, workSeconds: 200, completedItems: 1, resumeKey: key));
    expect(find.text('Seansın bir kısmını yaptın'), findsOneWidget);
    expect(find.textContaining(resumeText), findsNothing);
    expect(find.byIcon(Icons.bookmark_outline_rounded), findsNothing);
  });

  group('yolculuk: hafta kutlaması', () {
    testWidgets('ön koşul: bu seans kutlamalı bir mesaj üretir', (t) async {
      bool? celebrate;
      await pump(
        t,
        Builder(builder: (c) {
          celebrate = CoachAfterSessionLine.forSession(c, BodyProgress.journeyId, 14)?.celebrate;
          return const SizedBox();
        }),
        progress: journeyProgress(),
        profile: journeyProfile(),
      );
      expect(celebrate, isTrue);
    });

    testWidgets('tam seansta hafta tamam satırı görünür', (t) async {
      final s = session(4, programId: BodyProgress.journeyId, index: 14);
      await pump(t, SessionSummaryScreen(session: s, seconds: 600, workSeconds: 400, completedItems: 4),
          progress: journeyProgress(), profile: journeyProfile());
      expect(find.byType(CoachAfterSessionLine), findsOneWidget);
      expect(find.textContaining('tamam'), findsWidgets);
    });

    testWidgets('yarım seansta hafta tamam satırı görünmez', (t) async {
      final s = session(4, programId: BodyProgress.journeyId, index: 14);
      await pump(t, SessionSummaryScreen(session: s, seconds: 300, workSeconds: 200, completedItems: 2),
          progress: journeyProgress(), profile: journeyProfile());
      expect(find.byType(CoachAfterSessionLine), findsNothing);
      expect(find.textContaining('hafta tamam'), findsNothing);
      expect(find.text('Seansın bir kısmını yaptın'), findsOneWidget);
    });
  });

  group('haftanın çayırı', () {
    MeadowGlimpse meadow(WidgetTester t) => t.widget(find.byType(MeadowGlimpse));
    int week(WidgetTester t) => meadow(t).progress.inWeek(DateTime.now()).length;

    testWidgets('kayda geçen seans bu haftaya bir kez eklenir', (t) async {
      final p = BodyProgress(persist: false);
      await pump(t, SessionSummaryScreen(session: session(4), seconds: 600, workSeconds: 400, completedItems: 4), progress: p, profile: journeyProfile());
      expect(week(t), 1);
      expect(find.text('Bu hafta 1 / 3 antrenman'), findsOneWidget);
      expect(find.text('Hedef tamam'), findsNothing);
      await t.pump(const Duration(seconds: 5));
      expect(week(t), 1);
    });

    testWidgets('kısa molanın sonucunda haftalık hedef görünmez', (t) async {
      final p = BodyProgress(persist: false);
      await pump(t, SessionSummaryScreen(session: session(4, programId: 'desk_break'), seconds: 240, workSeconds: 200, completedItems: 4), progress: p, profile: journeyProfile());
      expect(p.bodySessions, 1);
      expect(find.byType(MeadowGlimpse), findsNothing);
      expect(find.textContaining('Bu hafta'), findsNothing);
      expect(t.takeException(), isNull);
    });

    testWidgets('devam edilen seans aynı kaydı günceller: ikinci yaprak yok', (t) async {
      final at = DateTime.now().subtract(const Duration(minutes: 1));
      final p = BodyProgress(persist: false);
      await p.recordSession(SessionRecord(at: at, title: 'Deneme', seconds: 300, exercises: 2, full: false));
      await pump(
        t,
        SessionSummaryScreen(session: session(4), seconds: 600, workSeconds: 400, completedItems: 4, mergeWith: at),
        progress: p,
        profile: journeyProfile(),
      );
      expect(week(t), 1);
    });

    testWidgets('hedef dolunca "Hedef tamam" yazar', (t) async {
      final p = BodyProgress(persist: false);
      for (var i = 0; i < 2; i++) {
        await p.recordSession(SessionRecord(at: DateTime.now().subtract(Duration(minutes: i + 1)), title: 'x', seconds: 600, exercises: 4));
      }
      await pump(t, SessionSummaryScreen(session: session(4), seconds: 600, workSeconds: 400, completedItems: 4), progress: p, profile: journeyProfile());
      expect(find.text('Bu hafta 3 / 3 antrenman'), findsOneWidget);
      expect(find.text('Hedef tamam'), findsOneWidget);
    });

    testWidgets('kısa ve güvenlik nedeniyle duran seansta çayır, koç görseli ve kutlama yok', (t) async {
      for (final safety in [false, true]) {
        await pump(
          t,
          SessionSummaryScreen(key: ValueKey(safety), session: session(4), seconds: 30, workSeconds: 20, completedItems: 1, stoppedForSafety: safety),
          progress: BodyProgress(persist: false),
          profile: journeyProfile(),
        );
        expect(find.byType(MeadowGlimpse), findsNothing);
        expect(find.byType(EvCoachAvatar), findsNothing);
        expect(find.byType(EvCelebration), findsNothing);
      }
    });
  });
}
