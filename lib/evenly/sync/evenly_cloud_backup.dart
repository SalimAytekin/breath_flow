import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/sync/cloud_store.dart';
import '../../features/body/application/body_state.dart';
import '../../features/coach/application/coach_history.dart';
import 'evenly_backup_merge.dart';
import 'personal_prefs.dart' show LocalJsonFile;

/// Body/Mind seans geçmişi, plan ilerlemesi, Body profili ve Koç özetlerinin
/// hesap yedeği: `users/{uid}/evenly/{progress|profile|coach}`.
///
/// Uygulama giriş olmadan da çalışır; veri önce cihazdadır. Giriş varken her
/// değişiklikten kısa süre sonra hesapla birleştirilip yazılır
/// ([evenly_backup_merge.dart] kuralları). Belgede veri JSON metni olarak durur
/// (`{v, json, updatedAt}`); Firestore'un sayı/iç içe liste farkları sorun olmaz.
///
/// Hesap değişimi: cihazdaki veri hangi hesaba aitse [ownerKey]'de durur.
/// - Sahibi olmayan (misafir) ilerleme giren hesaba eklenir; hesabın kendi
///   planı varsa o kalır (bkz. [mergeProgress] accountWins). Kime ait olduğunu
///   sormak [AccountSync]'in işidir.
/// - Çıkışta ya da başka hesap girince cihazdaki ilerleme, profil ve ölçüler
///   silinir. Hesapta olmayan kısım (rızasız vücut bilgileri, yazılamamış
///   ilerleme) önce hesaba özel cihaz içi kasaya konur ([vaultFile], yedeğe
///   girmez) ve yalnız aynı hesap yeniden girince geri gelir.
class EvenlyCloudBackup {
  static const collection = 'evenly';
  static const vaultFile = 'account_vault_v1';

  /// Kasada en çok bu kadar hesap bekler; hesaba gitmemiş kaydı olanlar
  /// ([_hasUnsent]) sayılmaz ve düşmez.
  static const vaultAccounts = 3;
  static const ownerKey = 'evenly_cloud_owner';
  static const dirtyKey = 'evenly_cloud_dirty';
  static const docProgress = 'progress';
  static const docProfile = 'profile';
  static const docCoach = 'coach';

  final CloudStore? Function() cloud;
  final BodyProgress progress;
  final BodyProfile profile;
  final CoachHistory coach;
  final Duration debounce;

  /// Çıkışta süren eşitleme en çok bu kadar beklenir.
  final Duration waitLimit;

  EvenlyCloudBackup({
    required this.cloud,
    required this.progress,
    required this.profile,
    required this.coach,
    this.debounce = const Duration(seconds: 3),
    this.waitLimit = const Duration(seconds: 3),
  });

  Timer? _timer;
  Future<bool>? _running;
  bool _applying = false;
  bool _attached = false;

