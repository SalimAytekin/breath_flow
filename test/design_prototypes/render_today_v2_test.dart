import 'dart:io';

import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'proto_harness.dart';
import 'today_v2.dart';

/// Bugün: geliştirilmiş prototip. `current_*` görüntüleri cam tasarımdan önceki
/// ekrandır ve yeniden üretilmez (bkz. render_today_states_test.dart).
/// Görüntüler `docs/review/today_redesign/` altına yazılır.
Widget _shell(Widget child) => EvenlyShellScope(
  currentTab: EvenlyTabs.today,
  goTab: (_) {},
  openProfile: () {},
  child: Scaffold(
    backgroundColor: EvenlyColors.background,
    body: child,
    bottomNavigationBar: EvenlyNavBar(currentIndex: EvenlyTabs.today, onTap: (_) {}),
  ),
);

/// 5. haftanın 2. günü: haftanın ilk seansı dün yapıldı, bugün antrenman günü.
/// Hangi gün çalıştırılırsa çalıştırılsın ana görev "planlı seans" kalır.
(BodyProfile, BodyProgress) _week5() {
  final now = DateTime.now();
  final d = now.weekday;
  final profile =
      journeyProfile()
        ..trainingDays =
            (d == 1
                ? [1, 3, 5]
                : d <= 5
                ? [d - 1, d, d + 2]
                : [1, d - 1, d]);
  final progress = journeyProgress();
  if (d > 1) {
    progress.history.add(
      SessionRecord(
        at: now.subtract(const Duration(days: 1)),
        title: 'Alt vücut',
        programId: BodyProgress.journeyId,
        sessionIndex: 12,
        seconds: 17 * 60,
        exercises: 7,
      ),
    );
  }
  return (profile, progress);
}

void main() {
  setUpAll(() async {
    await protoSetUpAll();
    outDir = Directory('docs/review/today_redesign');
  });

  for (final state in ProtoState.values) {
    for (final (name, screen) in [('new', const TodayV2())]) {
      testWidgets('$name today ${state.file}', (t) async {
        await captureBoth(t, () => _shell(screen), state, '${name}_${state.file}', data: state == ProtoState.journey ? _week5 : null);
        expect(t.takeException(), isNull);
      });
    }
  }

  // Dayanıklılık: 320 dp + büyük yazı + dört dil. `STRESS_DIR` verilirse
  // görüntüsü oraya yazılır.
  for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
    for (final state in ProtoState.values) {
      testWidgets('new today 320dp x1.4 ${locale.languageCode} ${state.file}', (t) async {
        t.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpProto(t, _shell(const TodayV2()), state,
            size: const Size(320, 1500), data: state == ProtoState.journey ? _week5 : null, locale: locale);
        expect(t.takeException(), isNull);
        // Kelime harf harf kırılmasın: her metin en uzun kelimesinden geniş, kesilmemiş olmalı.
        for (final e in find.descendant(of: find.byType(TodayV2), matching: find.bySubtype<RichText>()).evaluate()) {
          final p = e.renderObject! as RenderParagraph;
          final text = p.text.toPlainText();
          expect(p.didExceedMaxLines, isFalse, reason: 'kesildi: $text');
          expect(p.size.width + 0.5, greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)), reason: 'kelime bölündü: $text (${p.size.width} < ${p.getMinIntrinsicWidth(double.infinity)})');
        }
        final dir = Platform.environment['STRESS_DIR'];
        if (dir == null) return;
        final keep = outDir;
        outDir = Directory(dir);
        await capture(t, 'stress_${locale.languageCode}_${state.file}');
        outDir = keep;
      });
    }
  }
}
