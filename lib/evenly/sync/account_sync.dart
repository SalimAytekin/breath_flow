import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'evenly_cloud_backup.dart';

/// Hesaba bağlı bir veri kümesi (tercihler, uyku, günlük, premium…).
class AccountScope {
  /// Hesapla birleştirir.
  final Future<void> Function() sync;

  /// Cihazdaki kopyayı siler.
  final Future<void> Function() clear;

  /// Cihazda kişiye ait kayıt var mı.
  final bool Function()? hasData;

  /// Cihazdaki kopya okunana kadar ([hasData] doğru cevap versin).
  final Future<void> Function()? ready;
  const AccountScope({required this.sync, required this.clear, this.hasData, this.ready});
}

enum AccountPhase {
  /// Giriş yok ya da hesap bağlı: beklenecek bir şey yok.
  idle,

  /// Hesaptaki kayıt okunuyor.
  restoring,

  /// Bu telefonda misafir kaydı var ve hesap daha önce kullanılmış: kime ait?
  askGuest,

  /// Hesaba ulaşılamadı; hiçbir şey değiştirilmedi.
  failed,
}

/// Cihazdaki verinin hangi hesaba ait olduğuna karar veren tek yer.
///
/// - Cihaz bir hesaba "bağlanır" ([claimedUid]); bağlanmadan hesaba hiçbir şey
///   yazılmaz ve hesaptan bir şey silinmez.
/// - Yeni hesap: misafir verisi doğrudan hesaba eklenir (az önce bu kişi yaptı).
/// - Kullanılmış hesap: telefonda misafir kaydı varsa kullanıcıya sorulur
///   ([AccountPhase.askGuest]); sağlık verisi kendiliğinden birleşmez.
///   Yalnız tanışma cevapları varsa sorulmaz, hesabın planı geçerlidir.
/// - Çıkış temizliği yalnız gerçekten bağlı bir hesaptan çıkılınca çalışır;
///   misafirin uygulamayı kapatıp açması hiçbir şeyi silmez.
class AccountSync extends ChangeNotifier {
  static const claimKey = 'evenly_account_uid';
  static const signedOutKey = 'evenly_signed_out';

  final EvenlyCloudBackup backup;
  final List<AccountScope> scopes;

  /// Bağlanma değişince (hesaba yazma izni buna bakar; bkz. UserDataSyncService).
  final void Function(String? uid)? onClaim;

  AccountSync({required this.backup, this.scopes = const [], this.onClaim}) {
    ready = _load();
  }

  late final Future<void> ready;
  bool loaded = false;
  String? _claimed;
  String? get claimedUid => _claimed;

  /// Son hesaptan çıkıldı: açılış, tanışma yerine giriş ekranını gösterir.
  bool signedOut = false;

  AccountPhase phase = AccountPhase.idle;
  String? _pendingUid;
  bool _pendingNew = false;
  Future<void> _tail = Future.value();

