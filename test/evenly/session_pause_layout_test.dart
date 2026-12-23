import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/ui/safety_stop_view.dart';
import 'package:breathe_flow/features/body/ui/session_pause.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// Duraklatma, onay, ağrı ve güvenlik sonucu: dört ekran boyu × dört dil × üç
/// yazı ölçeği. Yalnız taşma değil: kritik düğmeler kaydırmadan gerçekten
/// dokunulabilir mi, dokununca doğru sonucu verir mi, metin kesiliyor mu.
/// (Uygulama yazı ölçeğini 1,3'te sınırlar; 1,5 burada pay olarak sınanır.)
const _sizes = [Size(320, 640), Size(360, 640), Size(360, 800), Size(412, 915)];
const _locales = [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')];
const _scales = [1.0, 1.3, 1.5];

Object? _result;

Future<void> _open(WidgetTester t, Future<Object?> Function(BuildContext) go, Size size, Locale locale, double scale) async {
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  t.view.padding = FakeViewPadding(top: 28 * t.view.devicePixelRatio, bottom: 24 * t.view.devicePixelRatio);
  addTearDown(t.view.resetPadding);
  _result = 'açık';
  await pumpUx(
    t,
    Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () async => _result = await go(c), child: const Text('AÇ'))))),
    size: size,
    locale: locale,
  );
  await _reopen(t);
}

Future<void> _reopen(WidgetTester t) async {
  _result = 'açık';
  await t.tap(find.text('AÇ'));
  await t.pumpAndSettle();
}

/// Metnin ortasına değil düğmenin dört köşesine yakın noktalara da dokunulabilir mi?
void _reachable(WidgetTester t, Finder text, Size size, {double min = 48}) {
  final button = find.ancestor(of: text, matching: find.byType(InkWell)).first;
  final r = t.getRect(button);
  expect(r.height, greaterThanOrEqualTo(min), reason: 'dokunma alanı');
  expect(r.top, greaterThanOrEqualTo(28));
  expect(r.bottom, lessThanOrEqualTo(size.height - 24));
  final target = t.renderObject(button);
  for (final p in [r.center, r.topLeft + const Offset(16, 8), r.bottomRight - const Offset(16, 8)]) {
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, p, t.view.viewId);
    expect(hit.path.any((e) => e.target == target), isTrue, reason: 'örtülü ya da ekran dışında: $p');
  }
}

/// Kesilen metin yok (tek satırlık hareket adı başlığı hariç).
void _uncut(WidgetTester t, {Set<String> except = const {}}) {
  for (final p in t.renderObjectList<RenderParagraph>(find.descendant(of: find.byType(SafeArea).last, matching: find.bySubtype<RichText>()))) {
    if (except.contains(p.text.toPlainText())) continue;
    expect(p.didExceedMaxLines, isFalse, reason: p.text.toPlainText());
  }
}

