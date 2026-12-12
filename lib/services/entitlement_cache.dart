import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../evenly/access/free_tier.dart';

/// Son doğrulanmış premium durumu (cihazda). Yalnız bir boolean değil:
/// kimin için, ne zaman ve hangi kaynakla doğrulandığı ve biliniyorsa
/// aboneliğin bitiş zamanı tutulur.
///
/// Çevrimdışı kural ([usableOffline]):
/// - aynı Evenly hesabı ([ownerUid]) — hesap değişince önceki kullanıcının
///   erişimi yeni kullanıcıya geçmez,
/// - son başarılı doğrulama en fazla [FreeTier.offlineGrace] (7 gün) önce,
/// - bilinen bitiş zamanı ([expiresAt]) aşılmamış,
/// - cihaz saati doğrulama anından geriye alınmamış.
/// İnternet gelince her açılışta yeniden doğrulanır.
class EntitlementSnapshot {
  final bool active;
  final String? ownerUid;
  final DateTime? verifiedAt;
  final DateTime? expiresAt;
  final String? productId;

  /// `play` (cihazdaki Google Play sorgusu) ya da `server` (Play Developer API).
  final String source;

  const EntitlementSnapshot({required this.active, this.ownerUid, this.verifiedAt, this.expiresAt, this.productId, this.source = 'play'});

  static const none = EntitlementSnapshot(active: false);
  static const prefsKey = 'evenly_entitlement_v1';

  /// Saat geri alma toleransı (küçük senkron farkları için).
  static const clockSkew = Duration(minutes: 10);

  bool usableOffline(String? uid, DateTime now) {
    if (!active || uid == null || ownerUid != uid || verifiedAt == null) return false;
    if (now.isBefore(verifiedAt!.subtract(clockSkew))) return false;
    if (now.difference(verifiedAt!) > FreeTier.offlineGrace) return false;
    if (expiresAt != null && !now.isBefore(expiresAt!)) return false;
    return true;
  }

  Map<String, dynamic> toJson() => {
        'active': active,
        if (ownerUid != null) 'owner': ownerUid,
        if (verifiedAt != null) 'verifiedAt': verifiedAt!.toUtc().toIso8601String(),
        if (expiresAt != null) 'expiresAt': expiresAt!.toUtc().toIso8601String(),
        if (productId != null) 'productId': productId,
        'source': source,
      };

  static EntitlementSnapshot fromJson(Object? j) {
    if (j is! Map) return none;
    DateTime? t(Object? v) => v is String ? DateTime.tryParse(v) : null;
    return EntitlementSnapshot(
      active: j['active'] == true,
      ownerUid: j['owner'] as String?,
      verifiedAt: t(j['verifiedAt']),
      expiresAt: t(j['expiresAt']),
      productId: j['productId'] as String?,
      source: j['source'] as String? ?? 'play',
    );
  }

  static Future<EntitlementSnapshot> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(prefsKey);
      return raw == null ? none : fromJson(jsonDecode(raw));
    } catch (_) {
      return none;
    }
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(prefsKey, jsonEncode(toJson()));
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(prefsKey);
  }
}
