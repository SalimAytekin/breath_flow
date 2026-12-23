// Ödeme ekranı ve hesap pencereleri: ödenecek tutar düğmenin üstünde görünür,
// fiyat gelmeden satın alma açılmaz, kritik düğmeler küçük ekranda kalır.
import 'dart:async';

import 'package:breathe_flow/evenly/premium/evenly_paywall.dart';
import 'package:breathe_flow/evenly/premium/premium_celebration.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/providers/auth_provider.dart';
import 'package:breathe_flow/providers/premium_provider.dart';
import 'package:breathe_flow/services/payment_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show ProductDetails;
import 'package:provider/provider.dart';

import 'ux_harness.dart';

class _Auth extends ChangeNotifier implements AuthProvider {
  @override
  bool get isAuthenticated => true;
  @override
  bool get isSignedIn => true;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Prem extends ChangeNotifier implements PremiumProvider {
  @override
  bool get isPremiumUser => false;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

ProductDetails _p(String id, String price, double raw) =>
    ProductDetails(id: id, title: id, description: '', price: price, rawPrice: raw, currencyCode: 'TRY', currencySymbol: '₺');

Future<void> _paywall(WidgetTester t) async {
  await pumpUx(
    t,
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth()),
        ChangeNotifierProvider<PremiumProvider>(create: (_) => _Prem()),
      ],
      child: const EvenlyPaywall(),
    ),
  );
  await t.pump(const Duration(milliseconds: 500));
  // Testte mağaza bağlantısı yok; yalnız onun hatası yutulur.
  final e = t.takeException();
  if (e != null && !'$e'.contains('in_app_purchase')) fail('$e');
}

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    // Mağaza eklentisi testte yok: bağlantı hatası testlerin bölgesine düşmesin.
    runZonedGuarded(() => PaymentService.instance, (_, __) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  tearDown(() => PaymentService.instance.debugSetProducts([], available: false));

  testWidgets('seçili planın tutarı düğmenin üstünde yazar ve seçimle değişir', (t) async {
    PaymentService.instance.debugSetProducts([_p('premium_yearly', '₺1.200', 1200), _p('premium_monthly', '₺200', 200)]);
    await _paywall(t);
    expect(find.textContaining('₺1.200 · ${'ev.pay.perYear'.tr()}'), findsOneWidget);
    final monthly = find.text('ev.pay.monthly'.tr());
    await t.scrollUntilVisible(monthly, 200, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(t.element(monthly), alignment: 0.5); // üst çubuğun altında kalmasın
    await t.pump();
    await t.tap(monthly);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('₺200 · ${'ev.pay.perMonth'.tr()}'), findsOneWidget);
    expect(find.text('ev.pay.legal'.tr(), skipOffstage: false), findsOneWidget, reason: 'yenileme koşulu yazar');
  });

  testWidgets('fiyat gelmediyse satın alma yerine yeniden dene çıkar', (t) async {
    PaymentService.instance.debugSetProducts([], available: false);
    await _paywall(t);
    expect(find.text('ev.pay.retry'.tr()), findsOneWidget);
    expect(find.text('ev.pay.cta'.tr()), findsNothing);
    expect(find.text('ev.pay.continueFree'.tr()), findsOneWidget);
  });

  testWidgets('kutlama penceresi küçük ekranda da düğmesiyle kapanır', (t) async {
    await pumpUx(t, Builder(builder: (c) => TextButton(onPressed: () => showPremiumCelebration(c), child: const Text('aç'))), size: const Size(320, 480));
    await t.tap(find.text('aç'));
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
    final go = find.widgetWithText(EvButton, 'ev.pay.celebrateGo'.tr());
    expect(t.getBottomLeft(go).dy, lessThanOrEqualTo(480));
    await t.tap(go);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('ev.pay.celebrateTitle'.tr()), findsNothing);
  });
}
