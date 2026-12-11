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

  /// [plannedReps]: reçetedeki tekrar; kameranın gerçekten saydığı `reps`'ten
  /// AYRI saklanır. Planlanan tekrar asla yapılmış sayılmaz.
  factory CoachSessionRecord.fromSummary(String exerciseId, MovementSummary s, {required bool beta, DateTime? at, int? plannedReps}) =>
      CoachSessionRecord(exerciseId: exerciseId, at: at ?? DateTime.now(), summary: {...s.toJson(), if (plannedReps != null) 'planned': plannedReps}, beta: beta);

  /// Reçetedeki planlanan tekrar (varsa). Gerçekleşen değildir.
  int? get plannedReps => (summary['planned'] as num?)?.toInt();
}

class CoachHistory extends ChangeNotifier {
  static const _key = 'evenly_coach_history_v1';
  static const maxRecords = 100;
  final bool persist;
  final List<CoachSessionRecord> records = [];

  late final Future<void> ready;

  CoachHistory({this.persist = true}) {
    ready = persist ? _load() : Future.value();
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
    await _save();
  }

  List<Map<String, dynamic>> toBackup() => records.map((e) => e.toJson()).toList();

  /// Hesapla birleşmiş listeyi uygular (en yeni önce).
  Future<void> applyBackup(List<Map<String, dynamic>> list) async {
    records
      ..clear()
      ..addAll(list.map(CoachSessionRecord.fromJson).whereType<CoachSessionRecord>().take(maxRecords));
    await _save();
  }

  Future<void> clearAll() async {
    records.clear();
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    if (!persist) return;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(toBackup()));
  }

  List<CoachSessionRecord> forExercise(String id) => records.where((r) => r.exerciseId == id).toList();
}
