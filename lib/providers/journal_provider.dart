import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/journal_entry.dart';
import '../services/user_data_sync_service.dart';
import '../core/analytics/analytics_service.dart';
import '../core/sync/cloud_store.dart';
import '../core/sync/dated_cloud_sync.dart';

/// Uyku günlüğü provider'ı
class JournalProvider extends ChangeNotifier {
  // 🔄 Firestore sync: users/{uid}/journal_entries/{YYYY-MM-DD}
  // Kurallar: core/sync/dated_merge.dart (en yeni durum kazanır, silme işaretlenir).
  final CloudStore? _cloudOverride;
  CloudStore? _cloudCache;
  CloudStore? _cloud() {
    if (_cloudOverride != null) return _cloudOverride;
    try {
      return _cloudCache ??= UserDataSyncService();
    } catch (_) {
      return null; // Firebase başlatılmamış
    }
  }

  late final DatedCloudSync<JournalEntry> _sync = DatedCloudSync<JournalEntry>(
    collection: 'journal_entries',
    deletedPrefsKey: 'journal_deleted_v1',
    encode: (e) => e.toFirestore(),
    decode: JournalEntry.fromFirestore,
    toJson: (e) => e.toJson(),
    fromJson: JournalEntry.fromJson,
    dateOf: (e) => e.date,
    updatedOf: (e) => e.updatedAt,
    cloud: _cloud,
  );
  
  List<JournalEntry> _entries = [];
  
  // Getters
  List<JournalEntry> get entries => List.unmodifiable(_entries);
  
  /// [cloud] testler için; verilmezse Firestore kullanılır.
  JournalProvider({CloudStore? cloud}) : _cloudOverride = cloud {
    _ready = _loadEntries();
  }

  late final Future<void> _ready;

  /// İlk yükleme bitince tamamlanır (testler için).
  Future<void> get ready => _ready;

  /// Eski rüya günlüğü ekranı kayıtları ayrıca bu anahtarda tutuyordu. Bir kez
  /// buraya taşınır; eski anahtar yedek olarak silinmeden bırakılır.
  static const legacyKey = 'sleep_journal_entries';
  static const _legacyMigratedKey = 'sleep_journal_migrated_v1';

  /// Eski kopyada olup burada olmayan günleri ekler. Bir şey eklendiyse true.
  bool _migrateLegacy(String? raw) {
    if (raw == null || raw.isEmpty) return false;
    var changed = false;
    try {
      for (final e in jsonDecode(raw) as List<dynamic>) {
        if (e is! Map) continue;
        final date = DateTime.tryParse('${e['date']}');
        if (date == null || getEntryForDate(date) != null) continue;
        _entries.add(JournalEntry(
          date: date,
          mood: (e['mood'] as String?) ?? 'neutral',
          note: (e['note'] as String?) ?? '',
          dream: (e['dream'] as String?) ?? '',
          updatedAt: DateTime.tryParse('${e['timestamp']}') ?? date,
        ));
        changed = true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Eski günlük taşınamadı: $e');
    }
    return changed;
  }
  
  /// Kayıtları yükle
  Future<void> _loadEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getStringList('journal_entries') ?? [];
      
      _entries = entriesJson.map((jsonString) {
        final json = jsonDecode(jsonString);
        return JournalEntry.fromJson(json);
      }).toList();
      
      if (prefs.getBool(_legacyMigratedKey) != true) {
        if (_migrateLegacy(prefs.getString(legacyKey))) await _saveEntries();
        await prefs.setBool(_legacyMigratedKey, true);
      }

      // Tarihe göre sırala (en yeni önce)
      _entries.sort((a, b) => b.date.compareTo(a.date));
      await _sync.loadDeleted();
      
      notifyListeners();
      
      // 🔄 Firestore'dan sync et (arka planda)
      if (_sync.signedIn) {
        _syncFromFirestore();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Journal load error: $e');
    }
  }
  
  /// Kayıtları kaydet
  Future<void> _saveEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = _entries.map((entry) {
        return jsonEncode(entry.toJson());
      }).toList();
      
