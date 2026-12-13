import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:breathe_flow/evenly/premium/evenly_paywall.dart';
import 'package:breathe_flow/services/billing_analytics.dart';
import 'package:breathe_flow/services/entitlement_cache.dart';
import 'package:breathe_flow/services/payment_service.dart';
import 'package:breathe_flow/services/purchase_verifier.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

PricingPhaseWrapper phase(int micros, String period, {String price = '₺0'}) => PricingPhaseWrapper(
      billingCycleCount: 1,
      billingPeriod: period,
      formattedPrice: price,
      priceAmountMicros: micros,
      priceCurrencyCode: 'TRY',
      recurrenceMode: RecurrenceMode.infiniteRecurring,
    );

/// Play'in bir abonelik için döndürdüğü kayıtlar: her teklif ayrı ProductDetails.
List<GooglePlayProductDetails> sub(String id, List<SubscriptionOfferDetailsWrapper> offers) => GooglePlayProductDetails.fromProductDetails(
      ProductDetailsWrapper(description: '', name: id, productId: id, productType: ProductType.subs, title: id, subscriptionOfferDetails: offers),
    );

SubscriptionOfferDetailsWrapper basePlan(String basePlanId, int micros, String period, String price) =>
    SubscriptionOfferDetailsWrapper(basePlanId: basePlanId, offerTags: const [], offerIdToken: 'tok-$basePlanId', pricingPhases: [phase(micros, period, price: price)]);

SubscriptionOfferDetailsWrapper trialOffer(String basePlanId, int micros, String price) => SubscriptionOfferDetailsWrapper(
      basePlanId: basePlanId,
      offerId: 'trial7',
      offerTags: const [],
      offerIdToken: 'tok-trial',
      pricingPhases: [phase(0, 'P7D'), phase(micros, 'P1Y', price: price)],
    );

