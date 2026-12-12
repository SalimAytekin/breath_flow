import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/analytics/analytics_service.dart';
import 'purchase_verifier.dart';

/// Abonelik ve premium ekranı olayları (Analytics).
///
/// Kurallar:
/// - Ücretsiz deneme satış sayılmaz: `trial_started` ayrı, ücretli başlangıç
///   `subscription_started`.
/// - Aynı satın alma/bildirim bir kez kaydedilir ([logOnce], kalıcı anahtar).
/// - İlk satın almayı getiren premium ekranı kaynağı korunur ([firstSource]).
/// - Gönderilen yalnız olay adı, kaynak (özellik adı), plan ve hata kodu:
///   satın alma tokenı, hesap kimliği, sağlık/kamera verisi GİTMEZ
///   (ayrıca AnalyticsPrivacy filtresinden geçer).
abstract final class BillingAnalytics {
  static const paywallViewed = 'paywall_viewed';
  static const paywallDismissed = 'paywall_dismissed';
  static const purchaseStarted = 'purchase_started';
  static const purchaseCancelled = 'purchase_cancelled';
  static const purchaseFailed = 'purchase_failed';
  static const purchasePending = 'purchase_pending';
  static const trialStarted = 'trial_started';
  static const trialConverted = 'trial_converted';
  static const trialExpired = 'trial_expired';
  static const subscriptionStarted = 'subscription_started';
  static const subscriptionRenewed = 'subscription_renewed';
  static const subscriptionCancelled = 'subscription_cancelled';
  static const subscriptionExpired = 'subscription_expired';
  static const subscriptionRefunded = 'subscription_refunded';

  /// Sunucudan (RTDN) gelen olay türlerinin Analytics adları.
  static const serverEvents = {
    trialConverted,
    trialExpired,
    subscriptionRenewed,
    subscriptionCancelled,
    subscriptionExpired,
    subscriptionRefunded,
  };

  static const _loggedKey = 'evenly_billing_logged_v1';
  static const _firstSourceKey = 'evenly_first_paywall_source';
  static const _loggedCap = 300;

  /// Testlerde gerçek Analytics yerine.
  static Future<void> Function(String name, Map<String, dynamic> params)? sink;

  static Future<void> log(String name, [Map<String, dynamic> params = const {}]) async {
    final s = sink;
    if (s != null) return s(name, params);
    await AnalyticsService.instance.logEvent(name, params).catchError((_) {});
  }

  /// [key] daha önce kaydedildiyse hiçbir şey yapmaz (tekrarlı kayıt önlenir).
  /// Anahtar yalnız cihazda tutulur, Analytics'e gönderilmez.
  /// [sameAcross]: anahtar olay adından bağımsız (ör. aynı satın alma ikinci
  /// teslimde başka bir olay adıyla da kaydedilmesin).
  static Future<bool> logOnce(String name, String key, [Map<String, dynamic> params = const {}, bool sameAcross = false]) async {
    final p = await SharedPreferences.getInstance();
    final done = p.getStringList(_loggedKey) ?? const <String>[];
    final id = sameAcross ? key : '$name|$key';
    if (done.contains(id)) return false;
    final next = [...done, id];
    await p.setStringList(_loggedKey, next.length > _loggedCap ? next.sublist(next.length - _loggedCap) : next);
    await log(name, params);
    return true;
  }

  /// Satın almaya başlanan ilk premium ekranı kaynağı (bir kez yazılır).
  static Future<String> rememberFirstSource(String source) async {
    final p = await SharedPreferences.getInstance();
    final old = p.getString(_firstSourceKey);
    if (old != null) return old;
    await p.setString(_firstSourceKey, source);
    return source;
  }

  static Future<String?> firstSource() async => (await SharedPreferences.getInstance()).getString(_firstSourceKey);

  /// Sunucunun RTDN'den yazdığı abonelik olaylarını (users/{uid}/billing_events,
  /// yalnız sahibi okur) Analytics'e bir kez aktarır. Sunucu doğrulaması
  /// kapalıysa hiçbir şey yapmaz.
  static Future<void> syncServerEvents(String uid) async {
    if (PurchaseVerifier.instance == null) return;
    try {
      final q = await FirebaseFirestore.instance
          .collection('users/$uid/billing_events')
          .orderBy('at', descending: true)
          .limit(20)
          .get();
      final first = await firstSource();
      for (final d in q.docs.reversed) {
        final type = d.data()['type'];
        if (type is! String || !serverEvents.contains(type)) continue;
        await logOnce(type, 'server|${d.id}', {'product_id': d.data()['productId'] ?? 'unknown', 'first_source': first ?? 'other'});
      }
    } catch (_) {}
  }
}
