import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/fitness_exercise.dart';

/// Global kullanıcı hedefi state'i.
/// Onboarding'de seçilir, recommendation mantığında kullanılır.
/// SharedPreferences ile kalıcı hale getirilmiştir — uygulama restart'ında korunur.
class UserGoalProvider extends ChangeNotifier {
  static const _keyGoal = 'fitness_user_goal';
  static const _keyLevel = 'fitness_user_level';
  static const _keyLimitation = 'fitness_user_limitation';
  static const _keyDuration = 'fitness_user_duration';
  static const _keyOnboardingDone = 'fitness_onboarding_done';

  UserGoal _goal = UserGoal.posture;
  DifficultyLevel _fitnessLevel = DifficultyLevel.beginner;
  PhysicalLimitation _limitation = PhysicalLimitation.none;
  int _durationMinutes = 10;
  bool _onboardingDone = false;
  bool _isLoaded = false;

  UserGoal get goal => _goal;
  DifficultyLevel get fitnessLevel => _fitnessLevel;
  PhysicalLimitation get limitation => _limitation;
  int get durationMinutes => _durationMinutes;
  bool get onboardingDone => _onboardingDone;
  bool get isLoaded => _isLoaded;

  /// SharedPreferences'tan yükle — uygulama başlangıcında çağrılır
  Future<void> load() async {
    if (_isLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      final goalStr = prefs.getString(_keyGoal);
      if (goalStr != null) {
        _goal = UserGoal.values.firstWhere(
          (g) => g.name == goalStr,
          orElse: () => UserGoal.posture,
        );
      }

      final levelStr = prefs.getString(_keyLevel);
      if (levelStr != null) {
        _fitnessLevel = DifficultyLevel.values.firstWhere(
          (l) => l.name == levelStr,
          orElse: () => DifficultyLevel.beginner,
        );
      }

      final limitationStr = prefs.getString(_keyLimitation);
      if (limitationStr != null) {
        _limitation = PhysicalLimitation.values.firstWhere(
          (l) => l.name == limitationStr,
          orElse: () => PhysicalLimitation.none,
        );
      }

      _durationMinutes = prefs.getInt(_keyDuration) ?? 10;
      _onboardingDone = prefs.getBool(_keyOnboardingDone) ?? false;
    } catch (_) {}
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setGoal(UserGoal goal) async {
    _goal = goal;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGoal, goal.name);
  }

  Future<void> setFitnessLevel(DifficultyLevel level) async {
    _fitnessLevel = level;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLevel, level.name);
  }

  Future<void> setLimitation(PhysicalLimitation limitation) async {
    _limitation = limitation;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLimitation, limitation.name);
  }

  Future<void> setDuration(int minutes) async {
    _durationMinutes = minutes;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyDuration, minutes);
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingDone, true);
  }

  Future<void> resetOnboarding() async {
    _onboardingDone = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingDone, false);
  }
}
