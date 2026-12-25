// Hesap testlerinin ortak telefonu: kalıcı deposu olan, kapanıp açılabilen
// bir cihaz ve ona bağlı sahte hesap deposu.
import 'dart:async';
import 'dart:convert';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/core/storage/local_owner.dart';
import 'package:breathe_flow/evenly/mind/breath_visual.dart';
import 'package:breathe_flow/evenly/mind/sounds/saved_mixes.dart';
import 'package:breathe_flow/evenly/sync/account_sync.dart';
import 'package:breathe_flow/evenly/sync/evenly_cloud_backup.dart';
import 'package:breathe_flow/evenly/sync/personal_prefs.dart';
import 'package:breathe_flow/evenly/today/today_state.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:breathe_flow/providers/journal_provider.dart';
import 'package:breathe_flow/providers/sleep_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_cloud_store.dart';

/// Gerçek depo gibi: bağlanmamış cihaz hesaba yazamaz.
class GatedCloud extends FakeCloudStore {
  String? claimed;

  /// Firestore'un internetsiz hâli: okuma önbellekten gelir, yazma hiç bitmez.
  bool hang = false;
  @override
  bool get isUserLoggedIn => uid != null && uid == claimed;
  @override
  Future<bool> writeDoc(String c, String id, Map<String, dynamic> d) async {
    expect(isUserLoggedIn, isTrue, reason: 'bağlanmadan hesaba yazıldı');
    if (hang) return Completer<bool>().future;
    return super.writeDoc(c, id, d);
  }

  @override
  Future<bool> writeDocs(String c, Map<String, Map<String, dynamic>> docs) async => hang ? Completer<bool>().future : super.writeDocs(c, docs);

  Map<String, dynamic>? doc(String uid, String id) {
    final raw = data['$uid/evenly']?[id]?['json'] as String?;
    if (raw == null) return null;
    final v = jsonDecode(raw);
    return v is Map<String, dynamic> ? v : {'list': v};
  }
}

/// Uyku/günlük gibi hesaba bağlı başka bir küme.
class Diary {
  List<String> rows = [];
  int clears = 0;
}

/// Telefon: kalıcı deposu [open] ile yeniden açılınca (uygulama kapanıp açılınca) durur.
class Phone {
  final GatedCloud cloud;
  Map<String, Object> prefs = {};
  Map<String, String> files = {};
  final Diary diary = Diary();
  late BodyProgress progress;
  late BodyProfile profile;
  late CoachHistory coach;
  late AccountSync sync;
  late SleepProvider sleep;
  late JournalProvider journal;

  /// Kurulu hatırlatma bildirimi var mı; kaç kez kapatıldı.
  bool reminderSet = false;

  /// Yalnız o testin izlediği kümeler (ör. gelişim fotoğrafları).
  final List<AccountScope> extraScopes;
  Phone(this.cloud, {this.extraScopes = const []});

  Future<void> open() async {
    SharedPreferences.setMockInitialValues(prefs);
    DeviceOnlyStore.resetForTest(memoryStore: files);
    cloud.claimed = null;
    LocalOwner.id = LocalOwner.guest;
    ResumeStore.instance.debugReset();
    await ResumeStore.instance.load();
    await CheckpointPostpone.instance.load();
    await SavedMixStore.instance.load();
    await BreathStylePref.load(force: true);
    progress = BodyProgress();
    profile = BodyProfile();
    coach = CoachHistory();
    sleep = SleepProvider(cloud: cloud);
    journal = JournalProvider(cloud: cloud);
    await Future.wait([progress.ready, profile.ready, coach.ready, sleep.ready, journal.ready]);
    sync = AccountSync(
      personal: PersonalPrefs(cancelReminders: () async => reminderSet = false, scheduleReminders: () async => reminderSet = true),
      onClaim: (u) => cloud.claimed = u,
      backup: EvenlyCloudBackup(cloud: () => cloud, progress: progress, profile: profile, coach: coach, debounce: const Duration(days: 1), waitLimit: const Duration(milliseconds: 60))..attach(),
      syncLimit: const Duration(milliseconds: 60),
      scopes: [
        AccountScope(sync: () async {}, clear: () async => {diary.rows = [], diary.clears++}, hasData: () => diary.rows.isNotEmpty),
        AccountScope(sync: sleep.performFullSync, clear: sleep.clearAllDataOnLogout, hasData: () => sleep.sleepEntries.isNotEmpty, ready: () => sleep.ready, key: 'sleep', unsent: () => sleep.unsent, addUnsent: sleep.addUnsent),
        AccountScope(sync: journal.performFullSync, clear: journal.clearAllDataOnLogout, hasData: () => journal.entries.isNotEmpty, ready: () => journal.ready, key: 'journal', unsent: () => journal.unsent, addUnsent: journal.addUnsent),
        ...extraScopes,
      ],
    );
    await sync.ready;
  }

  /// Telefonu bırak (başka telefona geç ya da uygulamayı kapat).
  Future<void> leave() async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final p = await SharedPreferences.getInstance();
    prefs = {for (final k in p.getKeys()) 'flutter.$k': p.get(k)!};
    sync.backup.dispose();
  }

  Future<void> restart() async {
    await leave();
    await open();
  }

  Future<void> onboard({List<Goal> goals = const [Goal.posture], int minutes = 45, Set<Equipment> eq = const {Equipment.dumbbell}}) async {
    profile
      ..goals = List.of(goals)
      ..minutes = minutes
      ..equipment = Set.of(eq)
      ..onboardingDone = true;
    await profile.save();
    await progress.startJourney();
    await progress.setScreening('clear');
  }

  Future<void> workout(int index, {DateTime? at, bool pain = false}) async {
    final t = at ?? DateTime.now().add(Duration(minutes: ++_tick));
    await progress.recordSession(
      SessionRecord(at: t, title: 'Seans', programId: BodyProgress.journeyId, sessionIndex: index, seconds: 900, exercises: 6),
    );
    await progress.recordExerciseLogs([
      ExerciseLog(at: t, exerciseId: 'x$index', index: index, setsPlanned: 2, setsDone: 2, target: 10, done: 10, discomfort: pain),
    ]);
  }

  Future<void> login(String uid, {bool isNew = false}) async {
    cloud.uid = uid;
    await sync.onLogin(uid, isNew: isNew);
  }

  Future<void> logout({bool deleted = false}) async {
    cloud.uid = null;
    await sync.onLogout(deleted: deleted);
  }
}

/// Seanslar dakikalar arayla (aynı milisaniye tek kayıt sayılır).
var _tick = 0;
