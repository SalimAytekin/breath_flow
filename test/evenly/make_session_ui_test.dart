import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/progress/progress_tab.dart' show ProgressFirstStep;
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/evenly/today/today_cards.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_maker.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/custom_session_widgets.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/make_session_data.dart';
import 'package:breathe_flow/features/body/ui/make_session_screen.dart';
import 'package:breathe_flow/features/body/ui/make_session_widgets.dart';
import 'package:breathe_flow/features/body/ui/program_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/programs_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/ui/home_weights_form.dart';
import 'package:breathe_flow/features/body/ui/load_sheet.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design_prototypes/proto_harness.dart' show brokenWords;
import 'today_fixtures.dart';
import 'ux_harness.dart';

/// Yeni Body'nin dört girişi, seçim ekranı ve önizlemesi (K-52).
const _langs = [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')];

BodyProfile _person({Set<Equipment> gear = const {Equipment.none}, int? dumbbells, bool done = true}) => BodyProfile()
  ..goals = [Goal.buildMuscle]
  ..onboardingDone = done
  ..minutes = 20
  ..equipment = gear
  ..dumbbellCount = dumbbells;

BodyProgress _progress() => BodyProgress(persist: false)..screening = 'clear';

Future<void> _open(WidgetTester t, Widget child, {BodyProfile? profile, BodyProgress? progress, Size size = const Size(412, 2200), Locale locale = const Locale('tr', 'TR')}) async {
  // Seçimin kuralları listede denenir; dönen vücut region_figure_test.dart'ta.
  FocusAccess.debugOverride = false;
  addTearDown(() => FocusAccess.debugOverride = null);
  // MediaQuery de gerçek genişliği söylesin (dar ekran kuralları ona bakar).
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox());
  await pumpUx(t, Navigator(onGenerateRoute: (_) => EvPageRoute(builder: (_) => child)), profile: profile ?? _person(), progress: progress ?? _progress(), size: size, locale: locale);
  await t.pump(const Duration(seconds: 1));
}

Future<void> _pick(WidgetTester t, String name) async {
  await t.tap(find.widgetWithText(MakeTile, name));
  await t.pump();
}

Future<void> _go(WidgetTester t, String button) async {
  await t.tap(find.text(button));
  await t.pump();
  await t.pump(const Duration(seconds: 1));
}

bool canKeepAnother(BodyProgress g) => g.customSessions.length < FreeTier.customSessions;

