import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/sync/cloud_store.dart';
import '../../features/body/application/body_state.dart';
import '../../features/coach/application/coach_history.dart';
import 'evenly_backup_merge.dart';

/// Body/Mind seans geçmişi, plan ilerlemesi, Body profili ve Koç özetlerinin
/// hesap yedeği: `users/{uid}/evenly/{progress|profile|coach}`.
///
/// Uygulama giriş olmadan da çalışır; veri önce cihazdadır. Giriş varken her
/// değişiklikten kısa süre sonra hesapla birleştirilip yazılır
/// ([evenly_backup_merge.dart] kuralları). Belgede veri JSON metni olarak durur
/// (`{v, json, updatedAt}`); Firestore'un sayı/iç içe liste farkları sorun olmaz.
///
/// Hesap değişimi: cihazdaki ilerleme hangi hesaba aitse [ownerKey]'de durur.
/// Başka bir hesap girerse önce cihazdaki ilerleme silinir, sonra o hesabınki
/// gelir. Sahibi olmayan (girişsiz yapılmış) ilerleme giren hesaba eklenir.
/// Çıkışta ilerleme ve Koç kayıtları cihazdan silinir; hesaba yazılamamış
/// değişiklik varsa ([dirtyKey]) silinmez, aynı hesap girince yüklenir.
/// Body profili (hedef, ekipman, onboarding) cihaz ayarı gibi kalır.
class EvenlyCloudBackup {
  static const collection = 'evenly';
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

  EvenlyCloudBackup({
    required this.cloud,
    required this.progress,
    required this.profile,
    required this.coach,
    this.debounce = const Duration(seconds: 3),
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

  /// Çıkışta çağrılır.
  Future<void> onLogout() async {
    _timer?.cancel();
    await _running;
    final p = await SharedPreferences.getInstance();
    if (p.getBool(dirtyKey) == true) return; // yazılamamış değişiklik: sakla
    await _clearLocal();
    await p.remove(ownerKey);
  }

  Future<void> _clearLocal() async {
    _applying = true;
    try {
      await progress.clearAll();
      await coach.clearAll();
    } finally {
      _applying = false;
    }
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
    final owner = prefs.getString(ownerKey);
    if (owner != null && owner != uid) {
      await _clearLocal(); // başka hesabın ilerlemesi
      await prefs.remove(ownerKey);
      await prefs.remove(dirtyKey);
    }

    final results = await Future.wait([
      store.loadDoc(collection, docProgress),
      store.loadDoc(collection, docProfile),
      store.loadDoc(collection, docCoach),
    ]);
    if (results.any((r) => !r.$1)) return false;
    final rProgress = _decode(results[0].$2);
    final rProfile = _decode(results[1].$2);
    final rCoach = _decode(results[2].$2);

    final mProgress = mergeProgress(progress.toBackup(), rProgress);
    final mProfile = mergeProfile(profile.toCloud(), rProfile);
    final coachSplit = mergeCoachSplit(coach.toBackup(), rCoach == null ? null : coachListOf(rCoach['list']));
    final mCoach = coachSplit.device;
    final aCoach = coachSplit.account;

    _applying = true;
    try {
      if (jsonEncode(mProgress) != jsonEncode(progress.toBackup())) await progress.applyBackup(mProgress);
      if (jsonEncode(mProfile) != jsonEncode(profile.toCloud())) await profile.applyCloud(mProfile);
      if (jsonEncode(mCoach) != jsonEncode(coach.toBackup())) await coach.applyBackup(mCoach);
    } finally {
      _applying = false;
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
    if (ok) {
      await prefs.setString(ownerKey, uid);
      await prefs.remove(dirtyKey);
    }
    return ok;
  }
}
