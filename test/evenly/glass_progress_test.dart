import 'dart:io';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/progress/move_progress.dart';
import 'package:breathe_flow/evenly/access/body_v2_access.dart' show FocusAccess;
import 'package:breathe_flow/evenly/progress/anatomy_map.dart';
import 'package:breathe_flow/evenly/progress/muscle_sheet.dart';
import 'package:breathe_flow/evenly/progress/session_detail.dart';
import 'package:breathe_flow/evenly/progress/weight_card.dart';
import 'package:breathe_flow/evenly/progress/history_screen.dart';
import 'package:breathe_flow/evenly/progress/meadow_guide.dart';
import 'package:breathe_flow/evenly/progress/progress_growth.dart';
import 'package:breathe_flow/evenly/progress/photos/photos_screen.dart';
import 'package:breathe_flow/evenly/progress/photos/progress_photos.dart' show PhotoPose;
import 'package:breathe_flow/evenly/progress/progress_meadow.dart';
import 'package:breathe_flow/evenly/progress/progress_preview.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/evenly/widgets/ev_trend_chart.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart' show evNumber;
import 'package:breathe_flow/features/body/ui/focus/region_figure.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart' show Goal;
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart' show setShare, volumeGroups;
import 'package:breathe_flow/features/body/domain/strength.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart' show ExerciseTile;
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/gains_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'glass_contrast.dart';
import 'photo_fixtures.dart';
import 'today_fixtures.dart';
import 'ux_harness.dart';

final _boundary = GlobalKey();

Future<TodayFixture> _pump(
  WidgetTester t,
  ProgressCase c, {
  Size size = const Size(412, 3400),
  Locale locale = const Locale('tr', 'TR'),
  bool premium = false,
  void Function(TodayFixture f)? edit,
  Widget child = const ProgressTab(),
}) async {
  SharedPreferences.setMockInitialValues({});
  ResumeStore.instance.debugReset();
  final f = progressFixture(c);
  edit?.call(f);
  final tab = RepaintBoundary(key: _boundary, child: Scaffold(body: child));
  await pumpUx(t, tab, profile: f.profile, progress: f.progress, access: EvenlyAccess(premium: premium), size: size, locale: locale);
  await t.pump(const Duration(seconds: 3));
  await t.pump();
  return f;
}

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(seconds: 1));
}

