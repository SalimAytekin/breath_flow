import 'dart:convert';

import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/evenly/sync/evenly_cloud_backup.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cloud_store.dart';

DateTime t(int day, [int h = 9]) => DateTime(2026, 11, day, h);

SessionRecord session(DateTime at, {String title = 'Seans', String? program, int? index, Effort? effort, String kind = SessionRecord.kindBody}) =>
    SessionRecord(at: at, title: title, programId: program, sessionIndex: index, seconds: 600, exercises: 5, effort: effort, kind: kind);

Map<String, dynamic> j(SessionRecord r) => r.toJson();

/// Tek bir "cihaz": kendi modelleri ve yedek servisi. Cihazlar aynı sahte hesabı paylaşır.
class Device {
  final BodyProgress progress = BodyProgress(persist: false);
  final BodyProfile profile = BodyProfile();
  final CoachHistory coach = CoachHistory(persist: false);
  late final EvenlyCloudBackup backup;
  Device(FakeCloudStore cloud) {
    backup = EvenlyCloudBackup(cloud: () => cloud, progress: progress, profile: profile, coach: coach, debounce: Duration.zero);
  }
}

Map<String, dynamic> cloudJson(FakeCloudStore c, String doc, {String uid = 'u1'}) {
  final raw = c.data['$uid/evenly']![doc]!['json'] as String;
  final v = jsonDecode(raw);
  return v is Map<String, dynamic> ? v : {'list': v};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('birleştirme kuralları', () {
    test('seans geçmişi birleşir, aynı seans tek kalır, en yeni önce', () {
      final a = session(t(1)), b = session(t(2)), c = session(t(3), kind: SessionRecord.kindMind);
      final m = mergeProgress({'history': [j(c), j(a)]}, {'history': [j(b), j(a)]});
      expect((m['history'] as List).map((e) => e['at']), [c, b, a].map((e) => e.at.toIso8601String()));
    });

    test('"Nasıl geçti?" cevabı olan taraf kaybolmaz', () {
      final r = session(t(1), program: 'p', index: 0);
      final withEffort = session(t(1), program: 'p', index: 0, effort: Effort.hard);
      final m = mergeProgress({'history': [j(r)]}, {'history': [j(withEffort)]});
      expect((m['history'] as List).single['effort'], 'hard');
    });

    test('plan ilerlemesi büyük olan; aktif plan ve yoğunluk son değişenden', () {
      final m = mergeProgress(
        {'completed': {'a': 3, 'b': 1}, 'intensity': {'a': 1}, 'active': 'a', 'settingsAt': t(1).toIso8601String()},
        {'completed': {'a': 2, 'b': 4, 'c': 1}, 'intensity': {'b': -1}, 'active': 'b', 'settingsAt': t(2).toIso8601String()},
      );
      expect(m['completed'], {'a': 3, 'b': 4, 'c': 1});
      expect(m['active'], 'b');
      expect(m['intensity'], {'b': -1});
    });

    test('zamanı olmayan (eski sürüm) ayar eski sayılır', () {
      final m = mergeProgress({'active': 'old'}, {'active': 'new', 'settingsAt': t(1).toIso8601String()});
      expect(m['active'], 'new');
    });

    test('geçmiş 500 kayıtla, Koç 100 kayıtla sınırlı', () {
      final local = [for (var i = 0; i < 400; i++) j(session(DateTime(2026, 1, 1).add(Duration(hours: i))))];
      final remote = [for (var i = 400; i < 700; i++) j(session(DateTime(2026, 1, 1).add(Duration(hours: i))))];
      final m = mergeProgress({'history': local}, {'history': remote});
      expect((m['history'] as List), hasLength(progressHistoryCap));
      final coach = [for (var i = 0; i < 150; i++) {'ex': 'squat', 'at': DateTime(2026, 1, 1).add(Duration(hours: i)).toIso8601String(), 's': {}}];
      expect(mergeCoach(coach.sublist(0, 80), coach.sublist(80)), hasLength(coachCap));
    });

    test('profil: son değişen kazanır; düzenlenmemiş cihaz profili hesaptakini ezmez', () {
      final older = {'minutes': 10, 'done': true, 'updatedAt': t(1).toIso8601String()};
      final newer = {'minutes': 20, 'done': true, 'updatedAt': t(2).toIso8601String()};
      expect(mergeProfile(older, newer)['minutes'], 20);
      expect(mergeProfile(newer, older)['minutes'], 20);
      expect(mergeProfile({'minutes': 10, 'done': false}, {'minutes': 25, 'done': true})['minutes'], 25);
      expect(mergeProfile({'minutes': 10, 'done': true}, null)['minutes'], 10);
    });
  });

  group('EvenlyCloudBackup', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('iki cihazdaki seanslar ve plan ilerlemesi birleşir', () async {
      final cloud = FakeCloudStore();
      final a = Device(cloud);
      await a.progress.recordSession(session(t(1), program: 'p', index: 0));
      await a.profile.ready;
      a.profile
        ..minutes = 15
        ..onboardingDone = true;
      await a.profile.save();
      expect(await a.backup.sync(), isTrue);
      expect(cloudJson(cloud, 'progress')['completed'], {'p': 1});
      expect(cloudJson(cloud, 'profile')['minutes'], 15);

      SharedPreferences.setMockInitialValues({}); // ikinci cihaz
      final b = Device(cloud);
      await b.progress.recordSession(session(t(2), program: 'p', index: 1));
      await b.progress.recordSession(session(t(3), title: 'Nefes', kind: SessionRecord.kindMind));
      expect(await b.backup.sync(), isTrue);
      expect(b.progress.history, hasLength(3));
      expect(b.progress.completedFor('p'), 2);
      expect(b.profile.minutes, 15, reason: 'onboarding yapılmamış cihaz hesaptaki profili alır');
      expect(b.profile.onboardingDone, isTrue);

      expect(await a.backup.sync(), isTrue);
      expect(a.progress.history.map((r) => r.at), [t(3), t(2), t(1)]);
      expect(a.progress.completedFor('p'), 2);
    });

    test('değişiklikten sonra kendiliğinden yedeklenir', () async {
      final cloud = FakeCloudStore();
      final d = Device(cloud)..backup.attach();
      await d.coach.add(CoachSessionRecord(exerciseId: 'squat', at: t(4), summary: const {'reps': 8}));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(cloudJson(cloud, 'coach')['list'], hasLength(1));
      d.backup.dispose();
    });

    test('değişiklik yoksa hesaba yeniden yazılmaz', () async {
      final cloud = FakeCloudStore();
      final d = Device(cloud);
      await d.progress.recordSession(session(t(1)));
      await d.backup.sync();
      final writes = cloud.writes;
      await d.backup.sync();
      expect(cloud.writes, writes);
    });

    test('başka hesap girerse önceki hesabın ilerlemesi cihazdan silinir', () async {
      final cloud = FakeCloudStore();
      final d = Device(cloud);
      await d.progress.recordSession(session(t(1), title: 'u1 seansı'));
      await d.backup.sync();
      cloud.uid = 'u2';
      await d.backup.sync();
      expect(d.progress.history, isEmpty);
      expect(cloudJson(cloud, 'progress', uid: 'u2')['history'], isEmpty);
      expect(cloudJson(cloud, 'progress')['history'], hasLength(1), reason: 'u1 hesabı olduğu gibi kalır');
    });

    test('girişsiz yapılan seanslar giren hesaba eklenir', () async {
      final cloud = FakeCloudStore()..uid = null;
      final d = Device(cloud);
      await d.progress.recordSession(session(t(1)));
      expect(await d.backup.sync(), isFalse);
      expect(cloud.writes, 0);
      cloud.uid = 'u1';
      expect(await d.backup.onLogin(), isTrue);
      expect(cloudJson(cloud, 'progress')['history'], hasLength(1));
    });

    test('çıkışta ilerleme silinir; yazılamamış değişiklik varsa saklanır', () async {
      final cloud = FakeCloudStore();
      final d = Device(cloud)..backup.attach();
      await d.progress.recordSession(session(t(1)));
      await d.backup.sync();
      await d.backup.onLogout();
      expect(d.progress.history, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(EvenlyCloudBackup.ownerKey), isNull);

      await d.backup.onLogin(); // hesaptan geri gelir
      expect(d.progress.history, hasLength(1));

      cloud.online = false;
      await d.progress.recordSession(session(t(2)));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await d.backup.onLogout();
      expect(d.progress.history, hasLength(2), reason: 'hesaba yazılmadı, silinmemeli');

      cloud.online = true;
      await d.backup.onLogin();
      expect(cloudJson(cloud, 'progress')['history'], hasLength(2));
      d.backup.dispose();
    });
  });

  group('Koç verisi gizliliği', () {
    final detailed = {'reps': 8, 'durationMs': 60000, 'heldMs': 0, 'rom': [92.0, 95.0], 'romMetric': 'knee', 'faults': {'valgus': 2}, 'left': 91.0, 'right': 97.0, 'partials': 3, 'coverage': 0.9, 'lowConfidence': ['valgus'], 'meanRepMs': 3000};

    test('hesaba yalnız ayrıntısız özet gider; ayrıntılar cihazda kalır', () async {
      final cloud = FakeCloudStore();
      final d = Device(cloud);
      await d.coach.add(CoachSessionRecord(exerciseId: 'squat', at: t(4), summary: detailed));
      expect(await d.backup.sync(), isTrue);
      final sent = (cloudJson(cloud, 'coach')['list'] as List).single as Map;
      expect(sent['ex'], 'squat');
      expect(sent['s'], {'reps': 8, 'durationMs': 60000, 'heldMs': 0});
      final raw = cloud.data['u1/evenly']!['coach']!['json'] as String;
      for (final k in ['rom', 'faults', 'left', 'right', 'partials', 'coverage', 'lowConfidence', 'meanRepMs']) {
        expect(raw.contains('"$k"'), isFalse, reason: '$k hesaba gitmemeli');
      }
      expect(d.coach.records.single.summary['rom'], [92.0, 95.0], reason: 'cihazda kalır');
    });

    test('eski yedekteki ayrıntılı kayıt cihaza ayrıntısıyla geri yüklenmez, hesapta da silinmez', () async {
      final cloud = FakeCloudStore();
      final old = {'ex': 'squat', 'at': t(2).toIso8601String(), 'src': 'camera', 'beta': true, 's': detailed};
      cloud.data['u1/evenly'] = {
        'coach': {'v': 1, 'json': jsonEncode([old])},
      };
      final d = Device(cloud);
      expect(await d.backup.sync(), isTrue);
      final local = d.coach.records.single.summary;
      expect(local.keys.toSet(), {'reps', 'durationMs', 'heldMs'});
      final remote = (cloudJson(cloud, 'coach')['list'] as List).single as Map;
      expect(remote['s'], detailed, reason: 'sunucudaki mevcut kayıt izinsiz değiştirilmez');
    });

    test('sanitizeCoachRecord bilinmeyen alanları atar', () {
      final r = sanitizeCoachRecord({'ex': 'x', 'at': 'a', 'landmarks': [1, 2], 's': {'reps': 1, 'video': 'v'}});
      expect(r, {'ex': 'x', 'at': 'a', 's': {'reps': 1}});
    });
  });
  group('kamera koçu hakları', () {
    test('birleştirmede büyük sayaç kalır', () {
      expect(mergeProgress({'coachTrials': 2}, {'coachTrials': 4})['coachTrials'], 4);
      expect(mergeProgress({'coachTrials': 5}, {})['coachTrials'], 5);
      expect(mergeProgress({}, {}).containsKey('coachTrials'), isFalse);
    });

    test('yeniden kurulumda hesaptaki sayaç geçerli', () async {
      SharedPreferences.setMockInitialValues({});
      final progress = BodyProgress(persist: false);
      await progress.applyBackup({'coachTrials': 4});
      final access = CoachAccess()..bind(progress);
      await Future<void>.delayed(Duration.zero);
      expect(access.remaining, 1);
      await access.consume(false);
      expect(access.remaining, 0);
      expect(progress.toBackup()['coachTrials'], 5);
    });
  });
}
