// Kilo ve vücut bilgisi açıklamaları gerçek saklama davranışıyla eşleşir:
// yedek kapalı → yalnız cihaz; yedek açık → cihaz ve hesap; yedek açık ama
// oturum yok → giriş yapılana kadar yalnız cihaz.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/profile/evenly_profile_screen.dart';
import 'package:breathe_flow/evenly/progress/progress_growth.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/providers/auth_provider.dart';
import 'package:breathe_flow/providers/premium_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

class _Auth extends ChangeNotifier implements AuthProvider {
  @override
  final bool isSignedIn;
  _Auth(this.isSignedIn);
  @override
  bool get isAuthenticated => isSignedIn;
  @override
  bool get isGoogleOnly => false;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Prem extends ChangeNotifier implements PremiumProvider {
  @override
  bool get isPremiumUser => false;
  @override
  bool get isTestMode => false;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

const _locales = [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')];

/// (yedek açık, oturum açık) → İlerleme, kilo penceresi, kontrol testi anahtarı.
const _cases = {
  (false, true): ('progress.weightPrivate', 'energy.sheetBody', 'check.weightPrompt'),
  (false, false): ('progress.weightPrivate', 'energy.sheetBody', 'check.weightPrompt'),
  (true, true): ('progress.weightBackupOn', 'energy.sheetBodyBackup', 'check.weightPromptBackup'),
  (true, false): ('progress.weightBackupPending', 'energy.sheetBody', 'check.weightPrompt'),
};

void main() {
  final all = {
    for (final l in _locales)
      l: (jsonDecode(File('assets/translations/${l.languageCode}-${l.countryCode}.json').readAsStringSync()) as Map)['ev'] as Map,
  };
  String text(Locale l, String key) {
    final p = key.split('.');
    return (all[l]![p[0]] as Map)[p[1]] as String;
  }

  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<BodyProfile> pump(
    WidgetTester t,
    Widget child,
    Locale l, {
    required bool backup,
    required bool signedIn,
    Size size = const Size(412, 915),
  }) async {
    addTearDown(() => t.binding.setSurfaceSize(null));
    late BodyProfile p;
    await t.runAsync(() async {
      p = BodyProfile();
      await p.ready;
      p.goals = [Goal.loseWeight];
      await p.setWeight(80);
      await p.setMetricsConsent(backup);
    });
    await t.pumpWidget(const SizedBox()); // önceki ekranın sağlayıcıları kalmasın
    // Metnin söylediği ile hesaba giden veri aynı olmalı.
    expect(p.toCloud().containsKey('metrics'), backup);
    await pumpUx(
      t,
      child,
      profile: p,
      locale: l,
      size: size,
      extra: [ChangeNotifierProvider<AuthProvider>.value(value: _Auth(signedIn)), ChangeNotifierProvider<PremiumProvider>(create: (_) => _Prem())],
    );
    return p;
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  for (final l in _locales) {
    for (final e in _cases.entries) {
      final (backup, signedIn) = e.key;
      final (progress, sheet, prompt) = e.value;
      testWidgets('${l.languageCode} · yedek ${backup ? 'açık' : 'kapalı'} · ${signedIn ? 'hesaplı' : 'hesapsız'}', (t) async {
        Future<BodyProfile> show(Widget w) => pump(t, w, l, backup: backup, signedIn: signedIn, size: const Size(320, 640));
        void only(String key, List<String> group) {
          for (final k in group) {
            expect(find.text(text(l, k)), k == key ? findsOneWidget : findsNothing, reason: k);
          }
          expect(t.takeException(), isNull);
        }

        // İlerleme
        await show(const Scaffold(body: SingleChildScrollView(child: ProgressWeight())));
        only(progress, ['progress.weightPrivate', 'progress.weightBackupOn', 'progress.weightBackupPending']);

        // Kilo penceresi
        await show(Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => showWeightSheet(c), child: const Text('aç')))));
        await t.tap(find.text('aç'));
        await settle(t);
        only(sheet, ['energy.sheetBody', 'energy.sheetBodyBackup']);
        Navigator.of(t.element(find.byType(Slider))).pop();
        await settle(t);

        // Kontrol testi sonucu: bütün testler atlanır.
        await show(const CheckpointScreen(week: 0));
        final start = find.text(text(l, 'check.begin'));
        await t.ensureVisible(start);
        await t.tap(start);
        await settle(t);
        final skip = find.text(text(l, 'check.skip'));
        for (var i = 0; i < 10 && skip.evaluate().isNotEmpty; i++) {
          await t.ensureVisible(skip);
          await t.tap(skip);
          await settle(t);
        }
        only(prompt, ['check.weightPrompt', 'check.weightPromptBackup']);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 5));
      });
    }

    testWidgets('${l.languageCode} · anahtar değişince metin hemen değişir (İlerleme ve profil)', (t) async {
      final p = await pump(t, const Scaffold(body: SingleChildScrollView(child: ProgressWeight())), l, backup: false, signedIn: true);
      expect(find.text(text(l, 'progress.weightPrivate')), findsOneWidget);
      await t.tap(find.byType(Switch));
      await settle(t);
      expect(p.metricsConsent, isTrue);
      expect(find.text(text(l, 'progress.weightBackupOn')), findsOneWidget);
      await t.tap(find.byType(Switch));
      await settle(t);
      expect(p.toCloud().containsKey('metrics'), isFalse);
      expect(find.text(text(l, 'progress.weightPrivate')), findsOneWidget);

      for (final on in [true, false]) {
        await pump(t, const EvenlyProfileScreen(), l, backup: on, signedIn: true);
        expect(find.text(text(l, on ? 'progress.weightBackupOn' : 'progress.weightPrivate')), findsOneWidget);
        expect(find.text(text(l, on ? 'progress.weightPrivate' : 'progress.weightBackupOn')), findsNothing);
      }
    });
  }

  test('yedek açık metinleri "yalnızca bu cihazda" demez, hesabı söyler', () {
    const account = {'tr': 'hesab', 'en': 'account', 'de': 'Konto', 'es': 'cuenta'};
    const onlyHere = {'tr': 'nızca bu cihaz', 'en': 'device only', 'de': 'nur auf diesem', 'es': 'solo en este'};
    for (final l in _locales) {
      for (final k in ['progress.weightBackupOn', 'energy.sheetBodyBackup', 'check.weightPromptBackup']) {
        expect(text(l, k), contains(account[l.languageCode]!), reason: '$l $k');
        expect(text(l, k), isNot(contains(onlyHere[l.languageCode]!)), reason: '$l $k');
      }
    }
  });
}
