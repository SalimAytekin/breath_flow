import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/sound_item.dart';

/// Adlandırılmış ses karışımı: ses kimlikleri ve seviyeleri. Yalnız cihazda
/// saklanır (yeni veri gönderimi yok).
@immutable
class SavedMix {
  final String id;
  final String name;

  /// ses id → seviye (0–1)
  final Map<String, double> volumes;
  final DateTime savedAt;

  const SavedMix({required this.id, required this.name, required this.volumes, required this.savedAt});

  List<String> get soundIds => volumes.keys.toList(growable: false);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'volumes': volumes, 'at': savedAt.toIso8601String()};

  static SavedMix? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final v = raw['volumes'];
    final name = raw['name'];
    final id = raw['id'];
    if (v is! Map || name is! String || id is! String) return null;
    final vols = <String, double>{
      for (final e in v.entries)
        if (e.key is String && e.value is num) e.key as String: (e.value as num).toDouble().clamp(0.0, 1.0),
    };
    if (vols.isEmpty) return null;
    return SavedMix(id: id, name: name, volumes: vols, savedAt: DateTime.tryParse('${raw['at']}') ?? DateTime(2026));
  }
}

/// Bir karışımı açarken hangi seslerin çalınabildiği.
class MixResolution {
  final List<(SoundItem, double)> playable;

  /// Artık bulunmayan ya da üyelik gerektiren sesler (atlanır, kullanıcıya söylenir).
  final int missing;
  final int locked;
  const MixResolution(this.playable, {this.missing = 0, this.locked = 0});

  bool get isEmpty => playable.isEmpty;
  int get skipped => missing + locked;
}

/// Karışımı çözer: bulunmayan sesler ve (Premium değilse) Premium sesler atlanır.
/// Fiyat ya da hak kuralı eklemez; erişim mevcut `isPremium` kuralıdır.
MixResolution resolveMix(SavedMix mix, SoundItem? Function(String id) find, {required bool premium}) {
  final out = <(SoundItem, double)>[];
  var missing = 0, locked = 0;
  for (final e in mix.volumes.entries) {
    final s = find(e.key);
    if (s == null) {
      missing++;
    } else if (s.isPremium && !premium) {
      locked++;
    } else {
      out.add((s, e.value));
    }
  }
  return MixResolution(out, missing: missing, locked: locked);
}

/// Kayıtlı karışımlar (SharedPreferences, sürüm anahtarlı).
class SavedMixStore extends ChangeNotifier {
  static const key = 'evenly_saved_mixes_v1';
  static const maxMixes = 12;
  static const maxNameLength = 40;

  static final SavedMixStore instance = SavedMixStore();

  final List<SavedMix> mixes = [];
  /// Son silinen karışım ve listedeki yeri: geri alınabilsin diye bellekte tutulur.
  (SavedMix, int)? get removed => _removed;
  (SavedMix, int)? _removed;

  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    mixes.clear();
    _removed = null;
    try {
      final raw = jsonDecode(p.getString(key) ?? '[]');
      if (raw is List) {
        for (final r in raw) {
          final m = SavedMix.fromJson(r);
          if (m != null) mixes.add(m);
        }
      }
    } on FormatException {
      // bozuk kayıt: yok say, üzerine yazılmaz (bir sonraki kayda kadar)
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, jsonEncode(mixes.map((m) => m.toJson()).toList()));
  }

  /// Boş karışım kaydedilmez (null döner). Aynı adlı karışımın üzerine yazar.
  Future<SavedMix?> save(String name, Map<String, double> volumes, {DateTime? now}) async {
    final n = name.trim();
    if (n.isEmpty || volumes.isEmpty) return null;
    if (!_loaded) await load();
    _removed = null;
    final at = now ?? DateTime.now();
    final trimmed = n.length > maxNameLength ? n.substring(0, maxNameLength) : n;
    final existing = mixes.indexWhere((m) => m.name.toLowerCase() == trimmed.toLowerCase());
    final mix = SavedMix(
      id: existing >= 0 ? mixes[existing].id : 'mix_${at.microsecondsSinceEpoch}',
      name: trimmed,
      volumes: Map.of(volumes),
      savedAt: at,
    );
    if (existing >= 0) mixes.removeAt(existing);
    mixes.insert(0, mix);
    while (mixes.length > maxMixes) {
      mixes.removeLast();
    }
    await _persist();
    notifyListeners();
    return mix;
  }

  Future<void> remove(String id) async {
    final i = mixes.indexWhere((m) => m.id == id);
    if (i < 0) return;
    _removed = (mixes.removeAt(i), i);
    notifyListeners();
    await _persist();
  }

  /// Son silineni eski yerine koyar.
  Future<void> undoRemove() async {
    final r = _removed;
    if (r == null) return;
    _removed = null;
    mixes.insert(r.$2.clamp(0, mixes.length), r.$1);
    notifyListeners();
    await _persist();
  }

  /// Geri alma süresi doldu.
  void forgetRemoved() {
    if (_removed == null) return;
    _removed = null;
    notifyListeners();
  }
}
