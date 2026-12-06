import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/journal_entry.dart';

/// Rüya günlüğünün cihazdaki kopyası. Eski `sleep_journal_screen.dart` kayıtları
/// hem `sleep_journal_entries` anahtarında (bu sınıf) hem JournalProvider'da
/// (`journal_entries` + Firestore) tutuyordu. Yeni ekran ikisini de aynı biçimde
/// yazmaya devam eder; bu sınıf yalnız yerel listeyi okur/yazar.
///
/// Biçim (değişmedi): JSON dizisi; her öğe `date`, `mood`, `dream`, `note`,
/// `timestamp` (ISO 8601).
class DreamJournalStore {
  static const prefsKey = 'sleep_journal_entries';

  final bool persist;
  final List<DreamRecord> _items;

  DreamJournalStore() : persist = true, _items = [];

  /// Testler ve önizleme için: diske yazmayan, verilen kayıtlarla başlayan depo.
  DreamJournalStore.memory([List<DreamRecord> items = const []]) : persist = false, _items = [...items] {
    _sort();
  }

  List<DreamRecord> get items => List.unmodifiable(_items);
  List<JournalEntry> get entries => [for (final r in _items) r.toEntry()];

  Future<void> load() async {
    if (!persist) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsKey);
    _items
      ..clear()
      ..addAll(decode(raw));
    _sort();
  }

  Future<void> save() async {
    if (!persist) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, encode(_items));
  }

  DreamRecord? on(DateTime day) {
    for (final r in _items) {
      if (_sameDay(r.date, day)) return r;
    }
    return null;
  }

  /// JournalProvider'da olup burada olmayan günleri ekler (eski ekranın açılıştaki
  /// birleştirmesi). Bir şey eklendiyse true.
  bool mergeFrom(Iterable<JournalEntry> remote) {
    var changed = false;
    for (final e in remote) {
      if (on(e.date) != null) continue;
      _items.add(DreamRecord(date: e.date, mood: e.mood, dream: e.dream, note: e.note, timestamp: e.date));
      changed = true;
    }
    if (changed) _sort();
    return changed;
  }

  /// Aynı günün kaydını değiştirir ya da yenisini ekler.
  void upsert(DreamRecord r) {
    _items.removeWhere((x) => _sameDay(x.date, r.date));
    _items.add(r);
    _sort();
  }

  void remove(DateTime day) => _items.removeWhere((x) => _sameDay(x.date, day));

  void _sort() => _items.sort((a, b) => b.date.compareTo(a.date));

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  static List<DreamRecord> decode(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return [
        for (final e in list)
          if (e is Map<String, dynamic>) DreamRecord.fromJson(e),
      ];
    } catch (_) {
      return [];
    }
  }

  static String encode(List<DreamRecord> items) => jsonEncode([for (final r in items) r.toJson()]);
}

class DreamRecord {
  final DateTime date;
  final String mood;
  final String dream;
  final String note;
  final DateTime timestamp;
  const DreamRecord({required this.date, required this.mood, required this.dream, required this.note, required this.timestamp});

  factory DreamRecord.fromJson(Map<String, dynamic> j) {
    final date = DateTime.parse(j['date'] as String);
    final ts = j['timestamp'];
    return DreamRecord(
      date: date,
      mood: (j['mood'] as String?) ?? 'neutral',
      dream: (j['dream'] as String?) ?? '',
      note: (j['note'] as String?) ?? '',
      timestamp: ts is String ? (DateTime.tryParse(ts) ?? date) : date,
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'mood': mood,
    'dream': dream,
    'note': note,
    'timestamp': timestamp.toIso8601String(),
  };

  JournalEntry toEntry() => JournalEntry(date: date, mood: mood, note: note, dream: dream);
}
