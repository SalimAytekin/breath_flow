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

  /// Telefondaki kayıt biçimi (hesaptakinden farklı olabilir).
  final Map<String, dynamic> Function(T) toJson;
  final T Function(Map<String, dynamic>) fromJson;
  final DateTime Function(T) dateOf;
  final DateTime? Function(T) updatedOf;
  final CloudStore? Function() cloud;

  /// Hesaba henüz yazılamamış silmeler (gün → silinme zamanı).
  final Map<String, DateTime?> deleted = {};

  /// Hesaba ulaştığı doğrulanmamış günler. null: bilinmiyor (bu bilgi tutulmadan
  /// önce yazılmış kayıtlar); o zaman hepsi bekliyor sayılır.
  Set<String>? _pending;
  final Map<String, int> _version = {};
  String get pendingPrefsKey => '${collection}_pending_v1';

  void _touch(String day) {
    _version[day] = (_version[day] ?? 0) + 1;
    if (_pending != null && _pending!.add(day)) _savePending();
  }

  Future<void> _savePending() async {
    final p = await SharedPreferences.getInstance();
    final v = _pending;
    v == null ? await p.remove(pendingPrefsKey) : await p.setStringList(pendingPrefsKey, v.toList());
  }

  DatedCloudSync({
    required this.collection,
    required this.deletedPrefsKey,
    required this.encode,
    required this.decode,
    required this.toJson,
    required this.fromJson,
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
      _pending = prefs.getStringList(pendingPrefsKey)?.toSet();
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

  void markDeleted(DateTime day, [DateTime? at]) {
    deleted[dayKey(day)] = at ?? DateTime.now();
    _touch(dayKey(day));
  }

  /// Bu günün kaydı yazılıyor.
  void unmarkDeleted(DateTime day) {
    deleted.remove(dayKey(day));
    _touch(dayKey(day));
  }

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
    final server = cloud()!.loadedFromServer(collection);
    final seen = Map.of(_version);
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
    // Önbellekten gelen cevapta silme "hesapta var" görünür ama henüz gitmemiştir.
    final waiting = {
      if (!server)
        for (final e in deleted.entries)
          if (!r.local.containsKey(e.key) && (_pending?.contains(e.key) ?? true)) e.key: e.value,
    };
    deleted
      ..clear()
      ..addAll(waiting)
      ..addAll(r.tombstones);
    apply(r.local.values.toList());
    final ok = await push(r.upload);
    if (ok && server && signedIn) {
      // Hesaptaki kopya görüldü ve farklar yazıldı: bu sırada değişenler dışında bekleyen yok.
      _pending = {
        for (final e in _version.entries)
          if (e.value != seen[e.key] && (_pending?.contains(e.key) ?? true)) e.key,
      };
      await _savePending();
    }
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
    final sent = {for (final k in states.keys) k: _version[k]};
    final ok = await cloud()!.writeDocs(collection, states.map((k, s) => MapEntry(k, encodeState(s))));
    if (ok) {
      for (final e in states.entries) {
        if (e.value.isDeleted && _version[e.key] == sent[e.key]) deleted.remove(e.key);
        if (_version[e.key] == sent[e.key]) _pending?.remove(e.key);
      }
      await _savePending();
    }
    await saveDeleted();
    return ok;
  }

  Future<bool> pushValue(T v) => push({dayKey(dateOf(v)): SyncState.value(v, updatedOf(v))});

  Future<bool> pushDeleted(DateTime day) => push({dayKey(day): SyncState<T>.deleted(deleted[dayKey(day)] ?? DateTime.now())});

  Future<void> clearLocal() async {
    deleted.clear();
    _pending = {};
    await _savePending();
    await saveDeleted();
  }

  // ── Çıkışta hesaba ulaşmamış kayıtlar ──

  /// Hesaba ulaştığı doğrulanmamış kayıt ve silmeler; yoksa null. Çıkışta
  /// sahibinin telefon içi kasasına konur (bkz. PersonalPrefs).
  Map<String, dynamic>? unsent(List<T> current) {
    bool waits(String day) => _pending?.contains(day) ?? true;
    final items = [for (final e in current) if (waits(dayKey(dateOf(e)))) toJson(e)];
    final gone = {for (final e in deleted.entries) if (waits(e.key)) e.key: e.value?.toIso8601String()};
    return items.isEmpty && gone.isEmpty ? null : {'items': items, 'deleted': gone};
  }

  /// Aynı hesabın kasadaki kayıtlarını [current] ile birleştirir; gün başına en
  /// yeni durum kalır ve sonraki eşitlemede hesaba yazılır.
  Future<List<T>> addUnsent(Map<String, dynamic> kept, List<T> current) async {
    final other = <String, SyncState<T>>{};
    for (final raw in (kept['items'] as List? ?? const []).whereType<Map>()) {
      try {
        final v = fromJson(Map<String, dynamic>.from(raw));
        other[dayKey(dateOf(v))] = SyncState.value(v, updatedOf(v));
      } catch (e) {
        if (kDebugMode) debugPrint('$collection kasadaki kayıt okunamadı: $e');
      }
    }
    (kept['deleted'] as Map? ?? const {}).forEach((k, v) {
      final d = SyncState<T>.deleted(v is String ? DateTime.tryParse(v) : null);
      final e = other['$k'];
      if (e == null || (d.updatedAt?.isAfter(e.updatedAt ?? DateTime(0)) ?? false)) other['$k'] = d;
    });
    final r = mergeDated<T>(
      local: {for (final e in current) dayKey(dateOf(e)): e},
      updatedOf: updatedOf,
      localDeleted: Map.of(deleted),
      remote: other,
    );
    deleted
      ..clear()
      ..addAll(r.tombstones);
    for (final e in other.entries) {
      if (e.value.isDeleted && !r.local.containsKey(e.key)) deleted[e.key] = e.value.updatedAt;
      _touch(e.key);
    }
    await saveDeleted();
    return r.local.values.toList();
  }
}
