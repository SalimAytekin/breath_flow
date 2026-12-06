import 'package:cloud_firestore/cloud_firestore.dart';

/// Uyku günlüğü kaydı modeli
class JournalEntry {
  final DateTime date;
  final String mood;
  final String note;
  final String dream;

  /// Son değişiklik zamanı (cihazlar arası senkronda en yeni kazanır).
  /// Eski kayıtlarda yoktur; o zaman en eski sayılır.
  final DateTime? updatedAt;

  JournalEntry({
    required this.date,
    required this.mood,
    required this.note,
    required this.dream,
    this.updatedAt,
  });

  JournalEntry stamped([DateTime? at]) => copyWith(updatedAt: at ?? DateTime.now());

  static DateTime? _parseUpdated(dynamic v) => v is String ? DateTime.tryParse(v) : (v is Timestamp ? v.toDate() : null);

  /// JSON'dan oluştur (SharedPreferences için)
  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      date: DateTime.parse(json['date']),
      mood: json['mood'] ?? 'neutral',
      note: json['note'] ?? '',
      dream: json['dream'] ?? '',
      updatedAt: _parseUpdated(json['updatedAt']),
    );
  }

  /// JSON'a dönüştür (SharedPreferences için)
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'mood': mood,
      'note': note,
      'dream': dream,
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  /// Firestore'dan oluştur
  factory JournalEntry.fromFirestore(Map<String, dynamic> data) {
    return JournalEntry(
      date: (data['date'] as Timestamp).toDate(),
      mood: data['mood'] ?? 'neutral',
      note: data['note'] ?? '',
      dream: data['dream'] ?? '',
      updatedAt: _parseUpdated(data['updatedAt']),
    );
  }

  /// Firestore'a dönüştür
  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'mood': mood,
      'note': note,
      'dream': dream,
      'lastUpdated': FieldValue.serverTimestamp(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  JournalEntry copyWith({
    DateTime? date,
    String? mood,
    String? note,
    String? dream,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      date: date ?? this.date,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      dream: dream ?? this.dream,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
