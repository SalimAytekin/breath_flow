import 'dart:io';
import 'dart:ui' as ui;

import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/evenly/today/today_cards.dart';
import 'package:breathe_flow/evenly/today/today_tour.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../evenly/today_fixtures.dart';
import 'proto_harness.dart';

/// İlk kullanım (K-69): Bugün turunun adımları, gün değiştirme, yarım gün.
/// `PROTO_WRITE=1 OUT=<klasör>`; `SIZE=320x640`, `TS=1.4`, `LOC=de` ile zor durumlar.
/// Tur ve pencereler üst katmandadır: ekranın tamamı çekilir.
Future<void> _screen(WidgetTester t, String name) async {
  if (!protoWrite) return;
  final view = t.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.layer! as OffsetLayer;
  await t.runAsync(() async {
    final img = await layer.toImage(view.paintBounds, pixelRatio: protoPixelRatio / view.flutterView.devicePixelRatio);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    outDir.createSync(recursive: true);
    File('${outDir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  final env = Platform.environment;
  setUpAll(() async {
    await protoSetUpAll();
    outDir = Directory(env['OUT'] ?? 'docs/review/first_use');
  });

  testWidgets('tur, günler, yarım gün', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = double.parse(env['TS'] ?? '1');
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final s = env['SIZE']?.split('x').map(double.parse).toList(), lang = env['LOC'] ?? 'tr';
    SharedPreferences.setMockInitialValues({});
    await TodayTour.arm();
    final f = todayFixture(TodayCase.planned);
    final now = DateTime.now();
    if (env['HALF'] != '0') f.progress.history.insert(0, SessionRecord(at: now, title: 'x', programId: BodyProgress.journeyId, sessionIndex: 12, seconds: 300, exercises: 2, full: false));
    await pumpProto(
      t,
      EvenlyShellScope(
        currentTab: 0,
        goTab: (_) {},
        openProfile: () {},
        child: Scaffold(
          backgroundColor: EvenlyColors.background,
          extendBody: true,
          body: const TodayTab(),
          bottomNavigationBar: EvenlyNavBar(currentIndex: 0, onTap: (_) {}),
        ),
      ),
      ProtoState.first,
      size: s == null ? protoSize : Size(s[0], s[1]),
      locale: Locale(lang, const {'tr': 'TR', 'en': 'US', 'de': 'DE', 'es': 'ES'}[lang]),
      data: () => (f.profile, f.progress),
    );
    TodayTour.maybeShow(t.element(find.byType(TodayTab)));
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    for (final spot in TourSpot.values) {
      await settle();
      await _screen(t, 'tur_${spot.index + 1}_${spot.name}');
      await t.tap(find.text((spot == TourSpot.menu ? 'ev.tour.done' : 'ev.tour.next').tr()));
    }
    await settle();
    await _screen(t, 'bugun_yarim_gun');
    await t.ensureVisible(find.byType(TodayWeek));
    await settle();
    await t.tap(find.byType(TodayWeek));
    await settle();
    await _screen(t, 'gunler');
    await t.pumpWidget(const SizedBox());
  });
}