void main() {
  setUpAll(uxSetUpAll);

  /// Bu dildeki en uzun hareket adları: en zor yerleşim.
  List<Exercise> longest(String lang) => [...uxContent.exerciseList]..sort((a, b) => b.name.of(lang).length.compareTo(a.name.of(lang).length));

  for (final locale in _locales) {
    testWidgets('duraklatma ve onay: ${locale.languageCode}', (t) async {
      final lang = locale.languageCode;
      final name = longest(lang).first.name.of(lang);
      for (final size in _sizes) {
        for (final scale in _scales) {
          final header = '$name · Set 2 / 3';
          await _open(
            t,
            (c) => showPausePanel(
              c,
              exercise: name,
              detail: 'Set 2 / 3',
              canEase: true,
              canSwap: true,
              endNote: '${'ev.player.endSaved'.tr()} ${'ev.player.endKept'.tr()}',
            ),
            size,
            locale,
            scale,
          );
          final where = '$size ×$scale';
          expect(t.takeException(), isNull, reason: where);
          _uncut(t, except: {header});
          // Kaydırmadan: devam, ağrı ve bitir.
          for (final k in ['ev.player.resume', 'ev.pain.button', 'ev.player.end']) {
            _reachable(t, find.text(k.tr()), size);
          }
          // Öbür seçenekler: gerekirse kaydırınca, ve doğru sonuçla.
          for (final (label, action) in [
            ('ev.player.tooHard'.tr(), PauseAction.easier),
            ('ev.swap.title'.tr(), PauseAction.swap),
            ('ev.player.skipExercise'.tr(), PauseAction.skipItem),
            ('ev.pain.button'.tr(), PauseAction.pain),
            ('ev.player.resume'.tr(), PauseAction.resume),
          ]) {
            await t.ensureVisible(find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first);
            await t.pumpAndSettle();
            await t.tap(find.text(label));
            await t.pumpAndSettle();
            expect(_result, action, reason: '$where $label');
            await _reopen(t);
          }
          // Onay: tek dokunuş bitirmez; iki düğme de kaydırmadan erişilir.
          final end = t.getCenter(find.text('ev.player.end'.tr()));
          await t.tapAt(end);
          await t.pump();
          await t.pump(const Duration(milliseconds: 250));
          await t.tapAt(end); // çift dokunuş
          await t.pumpAndSettle();
          await t.pump(const Duration(milliseconds: 500));
          expect(_result, 'açık', reason: where);
          expect(t.takeException(), isNull, reason: where);
          _uncut(t);
          _reachable(t, find.text('ev.player.resume'.tr()), size);
          _reachable(t, find.text('ev.player.end'.tr()), size);
          await t.tap(find.text('ev.player.end'.tr()));
          await t.pumpAndSettle();
          expect(_result, PauseAction.end, reason: where);
        }
      }
    });

    testWidgets('ağrı: ${locale.languageCode}', (t) async {
      final lang = locale.languageCode;
      final alt = [for (final e in longest(lang).take(3)) (id: e.id, name: e.name.of(lang))];
      for (final size in _sizes) {
        for (final scale in _scales) {
          await _open(t, (c) => showPainPanel(c, alternatives: alt), size, locale, scale);
          final where = '$size ×$scale';
          expect(t.takeException(), isNull, reason: where);
          _uncut(t);
          // Belirtiler ve seansı bitirme, açılır açılmaz ve kaydırmadan.
          expect(find.text('ev.pain.redFlags'.tr()).hitTestable(), findsOneWidget, reason: where);
          _reachable(t, find.text('ev.pain.severe'.tr()), size, min: 64);
          expect(find.byType(GlassPanel), findsNothing);
          for (final (label, value) in [
            ('ev.pain.severe'.tr(), 'severe'),
            for (final a in alt) (a.name, 'alt:${a.id}'),
            ('ev.pain.remove'.tr(), 'remove'),
            ('ev.pain.notPain'.tr(), null),
          ]) {
            await t.ensureVisible(find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first);
            await t.pumpAndSettle();
            _reachable(t, find.text(label), size);
            await t.tap(find.text(label));
            await t.pumpAndSettle();
            expect(_result, value, reason: '$where $label');
            await _reopen(t);
          }
          // Dışarı dokunmak ne devam ne bitir demektir.
          await t.tapAt(Offset(size.width / 2, 14));
          await t.pumpAndSettle();
          expect(_result, isNull);
        }
      }
    });

    testWidgets('güvenlik sonucu: ${locale.languageCode}', (t) async {
      for (final size in _sizes) {
        for (final scale in _scales) {
          var done = 0;
          await _open(t, (c) async => null, size, locale, scale);
          await pumpUx(
            t,
            Builder(
              builder:
                  (_) => SafetyStopView(
                    session: 'Tüm vücut (bacak, sırt ve omuz)',
                    facts: '6 dk 12 sn · 2',
                    note: 'ev.summary.notRecorded'.tr(),
                    onDone: () => done++,
                  ),
            ),
            size: size,
            locale: locale,
          );
          final where = '$size ×$scale';
          expect(t.takeException(), isNull, reason: where);
          _uncut(t);
          final w = t.getRect(find.text('ev.pain.safetyMessage'.tr()));
          final b = find.text('ev.summary.done'.tr());
          expect(w.bottom, lessThan(t.getRect(b).top), reason: '$where: uyarı kaydırmadan tamamen görünür');
          _reachable(t, b, size);
          await t.tap(b);
          expect(done, 1);
        }
      }
    });
  }

  testWidgets('duraklatma: istenen sıra; uygun seçenek yoksa düğmesi de yok', (t) async {
    double y(String k) => t.getTopLeft(find.text(k.tr())).dy;
    Future<void> open(bool all) => _open(
      t,
      (c) => showPausePanel(c, exercise: 'Squat', detail: 'Set 1 / 3', canEase: all, canSwap: all, endNote: ''),
      const Size(412, 915),
      const Locale('tr', 'TR'),
      1,
    );
    await open(true);
    final order = [for (final k in ['ev.player.resume', 'ev.player.tooHard', 'ev.swap.title', 'ev.player.skipExercise', 'ev.pain.button', 'ev.player.end']) y(k)];
    expect(order, [...order]..sort());
    await t.pumpWidget(const SizedBox());
    await open(false);
    expect(find.text('ev.player.tooHard'.tr()), findsNothing);
    expect(find.text('ev.swap.title'.tr()), findsNothing);
    expect(find.text('ev.player.skipExercise'.tr()), findsOneWidget);
    expect(find.text('ev.pain.button'.tr()), findsOneWidget);
  });

  test('güvenlik yüzeylerinde kontrast en az 7:1', () {
    double l(Color c) => c.computeLuminance();
    double ratio(Color a, Color b) => l(a) > l(b) ? (l(a) + 0.05) / (l(b) + 0.05) : (l(b) + 0.05) / (l(a) + 0.05);
    expect(ratio(SafetyColors.text, SafetyColors.surface), greaterThan(7));
    expect(ratio(SafetyColors.text, SafetyColors.sheet), greaterThan(7));
    expect(ratio(SafetyColors.accent, SafetyColors.quiet), greaterThan(7), reason: 'seansı bitir düğmesi');
    expect(ratio(SafetyColors.accent, const Color(0xFF2B4A3A)), greaterThan(4.5), reason: 'duraklatmadaki ağrı satırı');
    for (final c in [SafetyColors.surface, SafetyColors.sheet, SafetyColors.quiet]) {
      expect(c.a, 1, reason: 'opak');
    }
  });
}
