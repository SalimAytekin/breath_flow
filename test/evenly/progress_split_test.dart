import 'package:breathe_flow/evenly/progress/history_screen.dart';
import 'package:breathe_flow/evenly/progress/progress_tab.dart';
import 'package:breathe_flow/evenly/today/quick_breaks.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/gains.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/ui/gains_widgets.dart' show badgeHighlights;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

SessionRecord _body(DateTime at, int secs, {bool camera = false, int? kcal}) =>
    SessionRecord(at: at, title: 'Antrenman', seconds: secs, exercises: 5, camera: camera, kcal: kcal);
SessionRecord _mind(DateTime at, int secs) => SessionRecord(at: at, title: 'Nefes', seconds: secs, exercises: 1, kind: SessionRecord.kindMind);

/// UX V2 · D6: antrenman ve nefes toplamları, hedef, seri, takvim ve geçmiş ayrı.
void main() {
  setUpAll(uxSetUpAll);

  // Pazartesi 14 Aralık 2026 haftası
  final mon = DateTime(2026, 12, 14, 9);

  BodyProgress mixed() => BodyProgress(persist: false)
    ..history.addAll([
      _mind(mon.add(const Duration(days: 2, hours: 12)), 300),
      _body(mon.add(const Duration(days: 2)), 1200, camera: true, kcal: 90),
      _mind(mon.add(const Duration(days: 1)), 600),
      _body(mon, 900, kcal: 60),
    ]);

  test('toplamlar türe göre ayrı; nefes dakikası aktif egzersize eklenmez', () {
    final p = mixed();
    expect(p.bodySessions, 2);
    expect(p.mindSessions, 2);
    expect(p.bodyMinutes, 35);
    expect(p.mindMinutes, 15);
    expect(p.cameraSessions, 1);
    expect(p.totalSessions, 4); // geriye dönük
  });

  test('haftalık hedef ve seri yalnız antrenman; nefes ayrı sayılır', () {
    final p = mixed();
    expect(p.inWeek(mon).length, 2);
    expect(p.mindInWeek(mon).length, 2);
    expect(p.weekDays(mon), [true, false, true, false, false, false, false]);
    expect(p.weeksStreak(3, mon.add(const Duration(days: 8))), 0);
    expect(p.weeksStreak(2, mon.add(const Duration(days: 8))), 1);
  });

  test('kısa mola haftalık hedefe ve seriye girmez; geçmişte ve dakikada kalır', () {
    final p = mixed();
    for (final (i, id) in QuickBreaks.all.indexed) {
      p.history.add(SessionRecord(at: mon.add(Duration(days: 3, hours: i)), title: id, programId: id, seconds: 180, exercises: 3));
    }
    expect(p.inWeek(mon).length, 2);
    expect(p.weekDays(mon), [true, false, true, false, false, false, false]);
    expect(p.weeksStreak(3, mon.add(const Duration(days: 8))), 0);
    int week(BodyProgress p) => Milestones.evaluate(p, weeklyGoal: 4, journeyDays: 3, now: mon).firstWhere((s) => s.m == Milestone.firstWeek).current;
    expect(week(p), 2);
    expect(p.bodySessions, 2 + QuickBreaks.all.length);
    expect(p.bodyMinutes, 35 + 3 * QuickBreaks.all.length);
  });

  test('tek seanslık programların hepsi kısa mola sayılır', () {
    expect(QuickBreaks.all.toSet(), {for (final p in uxContent.singles) p.id});
  });

  test('kcal yalnız antrenmandan', () {
    final p = mixed()..history.add(SessionRecord(at: mon, title: 'n', seconds: 60, exercises: 1, kind: SessionRecord.kindMind, kcal: 50));
    expect(p.kcalInWeek(mon), 150);
  });

  test('takvim günü türleri ayırır', () {
    final p = mixed();
    expect(p.dayKinds(mon), (true, false));
    expect(p.dayKinds(mon.add(const Duration(days: 1))), (false, true));
    expect(p.dayKinds(mon.add(const Duration(days: 2))), (true, true));
    expect(p.dayKinds(mon.add(const Duration(days: 3))), (false, false));
  });

  test('eski kayıt (türsüz) antrenman sayılır ve değiştirilmez', () {
    final old = SessionRecord.fromJson({'at': mon.toIso8601String(), 'title': 'Eski', 'seconds': 600, 'exercises': 3});
    expect(old.isMind, isFalse);
    expect(old.toJson().containsKey('kind'), isFalse);
  });

  test('geçmiş filtresi: tür, ay ve gün; sınır yok', () {
    final p = mixed();
    for (var i = 0; i < 40; i++) {
      p.history.add(_body(DateTime(2026, 11, 1 + (i % 28)), 600));
    }
    expect(filterHistory(p.history, month: DateTime(2026, 11)).length, 40);
    expect(filterHistory(p.history, kind: HistoryKind.breath).length, 2);
    expect(filterHistory(p.history, kind: HistoryKind.camera).length, 1);
    expect(filterHistory(p.history, kind: HistoryKind.workout, month: DateTime(2026, 12)).length, 2);
    expect(filterHistory(p.history, day: mon.add(const Duration(days: 2))).length, 2);
  });

  test('"100 dakika hareket" rozeti nefes dakikasıyla kazanılmaz', () {
    final p = BodyProgress(persist: false)..history.addAll([for (var i = 0; i < 25; i++) _mind(mon.subtract(Duration(days: i)), 300)]);
    final m = Milestones.evaluate(p, weeklyGoal: 3, journeyDays: 3, now: mon);
    expect(m.firstWhere((x) => x.m == Milestone.minutes100).done, isFalse);
    expect(m.firstWhere((x) => x.m == Milestone.mind5).done, isTrue);
  });

  test('rozet özeti: son kazanılan ve en yakın sıradaki', () {
    final all = [
      const MilestoneState(Milestone.first, 1, 1),
      const MilestoneState(Milestone.three, 2, 3),
      const MilestoneState(Milestone.ten, 2, 10),
    ];
    final (last, next) = badgeHighlights(all);
    expect(last?.m, Milestone.first);
    expect(next?.m, Milestone.three);
  });

  test('kilo kartı duruş hedefinde öne çıkmaz', () {
    final posture = BodyProfile()..goals = [Goal.posture];
    expect(ProgressTab.weightRelevant(posture), isFalse);
    final lose = BodyProfile()..goals = [Goal.loseWeight];
    expect(ProgressTab.weightRelevant(lose), isTrue);
  });

  testWidgets('yeni kullanıcı: sıfır dolu pano yok, örnekler ve doğru bağlantı', (tester) async {
    await pumpUx(tester, const Scaffold(body: ProgressTab()));
    expect(find.text('Gelişimin bugün başlıyor'), findsOneWidget);
    expect(find.text('Burada neler göreceksin?'), findsOneWidget);
    expect(find.text('Bir program seç'), findsOneWidget);
    expect(find.text('antrenman'), findsNothing);
    await tester.tap(find.text('Bir program seç'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.make.programs'.tr()), findsWidgets);
  });

  testWidgets('yalnız Mind geçmişi: nefes verisi görünür, antrenman panosu yok', (tester) async {
    final p = BodyProgress(persist: false)..history.add(_mind(DateTime.now(), 300));
    await pumpUx(tester, const Scaffold(body: ProgressTab()), progress: p);
    expect(find.text('nefes seansı'), findsOneWidget);
    expect(find.textContaining('0 antrenman'), findsNothing);
    expect(find.text('Gelişimin bugün başlıyor'), findsOneWidget);
    expect(find.text('Son seanslar'), findsOneWidget);
  });
}
