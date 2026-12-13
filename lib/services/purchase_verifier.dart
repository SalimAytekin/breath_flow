import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:crypto/crypto.dart';

import '../evenly/access/free_tier.dart';

/// Sunucunun (Cloud Functions, functions/src/index.ts) doğruladığı abonelik.
class VerifiedEntitlement {
  final bool isPremium;
  final DateTime? expiresAt;
  final String? productId;

  /// Şu an ücretsiz deneme döneminde mi (Play `offerPhase`).
  final bool inTrial;

  /// Sunucu satın almayı açıkça REDDETTİ (başka hesaba bağlı, ürün uyuşmuyor,
  /// test satın alması...). Cihazdaki satın alma listesi bunu geçersiz kılamaz.
  final bool rejected;
  const VerifiedEntitlement({required this.isPremium, this.expiresAt, this.productId, this.inTrial = false, this.rejected = false});

  /// Sunucunun BİLEREK döndürdüğü kalıcı ret kodları (functions/src/entitlement.ts
  /// VerificationError). Diğerleri (ağ, zaman aşımı, internal, fonksiyon henüz
  /// deploy edilmemişken not-found, oturum jetonu yenilenirken unauthenticated)
  /// "ulaşılamadı" sayılır ve null döner.
  static const rejectCodes = {'permission-denied', 'failed-precondition', 'invalid-argument'};

  static VerifiedEntitlement? fromMap(Object? m) {
    if (m is! Map) return null;
    final exp = m['expiresAt'];
    return VerifiedEntitlement(
      isPremium: m['isPremium'] == true,
      expiresAt: exp is String ? DateTime.tryParse(exp) : null,
      productId: m['productId'] as String?,
      inTrial: m['inTrial'] == true,
    );
  }
}

/// Sunucu doğrulaması. VARSAYILAN KAPALI: Cloud Functions deploy edilip Play
/// Console bağlandıktan sonra `--dart-define=EVENLY_SERVER_VERIFY=true` ile
/// açılır (docs/release/PREMIUM_SERVER_SETUP.md). Kapalıyken uygulama yalnız
/// cihazdaki Google Play sorgusuyla çalışır.
abstract class PurchaseVerifier {
  static const enabled = bool.fromEnvironment('EVENLY_SERVER_VERIFY');

  /// Etkin doğrulayıcı (kapalıysa null). Testlerde değiştirilebilir.
  static PurchaseVerifier? instance = enabled ? CloudPurchaseVerifier() : null;

  /// Google Play satın almasına bağlanan hesap özeti (BillingFlowParams
  /// obfuscatedAccountId). Ham uid Play'e gitmez; sunucu aynı özeti hesaplayıp
  /// satın almanın bu hesaba ait olduğunu doğrular (functions: accountIdFor).
  static String accountIdFor(String uid) => sha256.convert(utf8.encode('evenly:$uid')).toString().substring(0, 64);

  /// Satın alma tokenını sunucuda doğrular. Hata/çevrimdışı: null.
  Future<VerifiedEntitlement?> verify({required String productId, required String purchaseToken});

  /// Hesabın sunucudaki güncel premium durumu (RTDN ile güncel tutulur).
  Future<VerifiedEntitlement?> status();

  /// Kamera koçu oturumunu sunucu saatiyle kaydeder; hesabın defterini döner.
  Future<List<CoachCredit>?> claimCoachSession(String sessionId);
}

class CloudPurchaseVerifier implements PurchaseVerifier {
  static const region = 'europe-west1';
  FirebaseFunctions get _fn => FirebaseFunctions.instanceFor(region: region);

  Future<Object?> _call(String name, Map<String, dynamic> data) async {
    final r = await _fn.httpsCallable(name, options: HttpsCallableOptions(timeout: const Duration(seconds: 15))).call(data);
    return r.data;
  }

  @override
  Future<VerifiedEntitlement?> verify({required String productId, required String purchaseToken}) async {
    try {
      return VerifiedEntitlement.fromMap(await _call('verifyPlayPurchase', {'productId': productId, 'purchaseToken': purchaseToken}));
    } on FirebaseFunctionsException catch (e) {
      return VerifiedEntitlement.rejectCodes.contains(e.code) ? const VerifiedEntitlement(isPremium: false, rejected: true) : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<VerifiedEntitlement?> status() async {
    try {
      return VerifiedEntitlement.fromMap(await _call('premiumStatus', const {}));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<CoachCredit>?> claimCoachSession(String sessionId) async {
    try {
      final r = await _call('claimCoachSession', {'sessionId': sessionId});
      if (r is! Map || r['credits'] is! List) return null;
      return [for (final c in r['credits'] as List) CoachCredit.fromJson(c)].whereType<CoachCredit>().toList();
    } catch (_) {
      return null;
    }
  }
}
