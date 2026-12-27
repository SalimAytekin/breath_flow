import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../domain/body_models.dart';
import '../domain/session_builder.dart';

/// Body içeriğini (hareketler ve programlar) JSON dosyalarından bir kez okur.
///
/// İçerik koddan ayrıdır: metinler `assets/content/body/` altındadır ve
/// ileride sunucudan da güncellenebilir.
class BodyContent extends ChangeNotifier {
  static const exercisesAsset = 'assets/content/body/exercises.json';
  static const programsAsset = 'assets/content/body/programs.json';

  final Map<String, Exercise> _exercises = {};
  final List<Program> _programs = [];
  bool _loaded = false;
  Object? _error;

  bool get isLoaded => _loaded;
  Object? get error => _error;
  /// Bütün hareketler; kaldırılanlar da (eski kayıtlar açılsın diye), görseli beklenenler de.
  Map<String, Exercise> get exercises => _exercises;

  /// Kütüphanede görünen hareketler.
  List<Exercise> get exerciseList => _listed.toList(growable: false);
  Iterable<Exercise> get _listed => _exercises.values.where((e) => !e.retired && !e.hidden);
  List<Program> get programs => _programs;
  SessionBuilder get builder => SessionBuilder(_exercises);

  BodyContent() {
    load();
  }

  /// Testlerde ve önizlemede içerik doğrudan verilebilir.
  BodyContent.fromData(List<Exercise> exercises, List<Program> programs) {
    for (final e in exercises) {
      _exercises[e.id] = e;
    }
    _programs.addAll(programs);
    _loaded = true;
  }

  /// Testler için: içerik henüz gelmemiş hâl; [debugFill] ile dolar.
  @visibleForTesting
  BodyContent.pending();

  @visibleForTesting
  void debugFill(List<Exercise> exercises, List<Program> programs) {
    _exercises.addEntries(exercises.map((e) => MapEntry(e.id, e)));
    _programs.addAll(programs);
    _loaded = true;
    notifyListeners();
  }

  Future<void> load() async {
    try {
      final exRaw = await rootBundle.loadString(exercisesAsset);
      final prRaw = await rootBundle.loadString(programsAsset);
      final parsed = await compute(_parse, [exRaw, prRaw]);
      _exercises
        ..clear()
        ..addEntries(parsed.$1.map((e) => MapEntry(e.id, e)));
      _programs
        ..clear()
        ..addAll(parsed.$2);
      _loaded = true;
    } catch (e, st) {
      _error = e;
      if (kDebugMode) debugPrint('BodyContent load error: $e\n$st');
    }
    notifyListeners();
  }

  static (List<Exercise>, List<Program>) _parse(List<String> raw) => parseContent(raw[0], raw[1]);

  static (List<Exercise>, List<Program>) parseContent(String exercisesJson, String programsJson) {
    final ex = (jsonDecode(exercisesJson) as List).map((e) => Exercise.fromJson(e as Map<String, dynamic>)).toList();
    final pr = (jsonDecode(programsJson) as List).map((e) => Program.fromJson(e as Map<String, dynamic>)).toList();
    return (ex, pr);
  }

  Exercise? exercise(String id) => _exercises[id];

  Program? program(String id) {
    for (final p in _programs) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Program> get plans => _programs.where((p) => p.isPlan).toList();
  List<Program> get singles => _programs.where((p) => !p.isPlan).toList();

  /// Programın ana hareketlerinin istediği ağırlık ekipmanı (dambıl, halter, bant).
  Set<Equipment> gearFor(Program p) => {
        for (final s in p.sessions)
          for (final i in s.main)
            ...?_exercises[i.exerciseId]?.equipment.where(loadedGear.contains),
      };

  /// Kullanıcıda olmayan ekipmanı gerektirmeyen program önce gelir.
  bool gearOk(Program p, Set<Equipment> owned) => gearFor(p).every(owned.contains);

  List<Program> programsFor(Goal goal) => _programs.where((p) => p.goals.contains(goal)).toList();

  List<Exercise> byCategory(ExerciseCategory c) =>
      _listed.where((e) => e.category == c).toList()..sort((a, b) => a.level.compareTo(b.level));

  List<Exercise> withCamera() =>
      _listed.where((e) => e.camera.status != CameraStatus.none).toList()
        ..sort((a, b) => b.camera.status.index.compareTo(a.camera.status.index));

  /// Onboarding cevaplarına göre önerilen plan.
  Program? recommend({required List<Goal> goals, required Experience experience, required int minutes, Set<Equipment> equipment = const {}}) {
    if (_programs.isEmpty) return null;
    final maxLevel = experience == Experience.regular ? 2 : 1;
    int score(Program p) {
      var s = 0;
      for (var i = 0; i < goals.length; i++) {
        if (p.goals.contains(goals[i])) s += 10 - i * 2;
      }
      if (p.level <= maxLevel) s += 4;
      if (p.level > maxLevel) s -= 6;
      s -= ((p.targetMinutes - minutes).abs() / 5).round();
      if (!p.premium || p.freeWeeks > 0) s += 2;
      if (p.isPlan) s += 3;
      final gear = gearFor(p);
      if (!gear.every(equipment.contains)) s -= 12;
      if (gear.isNotEmpty && gear.every(equipment.contains)) s += 3;
      return s;
    }

    final sorted = [..._programs]..sort((a, b) => score(b).compareTo(score(a)));
    return sorted.first;
  }
}

/// Ağırlık sayılan ekipman: programlar ve yolculuk bunlara göre ayrışır.
const loadedGear = {Equipment.dumbbell, Equipment.barbell, Equipment.band};