  bool isClaimedBy(String? uid) => uid != null && uid == _claimed;

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    // Bu sürümden önce bağlanmış cihaz: yedeğin sahibi.
    _setClaim(p.getString(claimKey) ?? p.getString(EvenlyCloudBackup.ownerKey));
    signedOut = p.getBool(signedOutKey) ?? false;
    loaded = true;
    notifyListeners();
  }

  void _setClaim(String? uid) {
    _claimed = uid;
    onClaim?.call(uid);
  }

  void _phase(AccountPhase v) {
    phase = v;
    notifyListeners();
  }

  /// İşler sırayla yürür: giriş, çıkış ve cevap birbirinin üstüne binmez.
  Future<void> _queue(Future<void> Function() job) =>
      _tail = _tail.then((_) => job()).catchError((Object e) {
        if (kDebugMode) debugPrint('AccountSync: $e');
      });

  /// Oturum açıldı (ya da açılışta zaten açıktı). [isNew]: hesap şimdi oluşturuldu.
  Future<void> onLogin(String uid, {bool isNew = false}) => _queue(() async {
    await ready;
    await Future.wait([
      backup.progress.ready,
      backup.profile.ready,
      backup.coach.ready,
      for (final s in scopes)
        if (s.ready != null) s.ready!(),
    ]);
    _pendingUid = uid;
    _pendingNew = isNew;
    if (isClaimedBy(uid)) {
      // Plan cihazdaysa beklenmez; değilse (yarım kalan geri yükleme) gelene kadar.
      if (!backup.profile.onboardingDone) _phase(AccountPhase.restoring);
      return _finishSync();
    }
    _phase(AccountPhase.restoring);
    if (_claimed != null) await _clearAll(); // başka hesabın verisi
    final r = await backup.peek();
    if (!r.ok && !isNew) return _phase(AccountPhase.failed);
    final hasGuest = backup.hasPersonalData || scopes.any((s) => s.hasData?.call() ?? false);
    if (hasGuest && !(isNew && !r.exists)) return _phase(AccountPhase.askGuest);
    // Kayıt yok: hesabın planı varsa cihazdaki tanışma cevapları bırakılır.
    if (!hasGuest && r.hasPlan) await _clearAll();
    await _claim(uid);
  });

  /// "Bu telefondaki kayıtlar sana mı ait?" cevabı. [keep] false ise misafir
  /// kaydı cihazdan silinir; hesaptaki kayıt her durumda aynen kalır.
  Future<void> answerGuest({required bool keep}) => _queue(() async {
    final uid = _pendingUid;
    if (uid == null || phase != AccountPhase.askGuest) return;
    _phase(AccountPhase.restoring);
    if (!keep) await _clearAll();
    await _claim(uid);
  });

  Future<void> retry() async {
    final uid = _pendingUid;
    if (uid != null && phase == AccountPhase.failed) await onLogin(uid, isNew: _pendingNew);
  }

  Future<void> _claim(String uid) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(claimKey, uid);
    await p.remove(signedOutKey);
    signedOut = false;
    _setClaim(uid);
    await _finishSync();
  }

  /// Birleştirir; plan henüz cihazda değilken hesap okunamadıysa tanışmayı
  /// yeniden sormak yerine "tekrar dene" gösterilir.
  Future<void> _finishSync() async {
    final ok = await _syncAll();
    if (!ok && !_pendingNew && !backup.profile.onboardingDone) return _phase(AccountPhase.failed);
    _pendingUid = null;
    _phase(AccountPhase.idle);
  }

  Future<bool> _syncAll() async {
    final all = await Future.wait([backup.onLogin(), for (final s in scopes) s.sync().then((_) => true)]);
    // Giriş ekranında verilen açık rıza, hesabın profili geldikten sonra uygulanır.
    if (backup.profile.pendingMetricsConsent) {
      backup.profile.pendingMetricsConsent = false;
      await backup.profile.setMetricsConsent(true);
      return backup.sync();
    }
    return all.first;
  }

  Future<void> _clearAll({bool deleted = false}) async {
    final consent = backup.profile.pendingMetricsConsent;
    await Future.wait([
      deleted ? backup.onAccountDeleted(_claimed) : (_claimed == null ? backup.clearDevice() : backup.onLogout(_claimed)),
      for (final s in scopes) s.clear(),
    ]);
    if (!deleted) backup.profile.pendingMetricsConsent = consent;
    final p = await SharedPreferences.getInstance();
    await p.remove(claimKey);
    _setClaim(null);
  }

  /// Oturum yok. Bağlı hesap yoksa (misafir, ilk açılış, vazgeçilen giriş)
  /// hiçbir şey silinmez.
  Future<void> onLogout({bool deleted = false}) => _queue(() async {
    await ready;
    _pendingUid = null;
    if (_claimed != null) {
      await _clearAll(deleted: deleted);
      signedOut = !deleted;
      final p = await SharedPreferences.getInstance();
      deleted ? await p.remove(signedOutKey) : await p.setBool(signedOutKey, true);
    }
    _phase(AccountPhase.idle);
  });

  /// Çıkıştan sonra giriş yerine baştan başlamak.
  Future<void> startFresh() async {
    signedOut = false;
    notifyListeners();
    await (await SharedPreferences.getInstance()).remove(signedOutKey);
  }
}
