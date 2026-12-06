import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/movement_analyzer.dart';

/// Tekrarın nereden geldiği. Kamerayla sayılan, tempoyla (sesli sayım)
/// varsayılan ve kullanıcının bildirdiği tekrarlar asla karıştırılmaz.
enum RepSource { camera, tempo, self }

/// Bir kamera seansının cihazda saklanan özeti. Görüntü YOKTUR; yalnızca
/// motorun ölçtüğü sayılar. Analytics'e gönderilmez.
class CoachSessionRecord {
  final String exerciseId;
  final DateTime at;
  final RepSource source;
  final bool beta;
  final Map<String, dynamic> summary;

  const CoachSessionRecord({required this.exerciseId, required this.at, required this.summary, this.source = RepSource.camera, this.beta = true});

  int get reps => (summary['reps'] as num?)?.toInt() ?? 0;
  double? get romMean {
    final l = (summary['rom'] as List?)?.cast<num>() ?? const [];
    return l.isEmpty ? null : l.reduce((a, b) => a + b) / l.length;
  }

  Map<String, dynamic> toJson() => {'ex': exerciseId, 'at': at.toIso8601String(), 'src': source.name, 'beta': beta, 's': summary};

  static CoachSessionRecord? fromJson(Map<String, dynamic> j) {
    try {
      return CoachSessionRecord(
        exerciseId: j['ex'] as String,
        at: DateTime.parse(j['at'] as String),
        source: RepSource.values.firstWhere((s) => s.name == j['src'], orElse: () => RepSource.camera),
        beta: j['beta'] as bool? ?? true,
        summary: Map<String, dynamic>.from(j['s'] as Map),
      );
    } catch (_) {
      return null;
    }
  }

  factory CoachSessionRecord.fromSummary(String exerciseId, MovementSummary s, {required bool beta, DateTime? at}) =>
      CoachSessionRecord(exerciseId: exerciseId, at: at ?? DateTime.now(), summary: s.toJson(), beta: beta);
}

class CoachHistory extends ChangeNotifier {
  static const _key = 'evenly_coach_history_v1';
  static const maxRecords = 100;
  final bool persist;
  final List<CoachSessionRecord> records = [];

  CoachHistory({this.persist = true}) {
    if (persist) _load();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null) return;
      final list = (jsonDecode(raw) as List).cast<Map>().map((m) => CoachSessionRecord.fromJson(Map<String, dynamic>.from(m))).whereType<CoachSessionRecord>();
      records
        ..clear()
        ..addAll(list);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('CoachHistory load: $e');
    }
  }

  Future<void> add(CoachSessionRecord r) async {
    records.insert(0, r);
    if (records.length > maxRecords) records.removeRange(maxRecords, records.length);
    notifyListeners();
    if (!persist) return;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(records.map((e) => e.toJson()).toList()));
  }

  List<CoachSessionRecord> forExercise(String id) => records.where((r) => r.exerciseId == id).toList();
}
