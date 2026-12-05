import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/fitness_content.dart';
import '../models/fitness_exercise.dart';

/// Body Mode ilerleme state'i.
/// Haftalık metrikler + program bazlı tamamlanan seansları takip eder.
class FitnessProgressProvider extends ChangeNotifier {
  static const _storageKey = 'fitness_progress_v1';

  final Map<String, int> _programCompletedSessions = {};
  final Map<String, int> _programTotalSessions = {};

  int _weeklyWorkouts = 0;
  int _weeklyMinutes = 0;
  int _streakDays = 0;
  DateTime? _lastWorkoutAt;

  bool _loaded = false;

  bool get isLoaded => _loaded;
  int get weeklyWorkouts => _weeklyWorkouts;
  int get weeklyMinutes => _weeklyMinutes;
  int get streakDays => _streakDays;

  FitnessProgressProvider() {
    _load();
  }

  int getCompletedSessions(String programId) {
    return _programCompletedSessions[programId] ?? 0;
  }

  int getTotalSessions(String programId, {int fallback = 1}) {
    final value = _programTotalSessions[programId];
    if (value == null || value <= 0) return fallback;
    return value;
  }

  FitnessProgram? get activeProgram {
    String? bestProgramId;
    double bestRatio = 0;

    for (final entry in _programCompletedSessions.entries) {
      final total = getTotalSessions(entry.key, fallback: 1);
      if (total <= 0) continue;

      final ratio = entry.value / total;
      if (ratio > 0 && ratio < 1 && ratio >= bestRatio) {
        bestRatio = ratio;
        bestProgramId = entry.key;
      }
    }

    if (bestProgramId == null) return null;

    for (final program in FitnessContent.allPrograms) {
      if (program.id == bestProgramId) {
        return program;
      }
    }

    return null;
  }

  void ensureProgramTracked(FitnessProgram program) {
    _programTotalSessions[program.id] = program.weekCount > 0 ? program.weekCount : 1;
    _programCompletedSessions.putIfAbsent(program.id, () => 0);
    _save();
  }

  void recordProgramSession({
    required FitnessProgram program,
    required int durationMinutes,
  }) {
    ensureProgramTracked(program);

    final totalSessions = getTotalSessions(program.id, fallback: 1);
    final current = getCompletedSessions(program.id);
    if (current < totalSessions) {
      _programCompletedSessions[program.id] = current + 1;
    }

    _weeklyWorkouts += 1;
    _weeklyMinutes += durationMinutes > 0 ? durationMinutes : 1;
    _updateStreak();

    notifyListeners();
    _save();
  }

  void resetAll() {
    _programCompletedSessions.clear();
    _programTotalSessions.clear();
    _weeklyWorkouts = 0;
    _weeklyMinutes = 0;
    _streakDays = 0;
    _lastWorkoutAt = null;

    notifyListeners();
    _save();
  }

  void _updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (_lastWorkoutAt == null) {
      _streakDays = 1;
    } else {
      final previous = DateTime(
        _lastWorkoutAt!.year,
        _lastWorkoutAt!.month,
        _lastWorkoutAt!.day,
      );
      final diffDays = today.difference(previous).inDays;

      if (diffDays == 0) {
        // Aynı gün tekrar antrenman — streak değişmez.
      } else if (diffDays == 1) {
        _streakDays += 1;
      } else {
        _streakDays = 1;
      }
    }

    _lastWorkoutAt = now;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);

      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;

        final completed = (map['programCompletedSessions'] as Map<String, dynamic>? ?? {});
        final totals = (map['programTotalSessions'] as Map<String, dynamic>? ?? {});

        _programCompletedSessions
          ..clear()
          ..addEntries(completed.entries.map((e) => MapEntry(e.key, (e.value as num).toInt())));

        _programTotalSessions
          ..clear()
          ..addEntries(totals.entries.map((e) => MapEntry(e.key, (e.value as num).toInt())));

        _weeklyWorkouts = (map['weeklyWorkouts'] as num?)?.toInt() ?? 0;
        _weeklyMinutes = (map['weeklyMinutes'] as num?)?.toInt() ?? 0;
        _streakDays = (map['streakDays'] as num?)?.toInt() ?? 0;

        final lastWorkoutIso = map['lastWorkoutAt'] as String?;
        if (lastWorkoutIso != null && lastWorkoutIso.isNotEmpty) {
          _lastWorkoutAt = DateTime.tryParse(lastWorkoutIso);
        }
      }
    } catch (_) {
      // Sessiz fallback.
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'programCompletedSessions': _programCompletedSessions,
        'programTotalSessions': _programTotalSessions,
        'weeklyWorkouts': _weeklyWorkouts,
        'weeklyMinutes': _weeklyMinutes,
        'streakDays': _streakDays,
        'lastWorkoutAt': _lastWorkoutAt?.toIso8601String(),
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {
      // Sessiz fallback.
    }
  }
}
