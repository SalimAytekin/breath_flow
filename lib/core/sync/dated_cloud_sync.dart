import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cloud_store.dart';
import 'dated_merge.dart';

/// Gün anahtarlı bir koleksiyonun (uyku, rüya günlüğü) hesapla senkronu.
/// Cihazda silme işaretlerini tutar, [mergeDated] ile birleştirir, farkları yazar.
///
/// Hesaptaki belge biçimi: kaydın kendi alanları + `updatedAt` (ISO) ve silindiyse
/// `deleted: true`. Silinen belgenin eski alanları korunur (merge), böylece
/// mağazadaki eski sürüm belgeyi okurken hata vermez.
class DatedCloudSync<T> {
  final String collection;
  final String deletedPrefsKey;
  final Map<String, dynamic> Function(T) encode;
  final T? Function(Map<String, dynamic>) decode;
  final DateTime Function(T) dateOf;
  final DateTime? Function(T) updatedOf;
  final CloudStore? Function() cloud;

  /// Hesaba henüz yazılamamış silmeler (gün → silinme zamanı).
  final Map<String, DateTime?> deleted = {};

  DatedCloudSync({
    required this.collection,
    required this.deletedPrefsKey,
    required this.encode,
    required this.decode,
    required this.dateOf,
    required this.updatedOf,
    required this.cloud,
  });

  bool get signedIn {
    try {
      return cloud()?.isUserLoggedIn ?? false;
    } catch (_) {
      return false; // Firebase başlatılmamış (testler)
    }
  }

  Future<void> loadDeleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(deletedPrefsKey);
      deleted.clear();
      if (raw == null) return;
      (jsonDecode(raw) as Map<String, dynamic>).forEach((k, v) => deleted[k] = v is String ? DateTime.tryParse(v) : null);
    } catch (e) {
      if (kDebugMode) debugPrint('$collection silme işaretleri okunamadı: $e');
    }
  }

  Future<void> saveDeleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (deleted.isEmpty) {
        await prefs.remove(deletedPrefsKey);
      } else {
        await prefs.setString(deletedPrefsKey, jsonEncode(deleted.map((k, v) => MapEntry(k, v?.toIso8601String()))));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('$collection silme işaretleri yazılamadı: $e');
    }
  }

  void markDeleted(DateTime day, [DateTime? at]) => deleted[dayKey(day)] = at ?? DateTime.now();
  void unmarkDeleted(DateTime day) => deleted.remove(dayKey(day));

  static DateTime? parseTime(dynamic v) {
    if (v is String) return DateTime.tryParse(v);
    try {
      // Firestore Timestamp (bağımlılık almamak için dinamik)
      return (v as dynamic)?.toDate() as DateTime?;
    } catch (_) {
      return null;
    }
  }

  /// Hesaptaki belgeyi duruma çevirir; okunamayan belge atlanır (null).
  SyncState<T>? decodeRemote(Map<String, dynamic> data) {
    final at = parseTime(data['updatedAt']);
    if (data['deleted'] == true) return SyncState.deleted(at);
    try {
      final v = decode(data);
      return v == null ? null : SyncState.value(v, updatedOf(v) ?? at);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> encodeState(SyncState<T> s) => s.isDeleted
      ? {'deleted': true, 'updatedAt': (s.updatedAt ?? DateTime.now()).toIso8601String()}
      : {...encode(s.value as T), 'deleted': false};

  Future<void>? _running;

  /// Hesapla birleştirir. [current] cihazdaki güncel kayıtları verir; okuma
  /// bittikten sonra çağrılır, böylece bekleme sırasında eklenen kayıt kaybolmaz.
  /// Birleşmiş liste [apply] ile hemen (yazmadan önce) cihaza verilir.
  /// Aynı anda gelen çağrılar sıraya girer. Giriş yoksa ya da okuma başarısızsa
  /// false döner ve cihazdaki veri olduğu gibi kalır.
  Future<bool> sync(List<T> Function() current, void Function(List<T>) apply) {
    final prev = _running ?? Future<void>.value();
    final done = prev.then((_) => _syncOnce(current, apply));
    _running = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<bool> _syncOnce(List<T> Function() current, void Function(List<T>) apply) async {
    if (!signedIn) return false;
    final raw = await cloud()!.loadCollection(collection);
    if (raw == null || !signedIn) return false; // okunamadı ya da bu sırada çıkış yapıldı
    final remote = <String, SyncState<T>>{};
    raw.forEach((id, data) {
      final s = decodeRemote(data);
      if (s != null) remote[id] = s;
    });
    final r = mergeDated<T>(
      local: {for (final e in current()) dayKey(dateOf(e)): e},
      updatedOf: updatedOf,
      localDeleted: Map.of(deleted),
      remote: remote,
    );
    deleted
      ..clear()
      ..addAll(r.tombstones);
    apply(r.local.values.toList());
    await push(r.upload);
    return true;
  }

  /// Durumları hesaba yazar; başarılı yazılan silmelerin işaretini kaldırır.
  Future<bool> push(Map<String, SyncState<T>> states) async {
    if (states.isEmpty) {
      await saveDeleted();
      return true;
    }
    if (!signedIn) {
      await saveDeleted();
      return false;
    }
    final ok = await cloud()!.writeDocs(collection, states.map((k, s) => MapEntry(k, encodeState(s))));
    if (ok) {
      for (final e in states.entries) {
        if (e.value.isDeleted) deleted.remove(e.key);
      }
    }
    await saveDeleted();
    return ok;
  }

  Future<bool> pushValue(T v) => push({dayKey(dateOf(v)): SyncState.value(v, updatedOf(v))});

  Future<bool> pushDeleted(DateTime day) => push({dayKey(day): SyncState<T>.deleted(deleted[dayKey(day)] ?? DateTime.now())});

  Future<void> clearLocal() async {
    deleted.clear();
    await saveDeleted();
  }
}
