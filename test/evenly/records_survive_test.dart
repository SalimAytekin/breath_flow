import 'dart:convert';

import 'package:breathe_flow/core/calendar.dart';
import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_logic.dart';
import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart' as merge;
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/models/journal_entry.dart';
import 'package:breathe_flow/models/sleep_entry.dart';
import 'package:breathe_flow/providers/journal_provider.dart';
import 'package:breathe_flow/providers/sleep_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kullanıcının girdiği her şey uygulama kapanıp açılınca yerinde mi?
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const progressKey = 'evenly_body_progress_v1';
  final at = DateTime(2026, 12, 16, 18, 30);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DeviceOnlyStore.resetForTest(memoryStore: {});
  });

  SessionRecord session(DateTime at) =>
      SessionRecord(at: at, title: 'Üst vücut ve gövde', programId: BodyProgress.journeyId, sessionIndex: 3, seconds: 1840, exercises: 9, kcal: 145, kcalOpen: true, effort: Effort.right);
  ExerciseLog log(DateTime at, String id) => ExerciseLog(
    exerciseId: id, family: 'push_horizontal', at: at, index: 12, setsPlanned: 4, setsDone: 4, target: 12, done: 11, loadKg: 12.5, effort: ItemEffort.right,
    sets: const [SetResult(12, kg: 12.5), SetResult(12, kg: 12.5), SetResult(11, kg: 12.5), SetResult(10, kg: 12.5)],
  );

  test('profil: hedef, düzey, gün, süre, ekipman, dambıl, ölçü ve kilo geçmişi kalıcı', () async {
    final p = BodyProfile();
    await p.ready;
    p
      ..goals = [Goal.buildMuscle, Goal.posture]
      ..experience = Experience.regular
      ..minutes = 20
      ..daysPerWeek = 4
      ..trainingDays = [1, 2, 4, 6]
      ..equipment = {Equipment.none, Equipment.dumbbell}
      ..dumbbells = [5, 12.5]
      ..onboardingDone = true;
    await p.save();
    await p.setMetrics(weightKg: 92.5, heightCm: 181, age: 36);
    await p.setVoice(false);

    final q = BodyProfile();
    await q.ready;
    expect(q.goals, [Goal.buildMuscle, Goal.posture]);
    expect((q.experience, q.minutes, q.daysPerWeek, q.onboardingDone, q.voiceGuide), (Experience.regular, 20, 4, true, false));
    expect(q.weekdays, [1, 2, 4, 6]);
    expect(q.equipment, containsAll([Equipment.dumbbell]));
    expect(q.dumbbells, [5, 12.5]);
    expect((q.weightKg, q.heightCm, q.age), (92.5, 181, 36));
    expect(q.weightLog.map((e) => e.kg), [92.5]);
  });

  test('antrenman, set ağırlıkları, "zordu" cevabı, hareket tercihi ve nefes seansı kalıcı', () async {
    final p = BodyProgress();
    await p.startJourney(at: at.subtract(const Duration(days: 1)));
    await p.recordSession(session(at));
    await p.updateLastEffort(Effort.hard);
    await p.recordExerciseLogs([log(at, 'push_up')]);
    await p.setExercisePrefs(const ExercisePrefs(excluded: {'burpee'}, preferred: {'squat': 'goblet_squat'}, moreOften: {'push_up'}));
    await p.recordSession(SessionRecord(at: at.add(const Duration(hours: 1)), title: 'Kutu Nefesi', seconds: 180, exercises: 1, kind: SessionRecord.kindMind, ref: 'boxBreathing'));

    final q = BodyProgress();
    await q.ready;
    expect(q.onJourney, isTrue);
    expect(q.completedFor(BodyProgress.journeyId), 4);
    expect(q.history.map((r) => (r.title, r.ref, r.effort)), [('Kutu Nefesi', 'boxBreathing', null), ('Üst vücut ve gövde', null, Effort.hard)]);
    expect(q.lastResult('push_up')!.sets, log(at, 'push_up').sets);
    expect(q.exercisePrefs.excluded, {'burpee'});
    expect(q.exercisePrefs.preferred, {'squat': 'goblet_squat'});
  });

  test('bozuk tek kayıt geçmişin kalanını düşürmez', () async {
    SharedPreferences.setMockInitialValues({
      progressKey: jsonEncode({
        'history': [
          session(at).toJson(),
          {'at': 'bozuk'},
          'metin',
          session(at.subtract(const Duration(days: 2))).toJson(),
        ],
        'completed': {'journey': 7},
      }),
      'journal_entries': [jsonEncode(JournalEntry(date: at, mood: 'good', note: 'n', dream: 'd').toJson()), '{bozuk', '{}'],
      'sleep_entries': ['{}', jsonEncode(SleepEntry(date: at, bedTime: at, wakeTime: at.add(const Duration(hours: 7))).toJson())],
    });
    final p = BodyProgress();
    await p.ready;
    expect(p.history, hasLength(2));
    expect(p.completedFor('journey'), 7);
    final j = JournalProvider(), s = SleepProvider();
    await Future.wait([j.ready, s.ready]);
    expect(j.entries, hasLength(1));
    expect(s.sleepEntries, hasLength(1));
  });

  test('hiç okunamayan kayıt silinmez: üzerine yazılmadan önce kopyası saklanır', () async {
    SharedPreferences.setMockInitialValues({progressKey: '{"history": [yarım kalmış'});
    final p = BodyProgress();
    await p.ready;
    await p.recordSession(session(at));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('${progressKey}_broken'), '{"history": [yarım kalmış');
    expect(jsonDecode(prefs.getString(progressKey)!)['history'], hasLength(1));
  });

  test('dolu geçmiş (iki yıldan fazla) hesap yedeğinin 900 KB sınırına sığar', () async {
    expect((merge.progressHistoryCap, merge.exerciseLogCap), (BodyProgress.historyCap, BodyProgress.exerciseLogCap));
    final p = BodyProgress();
    await p.ready;
    p.history.addAll([for (var i = 0; i < BodyProgress.historyCap; i++) session(at.subtract(Duration(days: i)))]);
    await p.recordExerciseLogs([for (var i = 0; i < BodyProgress.exerciseLogCap; i++) log(at.subtract(Duration(hours: i)), 'dumbbell_bulgarian_split_squat')]);
    await p.recordSession(session(at.add(const Duration(days: 1))));
    expect(p.history, hasLength(BodyProgress.historyCap));
    expect(p.exerciseLog, hasLength(BodyProgress.exerciseLogCap));
    expect(jsonEncode(p.toBackup()).length, lessThan(850000));
  });

  // TZ=Europe/Berlin ile de çalışır: 29 Mart 2026 23 saat, 25 Ekim 2026 25 saattir.
  test('hafta ve gün hesabı yaz saati geçişinde kaymaz', () async {
    for (final sunday in [DateTime(2026, 3, 29), DateTime(2026, 10, 25)]) {
      final monday = DateTime(sunday.year, sunday.month, sunday.day - 6);
      expect(BodyProgress.weekStart(DateTime(sunday.year, sunday.month, sunday.day, 23, 30)), monday);
      expect(addDays(monday, 7), DateTime(sunday.year, sunday.month, sunday.day + 1));
      expect(daysBetween(monday, addDays(monday, 14)), 14);
      final p = BodyProgress();
      await p.ready;
      p.history
        ..clear()
        ..addAll([
          for (final (n, h) in [(7, 0), (6, 23), (0, 0)]) session(DateTime(monday.year, monday.month, monday.day + n, h, 10)),
        ]);
      expect(p.inWeek(sunday).length, 2, reason: 'pazar gecesi bu haftaya, pazartesi 00.10 sonrakine');
      expect(p.weekDays(sunday), [true, false, false, false, false, false, true]);
      final sleep = SleepStats([
        for (var i = 0; i < 7; i++) SleepEntry(date: addDays(monday, i), bedTime: addDays(monday, i), wakeTime: addDays(monday, i).add(const Duration(hours: 7))),
      ], now: DateTime(sunday.year, sunday.month, sunday.day, 22));
      expect(sleep.weekNights, 7);
    }
  });

  test('aynı dosyaya art arda yazmada son yazılan kalır', () async {
    await Future.wait([for (var i = 0; i < 20; i++) DeviceOnlyStore.writeJson('x', {'n': i})]);
    expect(await DeviceOnlyStore.readJson('x'), {'n': 19});
  });
}