SessionPreviewScreen _preview(WidgetTester t) => t.widget(find.byType(SessionPreviewScreen));

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    const files = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
    for (final e in files.entries) {
      final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
      await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  setUp(() => BodyV2Access.debugOverride = true);
  tearDown(() {
    BodyV2Access.debugOverride = false;
    SharedPreferences.setMockInitialValues({});
    ResumeStore.instance.debugReset();
  });

  testWidgets('ekipmansız biceps sessizce düşmez; çıkarınca göğüs seçili kalır', (t) async {
    await _open(t, const MakeSessionScreen(mode: MakerMode.region));
    await _pick(t, 'Göğüs');
    await _pick(t, 'Biceps');
    expect(find.text('Biceps için bu ekipmanla yapabileceğin bir hareket yok.'), findsOneWidget);
    expect(find.text('Ekipmanı değiştir'), findsOneWidget);
    await _go(t, 'Seansı hazırla');
    expect(find.byType(SessionPreviewScreen), findsNothing);
    await t.tap(find.text("Biceps'i çıkar"));
    await t.pump();
    expect(t.widget<MakeTile>(find.widgetWithText(MakeTile, 'Göğüs')).selected, isTrue);
    await _go(t, 'Seansı hazırla');
    expect(_preview(t).request!.regions, [BodyRegion.chest]);
  });

  testWidgets('yardımcı katkı açıklanır ve kabulle seansa girer; bölge çıkınca kabul de gider', (t) async {
    await _open(t, const MakeSessionScreen(mode: MakerMode.region));
    await _pick(t, 'Göğüs');
    await _pick(t, 'Triceps');
    expect(find.textContaining('göğsünü çalıştırır. Triceps de harekete yardımcı olur.'), findsOneWidget);
    await t.tap(find.text('Şınavla devam et'));
    await t.pump();
    expect(find.text('Triceps (yardımcı)'), findsOneWidget);
    await _go(t, 'Seansı hazırla');
    expect(_preview(t).request!.partial, {BodyRegion.triceps});
    expect(find.text('Göğüs + Triceps (yardımcı)'), findsOneWidget);
    expect(find.textContaining('Triceps bu seansta yalnız yardımcı olarak çalışır'), findsOneWidget);
    Navigator.of(t.element(find.byType(SessionPreviewScreen))).pop();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await _pick(t, 'Triceps');
    await _pick(t, 'Triceps');
    expect(find.text('Şınavla devam et'), findsOneWidget);
  });

  testWidgets('sadece dambıl: yalnız bu seansın seçimi; geri dönüşte, kayıtta ve yarım seansta korunur', (t) async {
    final p = _person(gear: {Equipment.chair, Equipment.dumbbell}, dumbbells: 2), g = _progress();
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), profile: p, progress: g);
    await _pick(t, 'Biceps');
    await _go(t, 'Ekipman');
    await t.tap(find.widgetWithText(EvChip, 'Sadece dambıl'));
    await t.pump();
    await _go(t, 'Tamam');
    expect(find.textContaining('Sadece dambıl (2)'), findsOneWidget);
    expect(p.equipment, {Equipment.chair, Equipment.dumbbell});
    expect(MakeDraft.of(t.element(find.byType(MakeSessionScreen)), MakerMode.full).use, GearUse.auto);
    await _go(t, 'Seansı hazırla');
    expect(_preview(t).request!.use, GearUse.dumbbell);
    await _go(t, 'Seanslarıma kaydet');
    final saved = CustomSession.fromJson(jsonDecode(jsonEncode(g.customSessions.single.toJson())))!;
    expect(saved.rules!.use, GearUse.dumbbell);
    // Düzenlenip yeniden kaydedilen seans da seçimini taşır.
    await _go(t, 'Düzenle');
    expect(t.widget<CustomSessionScreen>(find.byType(CustomSessionScreen)).initial!.rules!.key, saved.rules!.key);

    final r = resumePoint();
    final point = ResumePoint(key: r.key, title: r.title, items: r.items, itemIndex: 3, seconds: 1, workSeconds: 1, completedItems: 1, savedAt: r.savedAt, rules: saved.rules);
    final back = ResumePoint.fromJson(jsonDecode(jsonEncode(point.toJson())) as Map<String, dynamic>, uxContent.exercises)!;
    expect((back.made, back.copyWith().rules!.key), (null, saved.rules!.key));

    SharedPreferences.setMockInitialValues({}); // önceki kişinin kaydı okunmasın
    // Seanslarım'dan başlayınca antrenman kaydın seçimini kullanır, seans yine kişinindir.
    await _open(t, const Scaffold(), profile: _person()..dumbbells = const [6, 8], progress: _progress()..saveCustomSession(saved));
    playCustomSession(t.element(find.byType(Scaffold)), saved);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    final player = t.widget<SessionPlayerScreen>(find.byType(SessionPlayerScreen));
    expect((player.made, player.rules!.key), (null, saved.rules!.key));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kilo listesi hiç yazılmamış kişide ilk dambıl seansı: tek hareket adıyla yazılır; kilolar sorulur, seçim, ağırlık ve yarım seans korunur', (t) async {
    final p = _person(gear: {Equipment.chair, Equipment.dumbbell}, dumbbells: 2)
      ..experience = Experience.regular
      ..activeDays = 3;
    expect(p.dumbbells, isNull);
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), profile: p);
    await _pick(t, 'Göğüs');
    await _go(t, 'Ekipman');
    await t.tap(find.widgetWithText(EvChip, 'Sadece dambıl'));
    await t.pump();
    await _go(t, 'Tamam');
    expect(find.textContaining('Dumbbell Floor Press · 3 set · yaklaşık 9 dk\nSeçtiğin ekipmanla yalnız bir hareket uygun.'), findsOneWidget);
    await _go(t, 'Seansı hazırla');
    expect(find.text('Seçtiğin ekipmanla yalnız bir hareket uygun.'), findsOneWidget);

    // Sorudan önizlemeye dönülür; seçim ve seans aynıdır.
    final key = _preview(t).request!.key;
    expect(find.byType(HomeWeightsCard), findsOneWidget);
    await _go(t, 'ev.home.title'.tr());
    await _go(t, 'Sabit');
    for (final kg in ['8', '10']) {
      await t.enterText(find.byType(TextField).last, kg);
      await t.pump();
      if (kg == '8') await _go(t, 'Başka kilom da var');
    }
    await _go(t, 'Kaydet');
    expect(p.dumbbells, [8, 10]);
    expect(p.dumbbellCount, 2);
    expect(find.text('ev.home.title'.tr()), findsNothing);
    expect(_preview(t).request!.key, key);

    // Ağırlık yalnız evdeki kilolardan önerilir ve seçilen kilo antrenmana taşınır.
    await t.tap(find.byType(PlannedLoadChip));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.widgetWithText(EvChip, '12 kg'), findsNothing);
    await t.tap(find.widgetWithText(EvChip, '10 kg'));
    await t.pump();
    await _go(t, 'Kaydet');
    expect(p.plannedLoads['dumbbell_floor_press']!.kg, 10);
    await _go(t, 'Başla');
    final c = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
    expect(find.byType(HomeDumbbellForm), findsNothing, reason: 'ikinci kez sorulmaz');
    while (c.item.exercise.id != 'dumbbell_floor_press') {
      c.skipItem();
    }
    expect(c.load, 10);
    c.start();
    while (c.phase != PlayerPhase.work) {
      c.skip();
    }
    for (var i = 0; i < 60; i++) {
      c.tick();
    }
    c.skip();
    expect(c.results[c.itemIndex]!.single, isA<SetResult>().having((r) => r.kg, 'kg', 10).having((r) => r.dumbbells, 'dambıl', 2));
    await t.pump(const Duration(seconds: 1));
    final point = ResumeStore.instance.point(uxContent.exercises)!;
    expect((point.made!.key, point.items[point.itemIndex].exercise.id), (key, 'dumbbell_floor_press'));
    await t.pumpWidget(const SizedBox());

    // Uygulama kapandı: cihazdaki profille yarım seans aynı kiloyla sürer.
    final run = ResumeRun.build(point, DateTime.now())!;
    await _open(t, SessionPlayerScreen(session: point.session, made: point.made, rules: point.rules, resume: run), profile: BodyProfile());
    final back = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
    while (back.item.exercise.id != 'dumbbell_floor_press') {
      back.skipItem();
    }
    expect(back.load, 10);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('omuz için yalnız Y-T-W: kısa seans tek dokunuşla açılır; dambılla uygun hareket yoksa araç onaysız değişmez', (t) async {
    final fit = _person()
      ..experience = Experience.regular
      ..activeDays = 3;
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), profile: fit);
    await _pick(t, 'Omuz');
    await _pick(t, 'Sırt');
    expect(find.textContaining('Bu seçimle üst sırt ve arka omuz için kısa bir çalışma hazırlayabiliriz.'), findsOneWidget);
    await _go(t, 'Kısa seansı gör');
    expect(_preview(t).request!.partial, {BodyRegion.shoulders});
    // Bir Y-T-W hareketi, tek kayıt: iki bölge için iki ayrı hareket yazılmaz.
    final made = makeSession(t.element(find.byType(SessionPreviewScreen)), _preview(t).request!).session!;
    expect(made.block(BlockKind.main).map((i) => i.exercise.id), ['ytw_raise']);

    final p = _person(gear: {Equipment.chair, Equipment.dumbbell}, dumbbells: 2);
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), profile: p);
    await _pick(t, 'Göğüs');
    await _go(t, 'Ekipman');
    await t.tap(find.widgetWithText(EvChip, 'Sadece dambıl'));
    await t.pump();
    await _go(t, 'Tamam');
    expect(find.textContaining('Şu anki seviyene ve ekipmanına uygun hareket bulamadık.'), findsOneWidget);
    await _go(t, 'Seansı hazırla');
    expect(find.byType(SessionPreviewScreen), findsNothing);
    expect(MakeDraft.of(t.element(find.byType(MakeSessionScreen)), MakerMode.region).use, GearUse.dumbbell);
    await _go(t, 'Otomatik seç');
    await _go(t, 'Seansı hazırla');
    expect(find.byType(SessionPreviewScreen), findsOneWidget);
  });

  testWidgets('Yolculuk havluyu evde varsaymaz: baştan yazar, "Havlum yok" ile çıkarır, geri alınır', (t) async {
    final p = _person(), g = _progress();
    await t.runAsync(() => g.startJourney(at: DateTime.now()));
    await _open(t, const SessionPreviewScreen.journey(), profile: p, progress: g, size: const Size(412, 3000));
    expect(find.textContaining('Bu seansta havlu gerekiyor: Oturarak izometrik havlu çekişi.'), findsOneWidget);
    await _go(t, 'Havlum yok');
    expect(p.noSupports, {HomeSupport.towel});
    expect(find.textContaining('Oturarak izometrik havlu çekişi'), findsNothing);
    await _go(t, 'Havlum var');
    expect(p.supports, {HomeSupport.towel});
    expect(find.textContaining('Bu seansta havlu gerekiyor'), findsOneWidget);
    expect(find.text('Havlum yok'), findsNothing);
  });

  testWidgets('program kartı haftanın süre aralığını, sayfası gerçek ihtiyaçları ve sıradaki seansın süresini yazar', (t) async {
    final person = _person(gear: {Equipment.chair});
    await _open(t, ProgramDetailScreen(program: uxContent.program('flexible_mobile')!), profile: person, size: const Size(412, 3000));
    expect(find.text('3 hafta · haftada 5 gün · 6-7 dk · Başlangıç'), findsOneWidget);
    expect(find.text('1. seans · 7 dk'), findsOneWidget);
    expect(find.text('Evde gerekenler: sandalye, kapı kasası, duvar ya da sağlam bir destek, yere uzanacak alan'), findsOneWidget);
    await _open(t, const ProgramsScreen(), profile: _person(gear: {Equipment.chair}), size: const Size(412, 3000));
    expect(find.textContaining('6-7 dk · 3 hafta'), findsOneWidget);
  });

  testWidgets('en çok üç bölge; kısa sürede 20 dk önerilir, engel olmaz', (t) async {
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), profile: _person()..minutes = 15);
    for (final n in ['Göğüs', 'Karın', 'Kalça', 'Baldır']) {
      await _pick(t, n);
    }
    expect(t.widget<MakeTile>(find.widgetWithText(MakeTile, 'Baldır')).selected, isFalse);
    expect(find.textContaining('Her bölgeye daha fazla zaman ayırmak için 20 dk'), findsOneWidget);
    await _go(t, 'Seansı hazırla');
    expect(find.byType(SessionPreviewScreen), findsOneWidget);
  });

  testWidgets('profil yoksa seçim incelenir; kurulumdan dönünce seçim durur', (t) async {
    final p = _person(done: false);
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), profile: p);
    await _pick(t, 'Göğüs');
    await _go(t, 'Seansı hazırla');
    final setup = find.byType(BodyOnboardingScreen);
    expect(t.widget<BodyOnboardingScreen>(setup).returnAfter, isTrue);
    p.onboardingDone = true;
    Navigator.of(t.element(setup)).pop();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(_preview(t).request!.regions, [BodyRegion.chest]);
  });

  testWidgets('önizlemede değişen hareket geri dönüşte korunur; antrenman aynı seçimle başlar', (t) async {
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), profile: _person(gear: {Equipment.chair, Equipment.dumbbell}, dumbbells: 1));
    await _pick(t, 'Göğüs');
    await _go(t, 'Seansı hazırla');
    final v = _preview(t), context = t.element(find.byType(SessionPreviewScreen));
    final first = makeSession(context, v.request!, v.swaps).session!;
    final from = first.items.firstWhere((i) => i.block == BlockKind.main).exercise.id;
    final to = makerFor(context, v.request!).alternatives(first, from).first.exercise.id;
    v.swaps.add((from, to));
    Navigator.of(context).pop();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await _go(t, 'Seansı hazırla');
    final again = _preview(t);
    final ids = [for (final i in makeSession(t.element(find.byType(SessionPreviewScreen)), again.request!, again.swaps).session!.items) i.exercise.id];
    expect(ids, contains(to));
    expect(ids, isNot(contains(from)));

    await _go(t, 'Başla');
    final player = t.widget<SessionPlayerScreen>(find.byType(SessionPlayerScreen));
    expect([for (final i in player.session.items) i.exercise.id], ids);
    expect(player.made!.key, again.request!.key);
    expect(find.byType(MakeSessionScreen, skipOffstage: false), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('zıplamasız kondisyonda değiştirme de zıplamasız', (t) async {
    await _open(t, const MakeSessionScreen(mode: MakerMode.cardio));
    await t.tap(find.byType(Switch));
    await t.pump();
    await _go(t, 'Seansı hazırla');
    final v = _preview(t), context = t.element(find.byType(SessionPreviewScreen));
    expect(v.request!.noJump, isTrue);
    final maker = makerFor(context, v.request!), s = makeSession(context, v.request!).session!;
    for (final i in s.block(BlockKind.main)) {
      expect(i.exercise.highImpact, isFalse);
      expect(maker.alternatives(s, i.exercise.id).where((o) => o.exercise.highImpact), isEmpty);
    }
  });

  testWidgets('sağlık kontrolü yoksa seans başlamaz', (t) async {
    await _open(t, const MakeSessionScreen(mode: MakerMode.full), progress: BodyProgress(persist: false));
    await _go(t, 'Seansı hazırla');
    expect(find.text('Kısa kontrolü yap'), findsOneWidget);
    expect(t.widget<EvButton>(find.widgetWithText(EvButton, 'Başla')).onPressed, isNull);
  });

  testWidgets('Body: yarım seans tek satır, dört giriş; kapalıyken önceki ekran', (t) async {
    await t.runAsync(() => ResumeStore.instance.save(resumePoint()));
    await _open(t, const Scaffold(body: BodyTab()));
    expect(find.text('Kaldığın yerden devam et (4/6)'), findsOneWidget);
    for (final n in ['Bölge Bölge Çalış', 'Tüm Vücudunu Çalıştır', 'Kondisyonunu Artır', 'Esne ve Hareketlen']) {
      expect(find.descendant(of: find.byType(MakeEntries), matching: find.text(n)), findsOneWidget);
    }
    await t.tap(find.text('Kondisyonunu Artır').first);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Temponu seç'), findsOneWidget);

    BodyV2Access.debugOverride = false;
    await _open(t, const Scaffold(body: BodyTab()));
    expect(find.byType(MakeEntries), findsNothing);
    expect(find.text('Daha güçlü bir sen'), findsOneWidget);
  });

  ResumePoint made() {
    final r = resumePoint();
    return ResumePoint(
      key: 'made',
      title: r.title,
      items: r.items,
      itemIndex: r.itemIndex,
      seconds: r.seconds,
      workSeconds: r.workSeconds,
      completedItems: r.completedItems,
      savedAt: r.savedAt,
      made: const MakeRequest(mode: MakerMode.full, minutes: 20),
    );
  }

  testWidgets('hazırlanan seans yarım kalırsa Body\'de sürer, Bugün\'ün kartını almaz', (t) async {
    expect((made().offered, made().onToday, resumePoint().onToday), (true, false, true));
    await t.runAsync(() => ResumeStore.instance.save(made()));
    await _open(t, const Scaffold(body: BodyTab()));
    expect(find.text('Kaldığın yerden devam et (4/6)'), findsOneWidget);
    await _open(t, const Scaffold(body: TodayTab()));
    expect(find.byType(TodayWeek), findsOneWidget);
    expect(find.textContaining('Kaldığın yerden devam et'), findsNothing);
    await t.runAsync(() => ResumeStore.instance.save(resumePoint()));
    await _open(t, const Scaffold(body: TodayTab()));
    expect(find.textContaining('Kaldığın yerden devam et'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('hazırlanan seans planın bekleyen seansını silmez; yapılan kısmı geçmişe yazılır', (t) async {
    final g = _progress(), p = made();
    await t.runAsync(() => ResumeStore.instance.save(resumePoint()));
    await _open(t, const Scaffold(), progress: g);
    final nav = Navigator.of(t.element(find.byType(Scaffold)));
    final route = EvPageRoute<void>(builder: (_) => SessionPlayerScreen(session: BuiltSession(title: p.title, items: p.items), made: p.made));
    nav.push(route);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    final c = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player
      ..confirmReady()
      ..start();
    for (var i = 0; i < 400; i++) {
      c.tick();
    }
    await t.pump(const Duration(seconds: 1));
    nav.removeRoute(route);
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    expect(ResumeStore.instance.point(uxContent.exercises)!.key, 'k');
    expect(g.history.where((r) => !r.full), hasLength(1));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('önizlemeden Seanslarım\'a kayıt: performans kaydı yok, aynı yerde düzenlenir, ikinci kayıt mevcut hakka tabi', (t) async {
    final g = _progress();
    await _open(t, const MakeSessionScreen(mode: MakerMode.region), progress: g);
    await _pick(t, 'Göğüs');
    await _go(t, 'Seansı hazırla');
    await _go(t, 'Seanslarıma kaydet');
    expect(g.customSessions.single.items.map((i) => i.block), containsAll([BlockKind.warmup, BlockKind.main]));
    expect(g.history, isEmpty);
    expect(g.exerciseLog, isEmpty);
    expect(find.text('Başla'), findsOneWidget);
    await _go(t, 'Düzenle');
    expect(find.byType(CustomSessionScreen), findsOneWidget);
    expect(find.text('Isınma'), findsWidgets);
    expect(find.text('Isınma ve soğuma kendi seansına eklenmez. Hafif hareketlerle başla.'), findsNothing);
    expect(find.textContaining('Her hareketin dinlenme süresi farklıdır'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    expect(canKeepAnother(g), isFalse);
  });

  testWidgets('Body ve İlerleme aynı program listesini açar: üç hedef kartı ve kişinin yarım programı', (t) async {
    final g = _progress()..completed['dumbbell_strength'] = 3;
    await _open(t, const Scaffold(body: BodyTab()), progress: g);
    await _go(t, 'Hedefine göre program seç');
    expect(find.byType(ProgramsScreen), findsOneWidget);
    for (final n in ['Kondisyonunu Artır', 'Dik Dur, Rahatla', 'Daha Esnek Ol', 'Dambılla Güçlen']) {
      expect(find.text(n), findsWidgets, reason: n);
    }
    for (final n in ['Halterle Güçlen', 'Dayanıklılığını Artır', 'Güçlenmeye Başla']) {
      expect(find.text(n), findsNothing, reason: n);
    }
    await t.tap(find.text('Orta'));
    await t.pump();
    expect(find.text(uxContent.program('tempo_up')!.tagline.of('tr')), findsOneWidget);
    await _open(t, Scaffold(body: SingleChildScrollView(child: ProgressFirstStep(due: null))), progress: _progress());
    await t.tap(find.byType(GlassButton).first);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(ProgramsScreen), findsOneWidget);
    expect(find.text('Daha Esnek Ol'), findsWidgets);
  });

  testWidgets('Body: son kayıt ve boş seans; favoriler kütüphanede tek dokunuş', (t) async {
    CustomSession c(String id) => CustomSession(id: id, name: 'Seans $id', items: const [CustomItem(exerciseId: 'squat', sets: 2, amount: 10)], updatedAt: DateTime(2026));
    final g = _progress()
      ..favorites.addAll(['squat', 'plank'])
      ..customSessions.addAll([c('yeni'), c('eski')]);
    await _open(t, const Scaffold(body: BodyTab()), progress: g);
    expect(find.text('Seans yeni'), findsOneWidget);
    expect(find.text('Seans eski'), findsNothing);
    expect(find.text('Boş seans oluştur'), findsOneWidget);
    await t.tap(find.text('Tümü (2)'));
    await t.pump();
    expect(find.text('Seans eski'), findsOneWidget);
    await _go(t, 'Favorilerim');
    expect(find.byType(ExerciseTile), findsNWidgets(2));
    expect(find.text('Nefes'), findsNothing);
    await t.tap(find.widgetWithText(EvChip, 'Favorilerim'));
    await t.pump();
    await t.enterText(find.byType(TextField), 'zzzz');
    await t.pump();
    expect(find.text('“zzzz” için hareket bulunamadı.'), findsOneWidget);
  });

  testWidgets('Bugün: haftalık planı olmayan kişi kuruluma girer; dört mola', (t) async {
    await _open(t, const Scaffold(body: TodayTab()));
    expect(find.text('Haftalık planını kur'), findsOneWidget);
    expect(find.text('Kalçanı Esnet'), findsNothing);
    expect(find.text('Nefes Al, Sakinleş'), findsNothing);
    expect(find.text('Kalk ve Hareket Et'), findsOneWidget);
    await _go(t, 'Planımı kur');
    expect(find.byType(BodyOnboardingScreen), findsOneWidget);
    final f = todayFixture(TodayCase.program);
    await _open(t, const Scaffold(body: TodayTab()), profile: f.profile, progress: f.progress);
    expect(find.text('Haftalık planını kur'), findsOneWidget);
    expect(find.byType(TodayProgramCard), findsOneWidget);
  });

  test('yarım seans seçimini saklar; kurulan seans ücretsiz kalori hakkını tüketmez', () {
    const q = MakeRequest(mode: MakerMode.cardio, minutes: 20, noJump: true, tempo: Tempo.high);
    final p = resumePoint();
    final made = ResumePoint(key: p.key, title: p.title, items: p.items, itemIndex: 3, seconds: 1, workSeconds: 1, completedItems: 1, savedAt: p.savedAt, made: q);
    final back = ResumePoint.fromJson(jsonDecode(jsonEncode(made.toJson())) as Map<String, dynamic>, uxContent.exercises)!;
    expect(back.made!.key, q.key);
    expect(back.copyWith().made!.noJump, isTrue);

    final progress = _progress();
    SessionRecord r(MakerMode? m) => SessionRecord(at: DateTime(2026), title: 't', seconds: 60, exercises: 5, kcalOpen: true, make: m);
    progress.history.addAll([for (var i = 0; i < 5; i++) r(MakerMode.full)]);
    expect(progress.kcalFreeForNext, isTrue);
    progress.history.addAll([for (var i = 0; i < 3; i++) r(null)]);
    expect(progress.kcalFreeForNext, isFalse);
    expect(SessionRecord.fromJson(jsonDecode(jsonEncode(r(MakerMode.region).toJson())) as Map<String, dynamic>).make, MakerMode.region);
  });

  for (final l in _langs) {
    testWidgets('320 dp, yazı 1.4: ${l.languageCode}', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      void clean(String at) {
        expect(t.takeException(), isNull, reason: at);
        expect(brokenWords(), isEmpty, reason: at);
      }

      final p = _person(gear: {Equipment.dumbbell, Equipment.chair}, dumbbells: 1);
      await _open(t, const Scaffold(body: BodyTab()), profile: p, size: const Size(320, 5000), locale: l);
      clean('body');
      await _open(t, const ProgramsScreen(), progress: _progress()..completed['dumbbell_strength'] = 3, size: const Size(320, 6000), locale: l);
      clean('programlar');
      await _open(t, const LibraryScreen(favorites: true), size: const Size(320, 900), locale: l);
      clean('favoriler');
      await _open(t, const Scaffold(body: TodayTab()), size: const Size(320, 3000), locale: l);
      clean('bugün');
      for (final m in MakerMode.values) {
        BodyProfile who() => _person(gear: m == MakerMode.region ? {Equipment.none} : {Equipment.dumbbell, Equipment.chair}, dumbbells: 1);
        await _open(t, MakeSessionScreen(mode: m), profile: who(), size: const Size(320, 4000), locale: l);
        if (m == MakerMode.region) {
          for (final i in const [0, 2, 7]) {
            await t.tap(find.byType(MakeTile).at(i));
            await t.pump();
          }
          clean('${m.name} sorun');
          await t.tap(find.byIcon(Icons.close_rounded).at(1));
          await t.pump();
        }
        clean(m.name);
        await t.tap(find.byType(EvButton).last);
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(find.byType(SessionPreviewScreen), findsOneWidget, reason: m.name);
        clean('${m.name} önizleme');
        final context = t.element(find.byType(SessionPreviewScreen)), v = _preview(t);
        final saved = CustomSession.built(makeSession(context, v.request!).session!, id: 'c', name: makeTitle(v.request!), at: DateTime(2026));
        await _open(t, CustomSessionScreen(initial: saved), profile: who(), size: const Size(320, 7000), locale: l);
        clean('${m.name} düzenle');
      }
      showMakeGearSheet(t.element(find.byType(EvButton).last), const MakeRequest(mode: MakerMode.full, minutes: 20, equipment: {Equipment.dumbbell, Equipment.band}));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      clean('ekipman');
      for (final u in GearUse.values) {
        await t.tap(find.byType(EvChip).at(u.index));
        await t.pump();
        clean('ekipman ${u.name}');
      }
    });
  }
}
