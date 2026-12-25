// Sağlık bilgisi başta bir kez (tanışma), ağrı penceresinde ve profilde durur;
// normal antrenman yolunda uyarı yoktur. Ayrıca gerçek sürüm ve ölçülü metinler.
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
    testWidgets('${l.languageCode}: antrenman yolunda sağlık uyarısı yok; tam liste profildeki ekranda', (t) async {
      addTearDown(() => t.binding.setSurfaceSize(null));
      const words = {
        'tr': 'göğüs ağrısı|baş dönmesi|çarpıntı|nefes darlığı|ağrı olursa|tıbbi',
        'en': 'chest pain|dizz|palpitation|shortness of breath|feel pain|medical',
        'de': 'brustschmerz|schwindel|herzklopfen|atemnot|wehtut|medizinisch',
        'es': 'dolor en el pecho|mareo|palpitacion|falta de aire|sientes dolor|médic',
      };
      final program = uxContent.programs.firstWhere((p) => p.id == 'active_start');
      for (final (name, w) in [
        ('program', ProgramDetailScreen(program: program)),
        ('önizleme', SessionPreviewScreen(program: program, sessionIndex: 0)),
        ('hareket', ExerciseDetailScreen(exercise: uxContent.exercise('squat')!)),
        ('özel seans', const CustomSessionScreen(firstExerciseId: 'squat')),
      ]) {
        await t.pumpWidget(const SizedBox());
        await pumpUx(t, w, locale: l, size: const Size(412, 6000));
        final texts = t.widgetList<RichText>(find.byType(RichText)).map((r) => r.text.toPlainText().toLowerCase()).toList();
        expect(texts.length, greaterThan(5), reason: '$name açıldı');
        expect(texts.where(RegExp(words[l.languageCode]!).hasMatch), isEmpty, reason: name);
        expect(t.takeException(), isNull);
      }
      await t.pumpWidget(const SizedBox());
      await pumpUx(t, const SafetyScreen(), locale: l, size: const Size(320, 3000));
      for (final k in ['intro', 's1', 's2', 's3', 's4', 's5']) {
        expect(find.text('ev.safety.$k'.tr()), findsOneWidget);
      }
    });

    test('${l.languageCode}: kritik bilgiler ana kaynaklarda duruyor; ölçülü metinler', () {
      final d = ev(l);
      const chest = {'tr': 'göğüs ağrısı', 'en': 'chest pain', 'de': 'brustschmerzen', 'es': 'dolor en el pecho'};
      const dizzy = {'tr': 'baş dönmesi', 'en': 'dizziness', 'de': 'schwindel', 'es': 'mareo'};
      final c = l.languageCode;
      // Tanışmada uyarı yok (2026-12-26 kararı): bilgi Güvenlik ekranında ve ağrı panelinde.
      for (final s in [d['safety']['s1'], d['pain']['redFlags']]) {
        expect('$s'.toLowerCase(), allOf(contains(chest[c]!), contains(dizzy[c]!)));
      }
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