CheckpointResult _check(int daysAgo, Map<CheckTest, int> v, {PushUpVariant? variant}) =>
    CheckpointResult(at: DateTime.now().subtract(Duration(days: daysAgo)), week: 0, values: v, pushUpVariant: variant);

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    GoogleFonts.config.allowRuntimeFetching = false;
    const files = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
    for (final e in files.entries) {
      final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
      await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final c in ProgressCase.values) {
    for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      for (final (w, scale) in const [(320.0, 1.4), (412.0, 1.0)]) {
        testWidgets('${w.toInt()} dp, yazı $scale: ${c.name} ${l.languageCode}', (t) async {
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await _pump(t, c, size: Size(w, 5200), locale: l);
          expect(t.takeException(), isNull);
          // Kullanıcının verdiği seans adları tek satırda kısalır (geçmiş satırı).
          final rows = find.descendant(of: find.byType(SessionRow), matching: find.bySubtype<RichText>()).evaluate().toSet();
          for (final e in find.bySubtype<RichText>().evaluate()) {
            if (rows.contains(e)) continue;
            final p = e.renderObject! as RenderParagraph;
            final text = p.text.toPlainText();
            expect(p.didExceedMaxLines, isFalse, reason: 'kesildi: $text');
            expect(p.size.width + 0.5, greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)), reason: 'kelime bölündü: $text');
          }
        });
      }
    }
  }

  for (final (c, premium) in [
    (ProgressCase.fresh, false),
    (ProgressCase.breathOnly, false),
    (ProgressCase.regular, true),
    (ProgressCase.veteran, false),
    (ProgressCase.firstWeek, false),
    (ProgressCase.trained, true),
  ]) {
    testWidgets('her metin çizilmiş zemin üstünde AA (4.5): ${c.name}', (t) async {
      await _pump(t, c, premium: premium);
      final found = await measureTextContrast(t, _boundary, find.byType(ProgressTab));
      expect(found.length, greaterThan(8));
      for (final (text, k) in found) {
        expect(k, greaterThan(4.5), reason: text);
      }
    });
  }

  // ── Çayır: geçmiş olduğu gibi, uygulamanın kendi haftalık hesabıyla ──

  test('her sap o haftanın gerçek sayısı; gelecek haftalar boş yer', () {
    final p = progressFixture(ProgressCase.regular).progress;
    final now = DateTime.now();
    final weeks = MeadowWeek.of(p, now);
    expect([for (final w in weeks) w.sessions], [2, 1, 3, 3, 2, 0, 0, 0]);
    expect([for (final w in weeks) w.breaths], [0, 1, 0, 2, 1, 0, 0, 0]);
    expect([for (final w in weeks) w.ahead], [false, false, false, false, false, true, true, true]);
    expect(weeks[4].start, BodyProgress.weekStart(now));
    for (final w in weeks.where((w) => !w.ahead)) {
      expect(w.sessions, p.inWeek(w.start).length);
      expect(w.breaths, p.mindInWeek(w.start).length);
    }
  });

  test('varsayılan son 8 hafta; 12 ve 26 yalnız gösterecek geçmiş varsa', () {
    final now = DateTime.now();
    final p = progressFixture(ProgressCase.veteran).progress;
    expect(MeadowWeek.spans(p, now), [8, 12, 26]);
    for (final n in [8, 12, 26]) {
      final weeks = MeadowWeek.of(p, now, span: n);
      expect(weeks.length, n);
      expect(weeks.any((w) => w.ahead), isFalse);
      expect(weeks.last.start, BodyProgress.weekStart(now));
    }
    expect(MeadowWeek.of(p, now).length, 8);
    final nine = BodyProgress(persist: false);
    fillWeeks(nine, List.filled(9, 1));
    expect(MeadowWeek.spans(nine, now), [8, 12]);
    expect(MeadowWeek.of(nine, now, span: 12).length, 9);
    expect(MeadowWeek.spans(progressFixture(ProgressCase.regular).progress, now), [8]);
  });

  test('saat değişimi ve yıl sınırı haftaları kaydırmaz', () {
    for (final now in [DateTime(2026, 4, 1, 12), DateTime(2026, 11, 4, 12), DateTime(2027, 1, 6, 12)]) {
      final p = BodyProgress(persist: false);
      for (var i = 0; i < 12; i++) {
        p.history.add(SessionRecord(at: DateTime(now.year, now.month, now.day - 7 * i, 9), title: 'x', seconds: 600, exercises: 1));
      }
      expect([for (final w in MeadowWeek.of(p, now, span: 12)) w.sessions], List.filled(12, 1), reason: '$now');
    }
  });

  test('boy yalnız antrenmana bağlı ve hedefle aynı ölçekte', () {
    final weeks = MeadowWeek.of(progressFixture(ProgressCase.veteran).progress, DateTime.now(), span: 26);
    final g = MeadowLayout(const Size(412, 220), weeks, 3, 16);
    expect(g.ground - g.goalY, closeTo(g.unit * 3, 0.001));
    expect(g.ground - g.unit * 4, greaterThan(0));
    for (var i = 0; i < weeks.length; i++) {
      expect(g.at(g.x(i)), i);
    }
  });

  MeadowLayout layoutOf(WidgetTester t) => MeadowLayout(const Size(412, 240), t.widget<ProgressMeadow>(find.byType(ProgressMeadow)).weeks, 3, 16);
  Finder readout(String s) => find.descendant(of: find.byType(ProgressMeadow), matching: find.textContaining(s));

  testWidgets('haftaya dokununca ve parmak sürüklenince o haftanın sayıları okunur', (t) async {
    await _pump(t, ProgressCase.regular);
    final box = t.getRect(find.byType(ProgressMeadow));
    final g = layoutOf(t);
    expect(readout('2 antrenman'), findsOneWidget);
    await t.tapAt(Offset(g.x(1), box.top + 120));
    await t.pump();
    expect(readout('1 antrenman'), findsOneWidget);
    // Sürüklerken her hafta sırayla okunur.
    final finger = await t.startGesture(Offset(g.x(1), box.top + 120));
    await finger.moveBy(const Offset(24, 0));
    await finger.moveTo(Offset(g.x(3), box.top + 120));
    await t.pump();
    expect(readout('3 antrenman'), findsOneWidget);
    expect(readout('Hedef tamam'), findsOneWidget);
    await finger.moveTo(Offset(g.x(0), box.top + 120));
    await t.pump();
    expect(readout('2 antrenman'), findsOneWidget);
    await finger.up();
    // Gelecek haftaya dokunmak bu haftada kalır.
    await t.tapAt(Offset(g.x(7), box.top + 120));
    await t.pump();
    expect(readout('1 nefes seansı'), findsOneWidget);
  });

  testWidgets('sayfa çayırın üstünden kaydırılınca seçim değişmez', (t) async {
    await _pump(t, ProgressCase.regular, size: const Size(412, 915));
    final before = t.widget<Text>(readout('antrenman').first).data;
    final box = t.getRect(find.byType(ProgressMeadow));
    await t.dragFrom(Offset(layoutOf(t).x(1), box.top + 150), const Offset(0, -120));
    await t.pump();
    expect(t.getRect(find.byType(ProgressMeadow)).top, lessThan(box.top));
    expect(t.widget<Text>(readout('antrenman').first).data, before);
  });

  testWidgets('aralık seçimi çayırı değiştirir', (t) async {
    await _pump(t, ProgressCase.veteran);
    expect(layoutOf(t).weeks.length, 8);
    for (final n in [12, 26, 8]) {
      await t.tap(find.text('$n hafta'));
      await _settle(t);
      expect(layoutOf(t).weeks.length, n);
    }
  });

  for (final still in [false, true]) {
    testWidgets(still ? 'hareket azaltmada yeni antrenman doğrudan görünür' : 'yeni antrenman kaydında sap uzar ve durur', (t) async {
      final f = progressFixture(ProgressCase.regular);
      SharedPreferences.setMockInitialValues({});
      const tab = Scaffold(body: ProgressTab());
      await pumpUx(
        t,
        still ? Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: tab)) : tab,
        profile: f.profile,
        progress: f.progress,
        size: const Size(412, 915),
      );
      await t.pump(const Duration(seconds: 3));
      await t.pump();
      expect(t.hasRunningAnimations, isFalse);
      await t.tapAt(Offset(layoutOf(t).x(0), t.getRect(find.byType(ProgressMeadow)).top + 120));
      await f.progress.recordSession(SessionRecord(at: DateTime.now(), title: 'x', seconds: 900, exercises: 5));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(t.hasRunningAnimations, !still);
      // Seçim bu haftaya döndü.
      expect(readout('3 antrenman'), findsOneWidget);
      await t.pump(const Duration(seconds: 3));
      await t.pump();
      expect(t.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('ekran okuyucu haftalar arasında gezer', (t) async {
    final s = t.ensureSemantics();
    await _pump(t, ProgressCase.regular);
    SemanticsNode node() => t.getSemantics(find.bySemanticsLabel('Haftalık hedefin: 3 antrenman').first);
    expect(node().value, contains('2 antrenman'));
    node().owner!.performAction(node().id, SemanticsAction.decrease);
    await t.pump();
    expect(node().value, allOf(contains('3 antrenman'), contains('Hedef tamam')));
    s.dispose();
  });

  // ── Durumlar ──

  testWidgets('yeni kullanıcı: tek filiz ve ilk adım; boş çayır ve panolar yok', (t) async {
    await _pump(t, ProgressCase.fresh);
    expect(find.byType(ProgressSprout), findsOneWidget);
    expect(find.byType(ProgressMeadow), findsNothing);
    for (final s in ['Gelişimin bugün başlıyor', 'Haftalık hedefin: 3 antrenman', 'Sıradaki seansı önizle']) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.textContaining(RegExp(r'^0|\b0 (?!/)')), findsNothing);
    for (final s in ['Kontrol testleri', 'Rozetlerin', 'Son seanslar']) {
      expect(find.text(s), findsNothing, reason: s);
    }
    await t.tap(find.text('Başlangıç testini yap'));
    await _settle(t);
    expect(find.byType(CheckpointScreen), findsOneWidget);
  });

  testWidgets('yeni kullanıcı neleri takip edeceğini örnekle görür; kilo ve fotoğraf bugün başlar', (t) async {
    photoStore(const []);
    await _pump(t, ProgressCase.fresh, edit: (f) => f.profile.goals = [Goal.loseWeight]);
    for (final s in ['Burada neler göreceksin?', 'Güçleniyor musun?', 'Hangi bölgelerini çalıştırdın?', 'Kilon nasıl değişiyor?', 'Farkı görüyor musun?']) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    // Sayı ya da çizgi gösteren örnekler işaretlidir; ekran okuyucu örnek sayıyı okumaz. Kasların örneği
    // yerine kişinin kendi vücudu durur (K-65), onda örnek sayı yoktur.
    expect(find.byType(RegionFigure), findsOneWidget);
    expect(find.text('Örnek'), findsNWidgets(2));
    final s = t.ensureSemantics();
    await t.pump();
    expect(find.textContaining('12'), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('12')), findsNothing);
    s.dispose();

    await t.tap(find.text('İlk fotoğrafını çek'));
    await _settle(t);
    expect(find.byType(PhotosScreen), findsOneWidget);
    Navigator.of(t.element(find.byType(PhotosScreen))).pop();
    await _settle(t);
    await t.tap(find.text('Kilo ekle'));
    await _settle(t);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('kilosunu yazan yeni kullanıcı örnek yerine kendi kaydını görür', (t) async {
    photoStore(const []);
    await _pump(t, ProgressCase.fresh, edit: (f) => f.profile.weightLog.add(WeightEntry(DateTime.now(), 92)));
    expect(find.text('Kilon nasıl değişiyor?'), findsNothing);
    expect(find.byType(WeightCard), findsOneWidget);
    expect(find.text('92'), findsOneWidget);
  });

  testWidgets('ilk fotoğrafını çeken yeni kullanıcı davet yerine kendi satırını görür', (t) async {
    photoStore([(PhotoPose.front, 0)]);
    await _pump(t, ProgressCase.fresh);
    for (var i = 0; i < 20 && find.byType(PhotosRow).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump();
    }
    expect(find.byType(PhotosRow), findsOneWidget);
    expect(find.text('İlk fotoğrafını çek'), findsNothing);
  });

  for (final c in [ProgressCase.fresh, ProgressCase.trained]) {
    testWidgets('dönen vücut yokken kasa dokununca adı, işi ve hareketleri açılır: ${c.name}', (t) async {
      FocusAccess.debugOverride = false;
      addTearDown(() => FocusAccess.debugOverride = null);
      photoStore(const []);
      await _pump(t, c);
      await t.ensureVisible(find.byType(AnatomyMap));
      await t.pump();
      final map = t.getRect(find.byType(AnatomyMap));
      // Öndeki figürün göğsü: figür 340 × 736, göğüs (205, 175) civarı.
      final k = map.height / 736;
      await t.tapAt(Offset(map.center.dx - 340 * k + 205 * k, map.top + 175 * k));
      await _settle(t);
      expect(find.text('Pectoralis major'), findsOneWidget);
      expect(find.byType(ExerciseTile), findsWidgets);
      // Örnek sayı kişinin kendi haftası gibi yazılmaz.
      expect(find.textContaining('Haftada ortalama'), c == ProgressCase.fresh ? findsNothing : findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  test('her kas grubunun çizimi, anatomik adı ve hareketi var', () {
    for (final g in volumeGroups) {
      final (front, back) = AnatomyMap.sidesOf(g);
      expect(front || back, isTrue, reason: g);
      expect(muscleLatin[g], isNotEmpty, reason: g);
      expect(uxContent.exerciseList.any((e) => setShare(e)[g] == 1), isTrue, reason: g);
    }
  });

  testWidgets('antrenman yapan kullanıcıda örnek kalmaz', (t) async {
    await _pump(t, ProgressCase.trained);
    expect(find.byType(ProgressPreview), findsNothing);
    expect(find.text('Örnek'), findsNothing);
  });

  testWidgets('set kaydı olmayan kullanıcı: seri, toplamlar, testler ve rozetler', (t) async {
    final f = await _pump(t, ProgressCase.regular);
    expect(find.text('hafta üst üste'), findsOneWidget);
    expect(find.text('${f.progress.bodySessions} antrenman · ${f.progress.bodyMinutes} dakika hareket'), findsOneWidget);
    expect(find.text('3 testte geliştin'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d+ / 12$')), findsOneWidget);
    // Setleri yazılmadığı için hareket ve kas bölümü boş durmaz, hiç görünmez.
    for (final s in ['Hareketlerin', 'Kasların']) {
      expect(find.text(s), findsNothing, reason: s);
    }
  });

  testWidgets('seri yokken başlık sıfır değil, yapılan antrenmanlar', (t) async {
    await _pump(
      t,
      ProgressCase.regular,
      edit: (f) {
        f.progress.history.clear();
        fillWeeks(f.progress, [1, 1]);
      },
    );
    expect(find.text('hafta üst üste'), findsNothing);
    expect(find.text('antrenman'), findsOneWidget);
  });

  testWidgets('bütün bağlantılar çalışır', (t) async {
    await _pump(t, ProgressCase.trained);
    expect(find.byType(BackdropFilter), findsNothing);
    for (final (tap, screen) in [
      (find.text('Rozetlerin'), BadgesScreen),
      (find.text('Kontrol testleri'), TestsScreen),
      (find.text('Tümünü gör'), HistoryScreen),
      (find.text('Bütün hareketlerin'), AllMovesScreen),
      (find.byType(MoveRow).first, MoveScreen),
      (find.byType(HeroGain), MoveScreen),
      (find.byType(SessionRow).first, SessionScreen),
      (find.byType(WeightCard), WeightScreen),
    ]) {
      await t.tap(tap);
      await _settle(t);
      expect(find.byType(screen), findsOneWidget, reason: '$tap');
      Navigator.of(t.element(find.byType(screen))).pop();
      await _settle(t);
    }
    await t.tap(find.text('Kilo ekle'));
    await _settle(t);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  // ── Güçlenme: kaçtan kaça ──

  MoveTrend trendOf(TodayFixture f, String id) => MoveTrend.of(f.progress.exerciseLog, uxContent.exercises).firstWhere((m) => m.exercise.id == id);

  testWidgets('en çok gelişen hareket ilk günün ve bugünün setiyle açılır', (t) async {
    final f = await _pump(t, ProgressCase.trained);
    final m = mostImproved(MoveTrend.of(f.progress.exerciseLog, uxContent.exercises), DateTime.now())!;
    Finder inHero(String s) => find.descendant(of: find.byType(HeroGain), matching: find.text(s));
    expect(inHero('En çok geliştiğin hareket'), findsOneWidget);
    expect(inHero(m.exercise.name.of('tr')), findsOneWidget);
    expect(inHero('${m.first.kg!.round()}'), findsOneWidget);
    expect(inHero('${m.now.kg!.round()}'), findsOneWidget);
    // Üstteki hareket listede yinelenmez.
    expect(find.descendant(of: find.byType(MoveRow), matching: find.text(m.exercise.name.of('tr'))), findsNothing);
    expect(find.byType(MoveRow), findsNWidgets(ProgressTab.moveCount));
  });

  testWidgets('ilk haftada fark uydurulmaz: yapılan en iyi set yazar', (t) async {
    await _pump(t, ProgressCase.firstWeek);
    expect(find.text('En çok geliştiğin hareket'), findsNothing);
    expect(find.descendant(of: find.byType(HeroGain), matching: find.text('En iyi setin')), findsOneWidget);
    expect(find.text('ilk kayıt'), findsWidgets);
    expect(find.textContaining('ortalaması', skipOffstage: false), findsNothing, reason: 'bir haftadan kısa kayıttan haftalık ortalama çıkmaz; vücut o güne kadarki setleri gösterir');
  });

  testWidgets('hareket sayfası: ağırlık ve tekrar ayrı çizilir, setler ve en iyisi görünür', (t) async {
    final f = await _pump(t, ProgressCase.trained, child: const MoveScreen(id: 'goblet_squat'));
    final m = trendOf(f, 'goblet_squat');
    List<double> drawn() => [for (final p in t.widget<EvTrendChart>(find.byType(EvTrendChart)).points) p.$2];
    expect(drawn(), [for (final p in m.points) p.top.kg]);
    await t.tap(find.text('Tekrar'));
    await _settle(t);
    expect(drawn(), [for (final p in m.points) p.top.amount.toDouble()]);
    final shown = find.byType(SetsLine).evaluate().length;
    expect(shown, lessThan(m.points.length));
    await t.tap(find.text('Daha eskileri göster'));
    await _settle(t);
    expect(find.byType(SetsLine), findsNWidgets(m.points.length));
    expect(find.text('Buradasın'), findsOneWidget);
  });

  testWidgets('bütün hareketler ağırlıkla ve vücut ağırlığıyla ayrılır', (t) async {
    final f = await _pump(t, ProgressCase.trained, child: const AllMovesScreen());
    final all = MoveTrend.of(f.progress.exerciseLog, uxContent.exercises);
    expect(find.byType(MoveRow), findsNWidgets(all.length));
    await t.tap(find.text('Ağırlıkla'));
    await _settle(t);
    expect(find.byType(MoveRow), findsNWidgets(all.where((m) => m.loaded).length));
    await t.tap(find.text('Vücut ağırlığıyla'));
    await _settle(t);
    expect(find.byType(MoveRow), findsNWidgets(all.where((m) => !m.loaded).length));
  });

  testWidgets('antrenman ayrıntısı o günün setlerini ve rekorlarını yazar', (t) async {
    late SessionRecord r;
    final f = await _pump(
      t,
      ProgressCase.trained,
      edit: (f) => r = f.progress.bodyHistory.first,
      child: Builder(builder: (c) => SessionScreen(record: c.read<BodyProgress>().bodyHistory.first)),
    );
    final book = MoveBook.of(f.progress, uxContent.exercises), moves = book.session(r);
    expect(moves.length, 5);
    expect(find.byType(SetsLine), findsNWidgets(5));
    expect(find.text('15 set'), findsOneWidget);
    if (book.records(r) > 0) expect(find.text('${book.records(r)} harekette en iyi setini yaptın.'), findsOneWidget);
  });

  testWidgets('setleri yazılmamış eski antrenman kısa pencereyle açılır', (t) async {
    await _pump(t, ProgressCase.regular);
    await t.tap(find.byType(SessionRow).last);
    await _settle(t);
    expect(find.byType(SessionScreen), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  // ── Kilo ──

  testWidgets('kilo kartı son tartıyı yazar; ortalamayı değil', (t) async {
    final f = await _pump(t, ProgressCase.trained);
    final last = evNumber(f.profile.weightLog.last.kg, 'tr_TR');
    expect(find.descendant(of: find.byType(WeightCard), matching: find.text(last)), findsOneWidget);
    expect(find.textContaining('kg / hafta'), findsOneWidget);
  });

  testWidgets('kilo penceresi 100 gram adımla yazar', (t) async {
    final f = await _pump(t, ProgressCase.regular, edit: (f) => f.profile.weightKg = 81.8);
    await t.tap(find.text('Kilo ekle'));
    await _settle(t);
    expect(find.text('81,8 kg'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await t.tap(find.bySemanticsLabel('-0,1 kg'));
      await t.pump();
    }
    await t.tap(find.text('Kaydet'));
    await _settle(t);
    expect(f.profile.weightKg, 81.5);
    expect(f.profile.weightLog.last.kg, 81.5);
  });

  testWidgets('kilo yedeği rızası yalnız kullanıcı açınca açılır', (t) async {
    final f = await _pump(t, ProgressCase.regular, child: const WeightScreen());
    expect(f.profile.metricsConsent, isFalse);
    await t.tap(find.byType(Switch));
    await _settle(t);
    expect(f.profile.metricsConsent, isTrue);
  });

  testWidgets('teste dokununca bütün ölçümler zaman içinde açılır', (t) async {
    await _pump(t, ProgressCase.veteran, child: const TestsScreen());
    expect(find.descendant(of: find.byType(ProgressTests), matching: find.byType(EvTrendChart)), findsNothing);
    await t.tap(find.text('Plank'));
    await _settle(t);
    final chart = find.descendant(of: find.byType(ProgressTests), matching: find.byType(EvTrendChart));
    expect([for (final p in t.widget<EvTrendChart>(chart).points) p.$2], [30, 45, 58, 75, 74, 90]);
    // Açılışta son ölçüm; ilk noktaya dokununca onun tarihi ve değeri.
    Finder shown(String s) => find.descendant(of: chart, matching: find.textContaining(s, findRichText: true));
    expect(shown('90 sn'), findsOneWidget);
    final box = t.getRect(chart);
    await t.tapAt(Offset(box.left + 34, box.bottom - 40));
    await t.pump();
    final first = t.widget<EvTrendChart>(chart).points.first.$1;
    expect(shown('30 sn'), findsOneWidget);
    expect(shown('${first.day} '), findsOneWidget);
    await t.dragFrom(Offset(box.left + 60, box.bottom - 60), Offset(box.width, 0));
    await t.pump();
    expect(shown('90 sn'), findsOneWidget);
  });

  test('tarihler üst üste binmez; seçili olan her zaman yazar', () {
    final left = [0.0, 20.0, 60.0, 100.0], width = List.filled(4, 40.0);
    expect(TrendPainter.shownDates(left, width, 3), {3, 0});
    expect(TrendPainter.shownDates(left, width, 1), {1, 3});
  });

  testWidgets('kilo grafiği tarihli', (t) async {
    await _pump(t, ProgressCase.veteran, child: const WeightScreen());
    final chart = find.descendant(of: find.byType(ProgressWeight), matching: find.byType(EvTrendChart));
    expect(find.descendant(of: chart, matching: find.textContaining('81,2 kg', findRichText: true)), findsOneWidget);
    final s = t.ensureSemantics();
    final node = t.getSemantics(chart);
    expect(node.label, 'Kilo');
    expect(node.value, contains('81,2 kg'));
    s.dispose();
  });

  test('farklı şınav varyasyonları karşılaştırılmaz; düşük değerin iyi olduğu test doğru yönde', () {
    final results = [
      _check(1, {CheckTest.pushUp: 6, CheckTest.march: 4}, variant: PushUpVariant.full),
      _check(40, {CheckTest.pushUp: 20, CheckTest.march: 7}, variant: PushUpVariant.wall),
    ];
    expect(ProgressTests.deltaOf(results, CheckTest.pushUp), isNull);
    expect(ProgressTests.deltaOf(results, CheckTest.march)!.improved, isTrue);
  });

  testWidgets('gerileyen test saklanmaz, abartılmaz', (t) async {
    await _pump(
      t,
      ProgressCase.regular,
      child: const TestsScreen(),
      edit: (f) {
        f.progress.checkpoints
          ..clear()
          ..addAll([
            _check(1, {CheckTest.plank: 30, CheckTest.sitToStand: 10}),
            _check(30, {CheckTest.plank: 40, CheckTest.sitToStand: 10}),
          ]);
      },
    );
    expect(find.text('Bugün daha düşük'), findsOneWidget);
    expect(find.text('Aynı'), findsOneWidget);
    expect(find.textContaining('daha iyi'), findsNothing);
  });

  testWidgets('haftalık kalori: ücretsizde değer yok, üyede var', (t) async {
    final f = await _pump(t, ProgressCase.regular, child: const HistoryScreen());
    final kcal = f.progress.kcalInWeek(DateTime.now());
    expect(kcal, greaterThan(0));
    expect(find.text('Haftalık kalori özeti'), findsOneWidget);
    expect(find.text('Bu hafta yaklaşık $kcal kcal'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await _pump(t, ProgressCase.regular, premium: true, child: const HistoryScreen());
    expect(find.text('Bu hafta yaklaşık $kcal kcal'), findsOneWidget);
  });

  testWidgets('büyüme bir kez oynar ve durur; hareket azaltmada hiç oynamaz', (t) async {
    await _pump(t, ProgressCase.veteran);
    await t.pump(const Duration(seconds: 2));
    expect(t.hasRunningAnimations, isFalse);
    await t.pumpWidget(const SizedBox());
    final f = progressFixture(ProgressCase.veteran);
    await pumpUx(
      t,
      Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: const Scaffold(body: ProgressTab()))),
      profile: f.profile,
      progress: f.progress,
      size: const Size(412, 915),
    );
    expect(t.hasRunningAnimations, isFalse);
    expect(find.byType(GlassPanel), findsWidgets);
  });

  // ── Grafik açıklamaları: bilgi simgesi ──

  const mark = 'Her sap bir hafta', goal = 'Haftalık hedefin: 3 antrenman';
  final info = find.byType(MeadowGuideButton);

  /// Sekme kabuğu: [tab] değişince sekmeden çıkılmış ya da geri dönülmüş olur.
  Future<ValueNotifier<int>> shell(WidgetTester t, {ProgressCase c = ProgressCase.regular, bool still = false}) async {
    SharedPreferences.setMockInitialValues({});
    ResumeStore.instance.debugReset();
    final f = progressFixture(c);
    final tab = ValueNotifier(EvenlyTabs.progress);
    addTearDown(tab.dispose);
    await pumpUx(
      t,
      Builder(
        builder:
            (c) => MediaQuery(
              data: MediaQuery.of(c).copyWith(disableAnimations: still),
              child: ValueListenableBuilder(
                valueListenable: tab,
                builder: (_, i, _) => EvenlyShellScope(currentTab: i, goTab: (_) {}, openProfile: () {}, child: const Scaffold(body: ProgressTab())),
              ),
            ),
      ),
      profile: f.profile,
      progress: f.progress,
    );
    await t.pump(const Duration(seconds: 3));
    return tab;
  }

  Future<void> reopen(WidgetTester t, ValueNotifier<int> tab) async {
    tab.value = EvenlyTabs.today;
    await _settle(t);
    tab.value = EvenlyTabs.progress;
    await _settle(t);
  }

  testWidgets('hiç dokunulmazsa açıklamalar iki açılış durur, üçüncüde kapalı gelir', (t) async {
    final tab = await shell(t);
    expect(find.text(mark), findsOneWidget);
    await reopen(t, tab);
    expect(find.text(mark), findsOneWidget);
    await reopen(t, tab);
    expect(find.text(mark), findsNothing);
    expect(find.text(goal), findsOneWidget);
    expect(info, findsOneWidget);
  });

  testWidgets('çayıra dokununca açıklamalar bakarken kapanmaz, sonraki açılışta kapalı gelir', (t) async {
    final tab = await shell(t);
    await t.tapAt(t.getTopLeft(find.byType(ProgressMeadow)) + const Offset(40, 100));
    await t.pump(const Duration(seconds: 30));
    expect(find.text(mark), findsOneWidget);
    await reopen(t, tab);
    expect(find.text(mark), findsNothing);
  });

  testWidgets('sayfayı kaydırıp dönmek yeni açılış sayılmaz', (t) async {
    await shell(t);
    for (var i = 0; i < 3; i++) {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -2500));
      await _settle(t);
      await t.drag(find.byType(Scrollable).first, const Offset(0, 2500));
      await _settle(t);
    }
    expect(find.text(mark), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getInt(MeadowGuide.openingsKey), 1);
  });

  testWidgets('bilgi simgesi yerinde açıp kapatır; durumu ve metni ekran okuyucuda', (t) async {
    final semantics = t.ensureSemantics();
    final tab = await shell(t);
    await reopen(t, tab);
    await reopen(t, tab);
    expect(t.getSize(find.byType(MeadowGuideButton)), const Size(48, 48));
    expect(
      t.getSemantics(info),
      containsSemantics(label: 'Grafik açıklaması', isButton: true, hasTapAction: true, hasExpandedState: true, isExpanded: false),
    );
    final chart = t.getRect(find.byType(ProgressMeadow));
    await t.tap(find.byType(MeadowGuideButton));
    await _settle(t);
    expect(t.getSemantics(info), containsSemantics(hasExpandedState: true, isExpanded: true));
    for (final s in const [mark, 'Her yaprak çifti bir antrenman', 'Her halka bir nefes seansı']) {
      expect(find.bySemanticsLabel(s), findsOneWidget);
    }
    expect(find.text(goal), findsOneWidget);
    expect(t.getRect(find.byType(ProgressMeadow)), chart, reason: 'grafik yerinde kalır');
    await t.tap(find.byType(MeadowGuideButton));
    await _settle(t);
    expect(find.text(mark), findsNothing);
    semantics.dispose();
  });

  testWidgets('hareket azaltmada açıklamalar bir anda açılır', (t) async {
    await shell(t, still: true);
    await t.tap(find.byType(MeadowGuideButton));
    await t.pump();
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
    expect(find.text(mark), findsNothing);
  });

  testWidgets('yeni kullanıcının filiz ekranı değişmez ve açılış saymaz', (t) async {
    final tab = await shell(t, c: ProgressCase.fresh);
    await reopen(t, tab);
    await reopen(t, tab);
    // Henüz sap yok: işaretler ilk antrenmandan sonra anlatılır.
    expect(find.text(mark), findsNothing);
    expect(find.text(goal), findsOneWidget);
    expect(info, findsNothing);
    expect((await SharedPreferences.getInstance()).getInt(MeadowGuide.openingsKey), isNull);
  });
}