      await prefs.setStringList('journal_entries', entriesJson);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Journal save error: $e');
    }
  }
  
  /// Yeni kayıt ekle veya güncelle
  Future<void> addOrUpdateEntry(JournalEntry entry) async {
    entry = entry.updatedAt == null ? entry.stamped() : entry;
    _sync.unmarkDeleted(entry.date);
    try {
      // Aynı gün için kayıt var mı kontrol et
      final existingIndex = _entries.indexWhere((e) =>
        e.date.year == entry.date.year &&
        e.date.month == entry.date.month &&
        e.date.day == entry.date.day
      );
      
      if (existingIndex != -1) {
        // Güncelle
        _entries[existingIndex] = entry;
      } else {
        // Yeni ekle
        _entries.add(entry);
      }
      
      // Tarihe göre sırala
      _entries.sort((a, b) => b.date.compareTo(a.date));
      
      await _saveEntries();
      
      // Analytics
      await AnalyticsService.instance.logEvent('journal_entry_added', {
        'mood': entry.mood,
        'has_note': entry.note.isNotEmpty.toString(),
        'has_dream': entry.dream.isNotEmpty.toString(),
      });
      
      // 🔄 Firestore'a yalnız bu kaydı yaz
      _sync.pushValue(entry);
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Journal add error: $e');
    }
  }
  
  /// Kayıt sil
  Future<void> deleteEntry(DateTime date) async {
    try {
      _entries.removeWhere((entry) =>
        entry.date.year == date.year &&
        entry.date.month == date.month &&
        entry.date.day == date.day
      );
      
      _sync.markDeleted(date);
      await _saveEntries();
      
      // Analytics
      await AnalyticsService.instance.logEvent('journal_entry_deleted', {
        'deleted_date': date.toIso8601String(),
      });
      
      // 🔄 Hesaptaki kaydı "silindi" olarak işaretle (diğer cihazlar da öğrenir)
      _sync.pushDeleted(date);
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Journal delete error: $e');
    }
  }
  
  /// Belirli bir gün için kayıt al
  JournalEntry? getEntryForDate(DateTime date) {
    return _entries.where((entry) =>
      entry.date.year == date.year &&
      entry.date.month == date.month &&
      entry.date.day == date.day
    ).firstOrNull;
  }
  
  // ================================
  // 🔄 FIRESTORE SYNC METODLARI
  // ================================
  
  /// Hesapla birleştir: her gün için en yeni durum kazanır; silmeler korunur.
  Future<void> _syncFromFirestore() async {
    if (!_sync.signedIn) return;
    try {
      await _sync.sync(() => _entries, (merged) {
        _entries = merged..sort((a, b) => b.date.compareTo(a.date));
        notifyListeners();
        _saveEntries();
      });
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Journal Firestore sync hatası: $e');
    }
  }


  /// Manuel full sync
  Future<void> performFullSync() async {
    if (kDebugMode) debugPrint('🔄 Journal full sync başlatılıyor...');
    
    await _syncFromFirestore();
    
    if (kDebugMode) debugPrint('✅ Journal full sync tamamlandı');
  }
  
  // ================================
  // 🚪 OTURUM KAPATMA - VERİ TEMİZLEME
  // ================================
  
  /// Hesaba ulaştığı doğrulanmamış kayıtlar (çıkışta kasaya konur); yoksa null.
  Map<String, dynamic>? get unsent => _sync.unsent(_entries);

  /// Aynı hesabın kasada bekleyen kayıtlarını geri koyar.
  Future<void> addUnsent(Map<String, dynamic> kept) async {
    _entries = await _sync.addUnsent(kept, _entries)
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _saveEntries();
  }

  /// Oturum kapatıldığında TÜM günlük verilerini temizle
  /// Yeni kullanıcı giriş yaptığında Firestore'dan kendi verilerini çekecek
  Future<void> clearAllDataOnLogout() async {
    if (kDebugMode) debugPrint('🚪 Journal verileri temizleniyor...');
    
    // 1. Memory'deki verileri temizle
    _entries.clear();
    await _sync.clearLocal();
    
    // 2. SharedPreferences'tan temizle
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('journal_entries');
      // Eski ekranın kopyası da önceki kullanıcıya ait; taşıma işareti kalır.
      await prefs.remove(legacyKey);
      
      if (kDebugMode) debugPrint('✅ Journal SharedPreferences temizlendi');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Journal temizleme hatası: $e');
    }
    
    // 3. UI'ı güncelle
    notifyListeners();
    
    if (kDebugMode) debugPrint('✅ Journal verileri temizlendi');
  }
}