  bool get signedIn {
    try {
      return cloud()?.isUserLoggedIn ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Model değişikliklerini dinlemeye başlar.
  void attach() {
    if (_attached) return;
    _attached = true;
    progress.addListener(_changed);
    profile.addListener(_changed);
    coach.addListener(_changed);
  }

  void dispose() {
    _timer?.cancel();
    if (!_attached) return;
    progress.removeListener(_changed);
    profile.removeListener(_changed);
    coach.removeListener(_changed);
  }

  void _changed() {
    if (_applying) return;
    _setDirty(true);
    if (!signedIn) return;
    _timer?.cancel();
    _timer = Timer(debounce, () => sync());
  }

  Future<void> _setDirty(bool v) async {
    final p = await SharedPreferences.getInstance();
    v ? await p.setBool(dirtyKey, true) : await p.remove(dirtyKey);
  }

  /// Hesapla birleştirir; aynı anda gelen çağrılar sıraya girer.
  Future<bool> sync() {
    final prev = _running ?? Future.value(true);
    final next = prev.then((_) => _syncOnce()).catchError((Object e) {
      if (kDebugMode) debugPrint('Evenly yedek hatası: $e');
      return false;
    });
    _running = next;
    return next;
  }

  /// Girişte çağrılır.
  Future<bool> onLogin() {
    _timer?.cancel();
    return sync();
  }

  /// Hesapta Evenly kaydı ve bitmiş bir plan var mı (yazmadan bakar).
  Future<({bool ok, bool exists, bool hasPlan})> peek() async {
    try {
      final store = cloud()!;
      final r = await Future.wait([store.loadDoc(collection, docProgress), store.loadDoc(collection, docProfile)]);
      if (r.any((x) => !x.$1)) return (ok: false, exists: false, hasPlan: false);
      return (ok: true, exists: r.any((x) => x.$2 != null), hasPlan: _decode(r[1].$2)?['done'] == true);
    } catch (_) {
      return (ok: false, exists: false, hasPlan: false);
    }
  }

  /// Cihazda bir kişiye ait kayıt var mı (yalnız tanışma cevapları sayılmaz).
  bool get hasPersonalData => progress.history.isNotEmpty || coach.records.isNotEmpty || progress.checkpoints.isNotEmpty || profile.hasMetrics;

  /// Çıkışta (ya da başka hesap girmeden önce) çağrılır. [uid]: çıkılan hesap;
  /// yedek henüz hiç yazılamadıysa sahiplik buradan bilinir.
  Future<void> onLogout([String? uid]) async {
    _timer?.cancel();
    // Askıda kalan bir yazma çıkış temizliğini bekletmez.
    await _running?.timeout(waitLimit, onTimeout: () => false);
    _running = null;
    final p = await SharedPreferences.getInstance();
    final owner = p.getString(ownerKey) ?? uid;
    final dirty = p.getBool(dirtyKey) == true;
    if (owner != null) await _stash(owner, withProgress: dirty);
    await clearDevice();
  }

  /// Cihazdaki Evenly verisini siler (kasaya koymadan) ve sahipliği kaldırır.
  Future<void> clearDevice() async {
    _timer?.cancel();
    await _clearLocal();
    final p = await SharedPreferences.getInstance();
    await p.remove(ownerKey);
    await p.remove(dirtyKey);
  }

  /// Hesap silindi: cihazda ve kasada bu hesaptan bir şey kalmaz.
  Future<void> onAccountDeleted([String? uid]) async {
    final p = await SharedPreferences.getInstance();
    final owner = p.getString(ownerKey) ?? uid;
    if (owner != null) await _dropVault(owner);
    await clearDevice();
  }

  Future<void> _clearLocal() async {
    _applying = true;
    try {
      await progress.clearAll();
      await coach.clearAll();
      await profile.clearAll();
    } finally {
      _applying = false;
    }
  }

  // ── Hesaba özel cihaz içi kasa ──

  static Future<Map<String, dynamic>> _vault() => LocalJsonFile.read(vaultFile);

  Future<void> _stash(String uid, {required bool withProgress}) async {
    final v = await _vault();
    v[uid] = {
      'at': DateTime.now().toIso8601String(),
      'profile': profile.toVault(),
      if (withProgress) 'progress': progress.toBackup(),
      if (withProgress) 'coach': coach.toBackup(),
    };
    final old = [
      for (final e in v.entries)
        if (!_hasUnsent(e.value as Map)) e.key,
    ]..sort((a, b) => '${(v[b] as Map)['at']}'.compareTo('${(v[a] as Map)['at']}'));
    for (final k in old.skip(vaultAccounts)) {
      v[k] = null;
    }
    await LocalJsonFile.write(vaultFile, v);
  }

  /// Yazılamamış ilerleme ya da hesapta saklama izni olmadığı için yalnız bu
  /// telefonda duran ölçüler.
  static bool _hasUnsent(Map e) {
    if (e['progress'] != null || e['coach'] != null) return true;
    final p = e['profile'], m = p is Map ? p['metrics'] : null;
    return m is Map && (p as Map)['metricsConsent'] != true && m.entries.any((x) => x.value is! List || (x.value as List).isNotEmpty);
  }

  Future<void> _dropVault(String uid) async {
    final v = await _vault();
    if (v.containsKey(uid)) await LocalJsonFile.write(vaultFile, {...v, uid: null});
  }

  /// Bu hesabın kasadaki verisini boş cihaza geri koyar.
  Future<void> _restore(String uid, SharedPreferences prefs) async {
    final e = (await _vault())[uid];
    if (e is! Map) return;
    _applying = true;
    try {
      if (e['profile'] is Map) await profile.applyVault(Map<String, dynamic>.from(e['profile'] as Map));
      if (e['progress'] is Map) await progress.applyBackup(Map<String, dynamic>.from(e['progress'] as Map));
      if (e['coach'] is List) await coach.applyBackup(coachListOf(e['coach']));
    } finally {
      _applying = false;
    }
    await prefs.setString(ownerKey, uid);
    await prefs.setBool(dirtyKey, true);
    await _dropVault(uid);
  }

  static Map<String, dynamic>? _decode(Map<String, dynamic>? doc) {
    final raw = doc?['json'];
    if (raw is! String) return null;
    try {
      final v = jsonDecode(raw);
      return v is Map<String, dynamic> ? v : {'list': v};
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic> _doc(Object value) => {'v': 1, 'json': jsonEncode(value), 'updatedAt': DateTime.now().toIso8601String()};

  Future<bool> _syncOnce() async {
    if (!signedIn) return false;
    final store = cloud()!;
    final uid = store.userId;
    if (uid == null) return false;
    await Future.wait([progress.ready, profile.ready, coach.ready]);

    final prefs = await SharedPreferences.getInstance();
    var owner = prefs.getString(ownerKey);
    if (owner != null && owner != uid) {
      // Başka hesabın verisi: kendi kasasına konur, bu hesaba karışmaz.
      await _stash(owner, withProgress: prefs.getBool(dirtyKey) == true);
      await clearDevice();
      owner = null;
    }
    if (owner == null && !hasPersonalData && !progress.onJourney) {
      await _restore(uid, prefs);
      owner = prefs.getString(ownerKey);
    }

    final results = await Future.wait([
      store.loadDoc(collection, docProgress),
      store.loadDoc(collection, docProfile),
      store.loadDoc(collection, docCoach),
    ]);
    if (results.any((r) => !r.$1)) return false;
    if (!signedIn || store.userId != uid) return false; // okurken çıkış yapıldı
    var rProgress = _decode(results[0].$2);
    final rProfile = _decode(results[1].$2);
    final rCoach = _decode(results[2].$2);

    // Sahipsiz (misafir) veri ilk kez ekleniyor: hesabın planı kazanır. Sahiplik
    // uygulamadan önce yazılır; yazma yarıda kalırsa aynı veri ikinci kez "misafir" sayılmaz.
    final guest = owner == null;
    // Bu hesabın kasada bekleyen verisi varsa hesap tarafına katılır.
    final kept = guest ? (await _vault())[uid] : null;
    if (kept is Map && kept['progress'] is Map) rProgress = mergeProgress(Map<String, dynamic>.from(kept['progress'] as Map), rProgress);
    final mProgress = mergeProgress(progress.toBackup(), rProgress, accountWins: guest);
    final mProfile = mergeProfile(profile.toCloud(), rProfile, accountWins: guest);
    if (guest) {
      await prefs.setString(ownerKey, uid);
      await prefs.setBool(dirtyKey, true);
    }
    final coachSplit = mergeCoachSplit(coach.toBackup(), rCoach == null ? null : coachListOf(rCoach['list']));
    final mCoach = coachSplit.device;
    final aCoach = coachSplit.account;

    _applying = true;
    try {
      if (jsonEncode(mProgress) != jsonEncode(progress.toBackup())) await progress.applyBackup(mProgress);
      if (jsonEncode(mProfile) != jsonEncode(profile.toCloud())) await profile.applyCloud(mProfile);
      if (jsonEncode(mCoach) != jsonEncode(coach.toBackup())) await coach.applyBackup(mCoach);
      if (kept is Map && kept['profile'] is Map) await profile.addMetrics((kept['profile'] as Map)['metrics']);
    } finally {
      _applying = false;
    }
    if (kept != null) {
      rProgress = null; // birleşim hesaba da yazılsın
      await _dropVault(uid);
    }

    // Yalnız hesaptakinden farklı olanları yaz.
    final writes = <Future<bool>>[
      if (rProgress == null || jsonEncode(rProgress) != jsonEncode(mProgress)) store.writeDoc(collection, docProgress, _doc(mProgress)),
      // Profil uygulandıktan sonraki hâli yazılır: kilo geçmişi iki tarafın birleşimi olur.
      if (rProfile == null || jsonEncode(rProfile) != jsonEncode(profile.toCloud())) store.writeDoc(collection, docProfile, _doc(profile.toCloud())),
      // Hesaba ayrıntısız özet gider; hesapta zaten olan kayıtlar olduğu gibi kalır.
      if (rCoach == null || jsonEncode(rCoach['list']) != jsonEncode(aCoach)) store.writeDoc(collection, docCoach, _doc(aCoach)),
    ];
    final ok = (await Future.wait(writes)).every((w) => w);
    if (ok && prefs.getString(ownerKey) == uid) await prefs.remove(dirtyKey);
    return ok;
  }
}
