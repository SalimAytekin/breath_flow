// Sadeleşen güvenlik metinleri (U5–U10): kısa uyarı görünür, tam liste tek dokunuşta
// açılır; kritik bilgiler kalan ekranlarda durur. Ayrıca gerçek sürüm ve ölçülü metinler.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/profile/app_version.dart';
import 'package:breathe_flow/evenly/profile/safety_screen.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/program_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

const _locales = [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')];

void main() {
  Map ev(Locale l) => (jsonDecode(File('assets/translations/${l.languageCode}-${l.countryCode}.json').readAsStringSync()) as Map)['ev'] as Map;

  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  for (final l in _locales) {
    testWidgets('${l.languageCode}: programdan önizlemeye, oradan tam güvenlik listesine', (t) async {
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(() => t.binding.setSurfaceSize(null));
      for (final scale in const [1.0, 1.5]) {
        t.platformDispatcher.textScaleFactorTestValue = scale;
        await t.pumpWidget(const SizedBox());
        final program = uxContent.programs.firstWhere((p) => p.id == 'active_start');
        await pumpUx(t, ProgramDetailScreen(program: program), locale: l, size: const Size(320, 640));
        expect(find.byType(SafetyLine, skipOffstage: false), findsNothing, reason: 'U6');
        openPreview(t, program);
        await settle(t);
        expect(find.byType(SessionPreviewScreen), findsOneWidget);
        await t.scrollUntilVisible(find.byType(SafetyLine), 300, scrollable: find.byType(Scrollable).last);
        expect(find.textContaining('ev.ex.safety'.tr()), findsOneWidget, reason: 'U5');
        expect(t.getSize(find.byType(SafetyLine)).height, greaterThanOrEqualTo(48));
        await t.ensureVisible(find.byType(SafetyLine));
        await t.pump();
        await t.tap(find.byType(SafetyLine));
        await settle(t);
        expect(find.byType(SafetyScreen), findsOneWidget);
        expect(find.text('ev.safety.intro'.tr()), findsOneWidget);
        for (final k in ['s1', 's2', 's3', 's4', 's5']) {
          await t.scrollUntilVisible(find.text('ev.safety.$k'.tr()), 200, scrollable: find.byType(Scrollable).last);
        }
        expect(t.takeException(), isNull);
      }
    });

    testWidgets('${l.languageCode}: hareket ayrıntısı ve özel seans kısa metni', (t) async {
      addTearDown(() => t.binding.setSurfaceSize(null));
      await pumpUx(t, ExerciseDetailScreen(exercise: uxContent.exercise('squat')!), locale: l, size: const Size(412, 6000));
      expect(find.text('ev.live.setupSafety'.tr()), findsOneWidget, reason: 'U7');
      await t.pumpWidget(const SizedBox());
      await pumpUx(t, const CustomSessionScreen(firstExerciseId: 'squat'), locale: l, size: const Size(412, 3000));
      expect(find.text('ev.custom.safety'.tr()), findsOneWidget, reason: 'U8');
    });

    test('${l.languageCode}: kritik bilgiler ana kaynaklarda duruyor; ölçülü metinler', () {
      final d = ev(l);
      const chest = {'tr': 'göğüs ağrısı', 'en': 'chest pain', 'de': 'brustschmerzen', 'es': 'dolor en el pecho'};
      const dizzy = {'tr': 'baş dönmesi', 'en': 'dizziness', 'de': 'schwindel', 'es': 'mareo'};
      final c = l.languageCode;
      for (final s in [d['onb']['safety1'], d['safety']['s1'], d['pain']['redFlags']]) {
        expect('$s'.toLowerCase(), allOf(contains(chest[c]!), contains(dizzy[c]!)));
      }
      expect('${d['check']['safety']}'.toLowerCase(), contains(dizzy[c]!), reason: 'U12');
      const promise = {'tr': 'güvenli|sağlıklı', 'en': 'safe|healthy', 'de': r'sicher|gesund', 'es': 'segur|sano'};
      for (final s in [
        d['length']['singleNote'],
        d['pay']['hero']['loseWeight'],
        d['journey']['rateNote'],
        d['swap']['none'],
        d['v2']['note']['slotSkipped'],
      ]) {
        expect('$s'.toLowerCase(), isNot(contains(RegExp(promise[c]!))), reason: '$s');
      }
      const ai = {'tr': 'AI Kamera Koçu', 'en': 'AI Camera Coach', 'de': 'KI-Kamera-Coach', 'es': 'oach de cámara con IA'};
      for (final s in [d['pay']['cmpCoach'], d['pay']['p1Sub'], d['pay']['heroSub'], d['profile']['premiumSub'], d['intro']['camera']['o1']]) {
        expect(s, contains(ai[c]!));
      }
    });
  }

  // Sıra önemli: sahte değer verilmeden önce platform yanıt vermez.
  testWidgets('sürüm okunamazsa hata vermez, boş kalır', (t) async {
    await pumpUx(t, AppVersion.builder((v) => Text(v ?? '-')));
    await settle(t);
    expect(t.takeException(), isNull);
    expect(find.text('-'), findsOneWidget);
  });

  testWidgets('sürüm uygulamanın kendisinden okunur', (t) async {
    PackageInfo.setMockInitialValues(appName: 'Evenly', packageName: 'x', version: '9.8.7', buildNumber: '1', buildSignature: '');
    await pumpUx(t, AppVersion.builder((v) => Text(v ?? '-')));
    await settle(t);
    expect(find.text('Versiyon 9.8.7'), findsOneWidget);
    for (final l in _locales) {
      final raw = File('assets/translations/${l.languageCode}-${l.countryCode}.json').readAsStringSync();
      expect((jsonDecode(raw) as Map)['version'], isNot(contains(RegExp(r'\d'))));
    }
  });
}

void openPreview(WidgetTester t, dynamic program) {
  final c = t.element(find.byType(ProgramDetailScreen));
  Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => SessionPreviewScreen(program: program, sessionIndex: 0)));
}