PurchaseDetails purchase(String productId, PurchaseStatus status, {String id = 'GPA.1', String token = ''}) => PurchaseDetails(
      purchaseID: id,
      productID: productId,
      verificationData: PurchaseVerificationData(localVerificationData: '', serverVerificationData: token, source: 'google_play'),
      transactionDate: '1',
      status: status,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final events = <(String, Map<String, dynamic>)>[];
  // Gerçek Play eklentisi testte kurulmaz: InAppPurchase platformsuz oluşturulur
  // (yalnız completePurchase gibi çağrılarda gerekir; testlerde çağrılmaz).
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  InAppPurchase.instance;
  debugDefaultTargetPlatformOverride = null;
  final svc = PaymentService.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    events.clear();
    BillingAnalytics.sink = (n, p) async => events.add((n, p));
    PurchaseVerifier.instance = null;
    svc.debugReset();
    svc.setCurrentUserId('u1');
    svc.paywallSource = 'coach';
  });

  group('Play teklifleri', () {
    final yearly = [
      ...sub('premium_yearly', [trialOffer('yearly', 999990000, '₺999,99'), basePlan('yearly', 999990000, 'P1Y', '₺999,99')])
    ];
    final monthly = sub('premium_monthly', [basePlan('monthly', 149990000, 'P1M', '₺149,99')]);

    test('taban plan offerId olmayan teklif; deneme yalnız yıllıkta ve gerçek offerToken ile', () {
      svc.debugSetProducts([...yearly, ...monthly]);
      final base = svc.basePlanOf('premium_yearly') as GooglePlayProductDetails;
      expect(base.offerToken, 'tok-yearly');
      expect(base.price, '₺999,99');
      final trial = svc.freeTrialOf('premium_yearly') as GooglePlayProductDetails;
      expect(trial.offerToken, 'tok-trial');
      expect(svc.trialDaysOf('premium_yearly'), 7);
      expect(svc.freeTrialOf('premium_monthly'), isNull, reason: 'aylıkta doğrudan satın alma');
    });

    test('denemeye uygun olmayan kullanıcıya deneme gösterilmez', () {
      // Play daha önce deneme kullananlara deneme teklifini döndürmez.
      svc.debugSetProducts([...sub('premium_yearly', [basePlan('yearly', 999990000, 'P1Y', '₺999,99')]), ...monthly]);
      expect(svc.freeTrialOf('premium_yearly'), isNull);
      expect(svc.trialDaysOf('premium_yearly'), isNull);
    });

    test('aylık planda deneme teklifi olsa bile kullanılmaz', () {
      svc.debugSetProducts(sub('premium_monthly', [trialOffer('monthly', 149990000, '₺149,99'), basePlan('monthly', 149990000, 'P1M', '₺149,99')]));
      expect(svc.freeTrialOf('premium_monthly'), isNull);
      expect((svc.basePlanOf('premium_monthly') as GooglePlayProductDetails).offerToken, 'tok-monthly');
    });

    test('fiyat yoksa satın alma başlamaz', () async {
      svc.debugSetProducts(const []);
      expect(svc.basePlanOf('premium_yearly'), isNull);
    });
  });

  group('satın alma durumları ve Analytics', () {
    setUp(() => svc.debugSetProducts(const []));

    test('deneme satış sayılmaz; aynı satın alma bir kez kaydedilir; ilk kaynak korunur', () async {
      svc.debugSetPendingPurchase('premium_yearly', trial: true, source: 'coach');
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.purchased));
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.purchased)); // tekrar teslim
      final names = events.map((e) => e.$1).toList();
      expect(names.where((n) => n == BillingAnalytics.trialStarted).length, 1);
      expect(names, isNot(contains(BillingAnalytics.subscriptionStarted)));
      expect(events.first.$2['source'], 'coach');
      expect(await BillingAnalytics.firstSource(), 'coach');

      svc.debugSetPendingPurchase('premium_monthly', trial: false, source: 'journey');
      await svc.debugHandlePurchase(purchase('premium_monthly', PurchaseStatus.purchased, id: 'GPA.2'));
      expect(events.last.$1, BillingAnalytics.subscriptionStarted);
      expect(events.last.$2['first_source'], 'coach');
    });

    test('vazgeçme, ödeme reddi ve bekleyen ödeme premium vermez', () async {
      await svc.debugHandlePurchase(purchase('premium_monthly', PurchaseStatus.canceled));
      expect(svc.isPremiumActive, isFalse);
      expect(svc.purchasePending, isFalse);
      await svc.debugHandlePurchase(purchase('premium_monthly', PurchaseStatus.error)..error = IAPError(source: 'google_play', code: 'declined', message: 'x'));
      expect(svc.isPremiumActive, isFalse);
      await svc.debugHandlePurchase(purchase('premium_monthly', PurchaseStatus.pending));
      expect(svc.isPremiumActive, isFalse);
      expect(svc.purchasePending, isTrue);
      expect(events.map((e) => e.$1), [BillingAnalytics.purchaseCancelled, BillingAnalytics.purchaseFailed, BillingAnalytics.purchasePending]);
      expect(events[1].$2['code'], 'declined');
    });

    test('Analytics parametrelerinde token ya da hesap kimliği yok', () async {
      svc.debugSetPendingPurchase('premium_yearly', trial: false);
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.purchased, id: 'GPA.9'));
      for (final (_, p) in events) {
        expect(p.keys, everyElement(isIn(['source', 'first_source', 'plan', 'code', 'trial', 'product_id'])));
        expect(p.values.join(), isNot(contains('u1')));
      }
    });

    test('başarılı satın alma doğrulama zamanını ve hesabı kaydeder', () async {
      svc.debugSetPendingPurchase('premium_yearly', trial: false);
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.purchased, id: 'GPA.3'));
      final snap = await EntitlementSnapshot.load();
      expect(snap.active, isTrue);
      expect(snap.ownerUid, 'u1');
      expect(snap.verifiedAt, isNotNull);
      expect(snap.expiresAt, isNull, reason: 'bitiş cihazda uydurulmaz');
    });

    test('sunucu doğrulaması açıkken sunucunun kararı geçerli (iade/iptal sonrası premium yok)', () async {
      PurchaseVerifier.instance = _FakeVerifier(const VerifiedEntitlement(isPremium: false));
      final p = purchase('premium_yearly', PurchaseStatus.purchased, id: 'GPA.4', token: 'token-123');
      await svc.debugHandlePurchase(p);
      expect(svc.isPremiumActive, isFalse);
      expect((await EntitlementSnapshot.load()).source, 'server');
    });
  });

  group('çevrimdışı tolerans', () {
    final now = DateTime.utc(2026, 12, 13, 12);
    EntitlementSnapshot snap({DateTime? verified, DateTime? expires, String owner = 'u1', bool active = true}) =>
        EntitlementSnapshot(active: active, ownerUid: owner, verifiedAt: verified ?? now.subtract(const Duration(days: 1)), expiresAt: expires);

    test('son doğrulama 7 gün içindeyse premium sürer, sonra kapanır', () {
      expect(snap().usableOffline('u1', now), isTrue);
      expect(snap(verified: now.subtract(const Duration(days: 7))).usableOffline('u1', now), isTrue);
      expect(snap(verified: now.subtract(const Duration(days: 7, minutes: 1))).usableOffline('u1', now), isFalse);
    });

    test('bilinen bitiş aşılamaz', () {
      expect(snap(expires: now.subtract(const Duration(minutes: 1))).usableOffline('u1', now), isFalse);
      expect(snap(expires: now.add(const Duration(days: 3))).usableOffline('u1', now), isTrue);
    });

    test('hesap değişince önceki kullanıcının erişimi geçmez; oturum yoksa yok', () {
      expect(snap().usableOffline('u2', now), isFalse);
      expect(snap().usableOffline(null, now), isFalse);
    });

    test('saat geri alınırsa ya da kayıt pasifse premium yok', () {
      expect(snap(verified: now.add(const Duration(hours: 2))).usableOffline('u1', now), isFalse);
      expect(snap(active: false).usableOffline('u1', now), isFalse);
      expect(FreeTier.offlineGrace, const Duration(days: 7));
    });

    test('kayıt cihazda saklanır ve okunur', () async {
      await snap(expires: now.add(const Duration(days: 30))).save();
      final back = await EntitlementSnapshot.load();
      expect(back.usableOffline('u1', now), isTrue);
      await EntitlementSnapshot.clear();
      expect((await EntitlementSnapshot.load()).active, isFalse);
    });
  });

  group('premium ekranı', () {
    test('kilitli özellik öne çıkar', () {
      expect(EvenlyPaywall.featureFor('coach'), 0);
      expect(EvenlyPaywall.featureFor('journey'), 1);
      expect(EvenlyPaywall.featureFor('kcal'), 2);
      expect(EvenlyPaywall.featureFor('custom_session'), 3);
      expect(EvenlyPaywall.featureFor('program'), 3);
      expect(EvenlyPaywall.featureFor('sounds'), 4);
      expect(EvenlyPaywall.featureFor('intro'), isNull);
    });

    test('satın alma hesabı uid özetiyle bağlanır (ham uid gitmez)', () {
      final a = PurchaseVerifier.accountIdFor('u1');
      expect(a.length, 64);
      expect(a, isNot(contains('u1')));
      expect(PurchaseVerifier.accountIdFor('u1'), a);
      expect(PurchaseVerifier.accountIdFor('u2'), isNot(a));
    });
  });

  group('deneme teklifi doğrulaması', () {
    final monthly = sub('premium_monthly', [basePlan('monthly', 149990000, 'P1M', '₺149,99')]);
    SubscriptionOfferDetailsWrapper offer(List<PricingPhaseWrapper> phases, {String basePlanId = 'yearly', String? offerId = 'trial7', String token = 'tok-trial'}) =>
        SubscriptionOfferDetailsWrapper(basePlanId: basePlanId, offerId: offerId, offerTags: const [], offerIdToken: token, pricingPhases: phases);
    void setYearly(SubscriptionOfferDetailsWrapper trial) =>
        svc.debugSetProducts([...sub('premium_yearly', [trial, basePlan('yearly', 999990000, 'P1Y', '₺999,99')]), ...monthly]);

    test('arada indirimli dönem olan teklif deneme sayılmaz', () {
      setYearly(offer([phase(0, 'P7D'), phase(499990000, 'P1Y', price: '₺499,99'), phase(999990000, 'P1Y', price: '₺999,99')]));
      expect(svc.freeTrialOf('premium_yearly'), isNull);
    });

    test('deneme sonrası fiyat ya da dönem taban planla aynı değilse deneme yok', () {
      setYearly(offer([phase(0, 'P7D'), phase(899990000, 'P1Y', price: '₺899,99')]));
      expect(svc.freeTrialOf('premium_yearly'), isNull);
      setYearly(offer([phase(0, 'P7D'), phase(999990000, 'P1M', price: '₺999,99')]));
      expect(svc.freeTrialOf('premium_yearly'), isNull);
    });

    test('başka taban planın teklifi, offerId ya da token yoksa deneme yok', () {
      setYearly(offer([phase(0, 'P7D'), phase(999990000, 'P1Y')], basePlanId: 'yearly-legacy'));
      expect(svc.freeTrialOf('premium_yearly'), isNull);
      setYearly(offer([phase(0, 'P7D'), phase(999990000, 'P1Y')], token: ''));
      expect(svc.freeTrialOf('premium_yearly'), isNull);
    });

    test('gerçek süre gösterilir; ay gibi belirsiz süre güne çevrilmez', () {
      setYearly(offer([phase(0, 'P2W'), phase(999990000, 'P1Y', price: '₺999,99')]));
      expect(svc.trialDaysOf('premium_yearly'), 14);
      setYearly(offer([phase(0, 'P1M'), phase(999990000, 'P1Y', price: '₺999,99')]));
      expect(svc.freeTrialOf('premium_yearly'), isNull);
      expect(PaymentService.periodDays('P7D'), 7);
      expect(PaymentService.periodDays('P1W3D'), 10);
      expect(PaymentService.periodDays('P1Y'), isNull);
      expect(PaymentService.periodDays('P'), isNull);
    });

    test('gösterilen deneme ile satın alınan offerToken aynı teklif', () {
      setYearly(offer([phase(0, 'P7D'), phase(999990000, 'P1Y', price: '₺999,99')], token: 'tok-T'));
      final shown = svc.freeTrialOf('premium_yearly') as GooglePlayProductDetails;
      expect(shown.offerToken, 'tok-T');
      expect(svc.trialDaysOf('premium_yearly'), 7);
      expect(svc.basePlanOf('premium_yearly')!.price, '₺999,99');
    });
  });

  group('hesap ve sunucu güvenliği', () {
    test('satın alma yalnız kendi hesabına premium verir', () {
      final mine = PurchaseVerifier.accountIdFor('u1');
      expect(PaymentService.purchaseBelongsTo(accountId: mine, owner: null, uid: 'u1'), isTrue);
      expect(PaymentService.purchaseBelongsTo(accountId: mine, owner: 'u1', uid: 'u2'), isFalse);
      expect(PaymentService.purchaseBelongsTo(accountId: PurchaseVerifier.accountIdFor('u2'), owner: 'u1', uid: 'u1'), isFalse,
          reason: 'Play hesabı kimliği önceliklidir');
      // Eski satın almalar (hesap kimliği yok): cihazdaki sahip
      expect(PaymentService.purchaseBelongsTo(accountId: null, owner: 'u1', uid: 'u2'), isFalse);
      expect(PaymentService.purchaseBelongsTo(accountId: '', owner: null, uid: 'u2'), isTrue, reason: 'yeniden kurulum');
      expect(PaymentService.purchaseBelongsTo(accountId: mine, owner: null, uid: null), isFalse);
    });

    test('geri yüklenen satın alma başka hesaba aitse premium açılmaz (eski hata)', () async {
      SharedPreferences.setMockInitialValues({'purchase_owner_user_id': 'u0'});
      await svc.loadPremiumStatus();
      svc.setCurrentUserId('u1');
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.restored, id: 'GPA.R1'));
      expect(svc.isPremiumActive, isFalse);
    });

    test('sunucu reddi cihaz listesiyle geçersiz kılınamaz (geri yükleme)', () async {
      PurchaseVerifier.instance = _FakeVerifier(const VerifiedEntitlement(isPremium: false, rejected: true));
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.restored, id: 'GPA.R2', token: 'token-r2'));
      expect(svc.isPremiumActive, isFalse);
      expect((await EntitlementSnapshot.load()).active, isFalse);
    });

    test('sunucuya ulaşılamazsa geri yüklemede önceki doğrulanmış durum geçerli', () async {
      final verified = DateTime.now().subtract(const Duration(days: 2));
      await EntitlementSnapshot(active: true, ownerUid: 'u1', verifiedAt: verified, expiresAt: DateTime.now().add(const Duration(days: 20)), source: 'server').save();
      PurchaseVerifier.instance = _FakeVerifier(null);
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.restored, id: 'GPA.R3', token: 'token-r3'));
      expect(svc.isPremiumActive, isTrue);
      expect((await EntitlementSnapshot.load()).verifiedAt!.difference(verified).inSeconds.abs(), lessThan(1),
          reason: 'ulaşılamayan sunucu yeni "doğrulandı" kaydı yazmaz');

      await EntitlementSnapshot(active: true, ownerUid: 'u1', verifiedAt: DateTime.now().subtract(const Duration(days: 8)), source: 'server').save();
      await svc.debugHandlePurchase(purchase('premium_yearly', PurchaseStatus.restored, id: 'GPA.R4', token: 'token-r4'));
      expect(svc.isPremiumActive, isFalse, reason: '7 günden eski doğrulama yetmez');
    });

    test('yalnız sunucunun bilerek verdiği ret kalıcıdır; deploy edilmemiş fonksiyon ret sayılmaz', () {
      expect(VerifiedEntitlement.rejectCodes, {'permission-denied', 'failed-precondition', 'invalid-argument'});
      expect(VerifiedEntitlement.rejectCodes.contains('not-found'), isFalse);
      expect(VerifiedEntitlement.rejectCodes.contains('unavailable'), isFalse);
    });

    test('sunucu açıkken bitiş olayı cihazdan da sayılmaz (çift sayım yok)', () {
      expect(BillingAnalytics.serverEvents, containsAll([BillingAnalytics.subscriptionExpired, BillingAnalytics.trialExpired]));
    });
  });

  group('BillingAnalytics', () {
    test('logOnce aynı anahtarı ikinci kez yazmaz', () async {
      expect(await BillingAnalytics.logOnce('subscription_renewed', 'server|e1'), isTrue);
      expect(await BillingAnalytics.logOnce('subscription_renewed', 'server|e1'), isFalse);
      expect(events.length, 1);
    });
  });
}

class _FakeVerifier implements PurchaseVerifier {
  final VerifiedEntitlement? result;
  _FakeVerifier(this.result);
  @override
  Future<VerifiedEntitlement?> verify({required String productId, required String purchaseToken}) async => result;
  @override
  Future<VerifiedEntitlement?> status() async => result;
  @override
  Future<List<CoachCredit>?> claimCoachSession(String sessionId) async => null;
}
