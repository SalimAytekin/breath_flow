import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import '../models/sleep_entry.dart';
import '../constants/app_strings.dart';
import '../core/analytics/analytics_service.dart';
import '../core/crashlytics/crashlytics_service.dart';
import '../services/user_data_sync_service.dart';
import '../core/sync/cloud_store.dart';
import '../core/sync/dated_cloud_sync.dart';

class SleepProvider extends ChangeNotifier {
  // 🔄 Firestore sync: users/{uid}/sleep_entries/{YYYY-MM-DD}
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

  late final DatedCloudSync<SleepEntry> _sync = DatedCloudSync<SleepEntry>(
    collection: 'sleep_entries',
    deletedPrefsKey: 'sleep_deleted_v1',
    encode: (e) => e.toJson(),
    decode: SleepEntry.fromJson,
    toJson: (e) => e.toJson(),
    fromJson: SleepEntry.fromJson,
    dateOf: (e) => e.date,
    updatedOf: (e) => e.updatedAt,
    cloud: _cloud,
  );
  
  List<SleepEntry> _sleepEntries = [];
  
  // Getters
  List<SleepEntry> get sleepEntries => List.unmodifiable(_sleepEntries);
  
  /// [cloud] testler için; verilmezse Firestore kullanılır.
  SleepProvider({CloudStore? cloud}) : _cloudOverride = cloud {
    _ready = _loadSleepData();
  }

  late final Future<void> _ready;

  /// İlk yükleme bitince tamamlanır (testler için).
  Future<void> get ready => _ready;
  
  /// Verileri yükle
  Future<void> _loadSleepData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final entriesJson = prefs.getStringList('sleep_entries') ?? [];
      _sleepEntries = entriesJson.map((jsonString) {
        final json = jsonDecode(jsonString);
        return SleepEntry.fromJson(json);
      }).toList();
      
      // Tarihe göre sırala (en yeni önce)
      _sleepEntries.sort((a, b) => b.date.compareTo(a.date));
      await _sync.loadDeleted();
      
      notifyListeners();
      
      // 🔄 Firestore'dan sync et (arka planda)
      if (_sync.signedIn) {
        _syncFromFirestore();
      }
    } catch (e, stackTrace) {
      await CrashlyticsService.instance.recordError(
        e,
        stackTrace,
        reason: 'Sleep Data Load Failed',
        additionalData: {
          'component': 'SleepProvider',
          'method': '_loadSleepData',
        },
      );
      debugPrint('🚨 Sleep data load error: $e');
    }
  }
  
  /// Verileri kaydet
  Future<void> _saveSleepData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final entriesJson = _sleepEntries.map((entry) {
        return jsonEncode(entry.toJson());
      }).toList();
      
      await prefs.setStringList('sleep_entries', entriesJson);
    } catch (e, stackTrace) {
      await CrashlyticsService.instance.recordError(
        e,
        stackTrace,
        reason: 'Sleep Data Save Failed',
        additionalData: {
          'component': 'SleepProvider',
          'method': '_saveSleepData',
          'entries_count': _sleepEntries.length.toString(),
        },
      );
      debugPrint('🚨 Sleep data save error: $e');
    }
  }
  
  /// Yeni uyku verisi ekle
  Future<void> addSleepEntry(SleepEntry entry) async {
    entry = entry.updatedAt == null ? entry.stamped() : entry;
    _sync.unmarkDeleted(entry.date);
    try {
      // Aynı gün için zaten veri varsa, güncelle
      final existingIndex = _sleepEntries.indexWhere((e) => 
        e.date.year == entry.date.year &&
        e.date.month == entry.date.month &&
        e.date.day == entry.date.day
      );
      
      final isUpdate = existingIndex != -1;
      
      if (isUpdate) {
        _sleepEntries[existingIndex] = entry;
      } else {
        _sleepEntries.add(entry);
      }
      
      // Tarihe göre sırala
      _sleepEntries.sort((a, b) => b.date.compareTo(a.date));
      
      await _saveSleepData();
      
      // Analytics event - Uyku kaydı eklendi
      await AnalyticsService.instance.logSleepEntryAdded();
      
      // Analytics event - Uyku analizi tamamlandı
      await AnalyticsService.instance.logEvent('sleep_analysis_completed', {
        'sleep_duration_hours': (entry.actualSleep.inMinutes / 60).toString(),
        'sleep_debt_minutes': entry.sleepDebt.inMinutes.toString(),
        'is_update': isUpdate.toString(),
        'bedtime': entry.bedTime.toIso8601String(),
        'wake_time': entry.wakeTime.toIso8601String(),
      });
      
      // 🔄 Firestore'a yalnız bu kaydı yaz
      _sync.pushValue(entry);
      
      notifyListeners();
    } catch (e, stackTrace) {
      await CrashlyticsService.instance.recordError(
        e,
        stackTrace,
        reason: 'Sleep Entry Add Failed',
        additionalData: {
          'component': 'SleepProvider',
          'method': 'addSleepEntry',
          'entry_date': entry.date.toIso8601String(),
          'sleep_duration': entry.actualSleep.inMinutes.toString(),
        },
      );
      debugPrint('🚨 Sleep entry add error: $e');
    }
  }
  
  /// Belirli bir gün için uyku verisi al
  SleepEntry? getSleepEntryForDate(DateTime date) {
    return _sleepEntries.where((entry) =>
      entry.date.year == date.year &&
      entry.date.month == date.month &&
      entry.date.day == date.day
    ).firstOrNull;
  }
  
  /// Uyku kaydını sil
  Future<void> deleteSleepEntry(DateTime date) async {
    try {
      _sleepEntries.removeWhere((entry) =>
        entry.date.year == date.year &&
        entry.date.month == date.month &&
        entry.date.day == date.day
      );
      
      _sync.markDeleted(date);
      await _saveSleepData();
      
      // Analytics event - Uyku kaydı silindi
      await AnalyticsService.instance.logEvent('sleep_entry_deleted', {
        'deleted_date': date.toIso8601String(),
        'remaining_entries': _sleepEntries.length.toString(),
      });
      
      // 🔄 Hesaptaki kaydı "silindi" olarak işaretle (diğer cihazlar da öğrenir)
      _sync.pushDeleted(date);
      
      notifyListeners();
    } catch (e, stackTrace) {
      await CrashlyticsService.instance.recordError(
        e,
        stackTrace,
        reason: 'Sleep Entry Delete Failed',
        additionalData: {
          'component': 'SleepProvider',
          'method': 'deleteSleepEntry',
          'delete_date': date.toIso8601String(),
        },
      );
      debugPrint('🚨 Sleep entry delete error: $e');
    }
  }
  
  /// ✅ DÜZELTME: Bu haftanın uyku borcu (Pazartesi-Pazar)
  Duration get weeklyDebt {
    final now = DateTime.now();
    
    // ✅ DÜZELTME: Pazartesi'yi hafta başı olarak al
    // weekday: 1=Pazartesi, 7=Pazar
    final daysToSubtract = now.weekday - 1;
    final startOfWeek = now.subtract(Duration(days: daysToSubtract));
    Duration totalDebt = Duration.zero;
    
    // Pazartesi'den bugüne kadar
    for (int i = 0; i < now.weekday; i++) {
      final date = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day).add(Duration(days: i));
      final entry = getSleepEntryForDate(date);
      
      // Sadece veri girilen günleri hesapla
      if (entry != null && entry.actualSleep > Duration.zero) {
        totalDebt += entry.sleepDebt;
      }
    }
    
    return totalDebt;
  }

  /// ✅ DÜZELTME: Bu haftada veri girilen gün sayısı (Pazartesi-Pazar)
  int get daysWithDataCount {
    final now = DateTime.now();
    
    // ✅ DÜZELTME: Pazartesi'yi hafta başı olarak al
    final daysToSubtract = now.weekday - 1;
    final startOfWeek = now.subtract(Duration(days: daysToSubtract));
    int count = 0;
    
    // Pazartesi'den bugüne kadar
    for (int i = 0; i < now.weekday; i++) {
      final date = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day).add(Duration(days: i));
      final entry = getSleepEntryForDate(date);
      
      if (entry != null && entry.actualSleep > Duration.zero) {
        count++;
      }
    }
    
    return count;
  }
  
  /// Haftalık ortalama uyku süresi (Pzt-Paz)
  /// weeklyEntries ile aynı mantık - grafikteki günlerle tutarlı
  Duration get weeklyAverageSleep {
    final entries = weeklyEntries.where((e) => e.actualSleep > Duration.zero).toList();
    
    if (entries.isEmpty) return Duration.zero;
    
    int totalMinutes = 0;
    for (var entry in entries) {
      totalMinutes += entry.actualSleep.inMinutes;
    }
    
    final averageMinutes = totalMinutes ~/ entries.length;
    return Duration(minutes: averageMinutes);
  }
  
  /// Aylık ortalama uyku süresi (son 30 gün)
  Duration get monthlyAverageSleep {
    final now = DateTime.now();
    int totalMinutes = 0;
    int daysWithData = 0;
    
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final entry = getSleepEntryForDate(date);
      
      if (entry != null && entry.actualSleep > Duration.zero) {
        totalMinutes += entry.actualSleep.inMinutes;
        daysWithData++;
      }
    }
    
    if (daysWithData == 0) return Duration.zero;
    
    final averageMinutes = totalMinutes ~/ daysWithData;
    return Duration(minutes: averageMinutes);
  }
  
  /// Aylık veri girilen gün sayısı
  int get monthlyDaysWithDataCount {
    final now = DateTime.now();
    int count = 0;
    
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final entry = getSleepEntryForDate(date);
      
      if (entry != null && entry.actualSleep > Duration.zero) {
        count++;
      }
    }
    
    return count;
  }
  
  /// Ortalama uyku kalitesi skoru (0-100).
  /// Aralık bazlı algoritma:
  /// - < 5 saat: 0-20 puan (çok yetersiz)
  /// - 5-7 saat: 20-80 puan (yetersiz ama artıyor)
  /// - 7-9 saat: 80-100 puan (sağlıklı aralık, 8 saatte 100)
  /// - 9+ saat: 80'den azalır (fazla uyku)
  int get sleepQualityScore {
    try {
      if (sleepEntries.isEmpty) return 0;

      // Sadece veri olan günleri al
      final entriesWithData = weeklyEntries.where((e) => e.actualSleep > Duration.zero).toList();
      if (entriesWithData.isEmpty) return 0;

      double totalScore = 0;
      for (var entry in entriesWithData) {
        totalScore += sleepQualityScoreForEntry(entry);
      }

      // Ortalamayı al ve tam sayıya yuvarla
      return (totalScore / entriesWithData.length).round().clamp(0, 100);
    } catch (e, stackTrace) {
      // Error handling - Crashlytics'e gönder
      CrashlyticsService.instance.recordError(
        e,
        stackTrace,
        reason: 'Sleep Quality Score Calculation Failed',
        additionalData: {
          'component': 'SleepProvider',
          'method': 'sleepQualityScore',
          'entries_count': sleepEntries.length.toString(),
        },
      );
      debugPrint('🚨 Sleep quality score calculation error: $e');
      return 0; // Fallback değer
    }
  }

  /// Belirli bir uyku kaydı için kalite skorunu hesaplar (0-100).
  int sleepQualityScoreForEntry(SleepEntry entry) {
    final actualHours = entry.actualSleep.inMinutes / 60.0;
    final targetHours = entry.targetSleep.inMinutes / 60.0;
    return _calculateQualityScore(actualHours, targetHours);
  }

  int _calculateQualityScore(double actualHours, double targetHours) {
    if (actualHours <= 0) return 0;

    double score;

    if (actualHours < 5.0) {
      score = (actualHours / 5.0 * 20).clamp(0, 20);
    } else if (actualHours >= 7.0 && actualHours <= 9.0) {
      final distanceFromTarget = (targetHours.clamp(7.0, 9.0) - actualHours).abs();
      score = (100.0 - (distanceFromTarget * 15.0)).clamp(80, 100);
    } else if (actualHours < 7.0) {
      score = (20.0 + ((actualHours - 5.0) / 2.0 * 60.0)).clamp(20, 80);
    } else {
      final excess = actualHours - 9.0;
      score = (80.0 - (excess * 15.0)).clamp(20, 80);
    }

    return score.round().clamp(0, 100);
  }
  
  /// ✅ DÜZELTME: Haftalık uyku verileri (Pazartesi-Pazar)
  List<SleepEntry> get weeklyEntries {
    final now = DateTime.now();
    
    // ✅ DÜZELTME: Pazartesi'yi hafta başı olarak al
    final daysToSubtract = now.weekday - 1;
    final startOfWeek = now.subtract(Duration(days: daysToSubtract));
    final startDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    
    final entries = <SleepEntry>[];
    
    // Pazartesi'den Pazar'a kadar 7 gün (henüz gelmemiş günler de dahil)
    for (int i = 0; i < 7; i++) {
      final date = startDate.add(Duration(days: i));
      
      // Gelecek günleri gösterme
      if (date.isAfter(now)) {
        break;
      }
      
      final entry = getSleepEntryForDate(date);
      
      // Grafik için veri olmasa bile günü temsil eden bir entry ekle
      entries.add(entry ?? SleepEntry(
        date: date,
        bedTime: date, // Uyunmamış gün için sıfır süreli
        wakeTime: date,
      ));
    }
    
    return entries;
  }

  /// Haftalık grafik için maksimum Y ekseni değerini hesaplar.
  double get maxSleepForChart {
    final entries = weeklyEntries;
    if (entries.isEmpty) return 10.0; // 8 + 2 saat

    double maxHours = 8.0; // Standart hedef
    for (var entry in entries) {
      if (entry.actualSleep.inHours > maxHours) {
        maxHours = entry.actualSleep.inHours.toDouble();
      }
    }
    // Grafiğin üstünde biraz boşluk bırakmak için 2 saat ekle
    return (maxHours.ceil() + 2).toDouble();
  }

  /// Haftalık grafik verileri
  List<FlSpot> get weeklyChartData {
    final entries = weeklyEntries;
    final chartData = <FlSpot>[];

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final hours = entry.actualSleep.inHours.toDouble();
      chartData.add(FlSpot(i.toDouble(), hours));
    }

    return chartData;
  }

  /// Uyku borcunu formatla (lokalize)
  String formatSleepDebt(Duration debt) {
    if (debt.isNegative) {
      final positive = -debt;
      final hours = positive.inHours;
      final minutes = positive.inMinutes % 60;
      
      final duration = hours > 0 
          ? AppStrings.hoursMinFormat(hours, minutes)
          : '${minutes}m';
      return AppStrings.deficitFormat(duration);
    } else if (debt.inMinutes > 0) {
      final hours = debt.inHours;
      final minutes = debt.inMinutes % 60;
      
      final duration = hours > 0 
          ? AppStrings.hoursMinFormat(hours, minutes)
          : '${minutes}m';
      return AppStrings.surplusFormat(duration);
    } else {
      return AppStrings.onTargetText;
    }
  }
  
  /// Uyku süresini formatla (lokalize)
  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours > 0) {
      return AppStrings.hoursMinFormat(hours, minutes);
    }

    return '${minutes}${AppStrings.minuteShortSuffix}';
  }
  
  // ================================
  // 🔄 FIRESTORE SYNC METODLARI
  // ================================
  
  /// Hesapla birleştir: her gün için en yeni durum kazanır; silmeler korunur.
  Future<void> _syncFromFirestore() async {
    if (!_sync.signedIn) return;
    try {
      await _sync.sync(() => _sleepEntries, (merged) {
        _sleepEntries = merged..sort((a, b) => b.date.compareTo(a.date));
        notifyListeners();
        _saveSleepData();
      });
    } catch (e) {
      debugPrint('❌ Sleep Firestore sync hatası: $e');
    }
  }


  /// Manuel full sync (kullanıcı giriş yaptığında çağrılır)
  Future<void> performFullSync() async {
    debugPrint('🔄 Sleep full sync başlatılıyor...');
    
    // Önce Firestore'dan yükle
    await _syncFromFirestore();
    
    debugPrint('✅ Sleep full sync tamamlandı');
  }
  
  // ================================
  // 🚪 OTURUM KAPATMA - VERİ TEMİZLEME
  // ================================
  
  /// Hesaba ulaştığı doğrulanmamış kayıtlar (çıkışta kasaya konur); yoksa null.
  Map<String, dynamic>? get unsent => _sync.unsent(_sleepEntries);

  /// Aynı hesabın kasada bekleyen kayıtlarını geri koyar.
  Future<void> addUnsent(Map<String, dynamic> kept) async {
    _sleepEntries = await _sync.addUnsent(kept, _sleepEntries)
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _saveSleepData();
  }

  /// Oturum kapatıldığında TÜM uyku verilerini temizle
  /// Yeni kullanıcı giriş yaptığında Firestore'dan kendi verilerini çekecek
  Future<void> clearAllDataOnLogout() async {
    debugPrint('🚪 Sleep verileri temizleniyor...');
    
    // 1. Memory'deki verileri temizle
    _sleepEntries.clear();
    await _sync.clearLocal();
    
    // 2. SharedPreferences'tan temizle
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('sleep_entries');
      
      debugPrint('✅ Sleep SharedPreferences temizlendi');
    } catch (e) {
      debugPrint('❌ Sleep temizleme hatası: $e');
    }
    
    // 3. UI'ı güncelle
    notifyListeners();
    
    debugPrint('✅ Sleep verileri temizlendi');
  }
} 