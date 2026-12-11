// Hassas veriler (rahatsızlık bildirimi, tarama sonucu, ayrıntılı koç geçmişi)
// yedeğe giren SharedPreferences'ta tutulmaz; cihaz-içi (yedek dışı) depoya
// taşınır. Eski kurulumdan taşıma veri kaybetmez.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ExerciseLog log(int i, {bool discomfort = false}) => ExerciseLog(
      exerciseId: 'squat',
      at: DateTime(2026, 12, 1 + i),
      index: i,
      setsPlanned: 2,
      setsDone: 2,
      target: 10,
      done: 10,
      discomfort: discomfort,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, String> mem;
  setUp(() {
    mem = {};
    DeviceOnlyStore.resetForTest(memoryStore: mem);
  });
  tearDown(() => DeviceOnlyStore.resetForTest());

  Future<Map<String, dynamic>> prefsJson(String key) async => jsonDecode((await SharedPreferences.getInstance()).getString(key)!) as Map<String, dynamic>;

  group('BodyProgress', () {
    test('rahatsızlık ve tarama prefs\'e yazılmaz, cihaz-içi depoda kalır ve geri okunur', () async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProgress();
      await p.ready;
      await p.recordExerciseLogs([log(0, discomfort: true), log(1)]);
      await p.setScreening('caution');

      final pj = await prefsJson('evenly_body_progress_v1');
      expect(pj.containsKey('screening'), isFalse);
      expect(jsonEncode(pj), isNot(contains('"dc"')));
      expect(jsonEncode(pj), isNot(contains('discomfort')));
      expect((pj['xlog'] as List), hasLength(2), reason: 'normal hareket geçmişi yedeklenebilir yerde kalır');
      expect(mem.keys, contains('${BodyProgress.sensitiveFile}.json'));

      final again = BodyProgress();
      await again.ready;
      expect(again.screening, 'caution');
      expect(again.exerciseLog.where((l) => l.discomfort), hasLength(1));
    });

    test('eski kurulum: prefs\'teki hassas alanlar kayıpsız taşınır ve prefs\'ten çıkar', () async {
      final legacy = {
        'history': [],
        'xlog': [log(0, discomfort: true).toJson(), log(1).toJson()],
        'screening': 'ok',
      };
      SharedPreferences.setMockInitialValues({'evenly_body_progress_v1': jsonEncode(legacy)});
      final p = BodyProgress();
      await p.ready;
      await Future<void>.delayed(Duration.zero);
      expect(p.screening, 'ok');
      expect(p.exerciseLog.where((l) => l.discomfort), hasLength(1));
      final pj = await prefsJson('evenly_body_progress_v1');
      expect(pj.containsKey('screening'), isFalse);
      expect(jsonEncode(pj), isNot(contains('discomfort')));
      final dev = jsonDecode(mem['${BodyProgress.sensitiveFile}.json']!) as Map;
      expect(dev['screening'], 'ok');
      expect(dev['discomfort'], [log(0).key]);
    });

    test('depo kullanılamazsa veri kaybolmaz: eskisi gibi prefs\'te kalır', () async {
      DeviceOnlyStore.resetForTest(); // bellek yok, platform eklentisi yok → kullanılamaz
      SharedPreferences.setMockInitialValues({});
      final p = BodyProgress();
      await p.ready;
      await p.setScreening('stop');
      final pj = await prefsJson('evenly_body_progress_v1');
      expect(pj['screening'], 'stop');
    });
  });

  group('CoachHistory', () {
    Map<String, dynamic> rec(int day) => {
          'ex': 'squat',
          'at': DateTime(2026, 12, day).toIso8601String(),
          'src': 'camera',
          'beta': true,
          's': {'reps': 8, 'durationMs': 60000, 'rom': 92.5, 'faults': {'kneesIn': 2}},
        };

    test('prefs\'te yalnız özet; ayrıntı cihaz-içi depoda, eski kayıt taşınır', () async {
      SharedPreferences.setMockInitialValues({'evenly_coach_history_v1': jsonEncode([rec(2), rec(1)])});
      final h = CoachHistory();
      await h.ready;
      await Future<void>.delayed(Duration.zero);
      expect(h.records, hasLength(2));
      expect(h.records.first.summary['rom'], 92.5, reason: 'cihazda ayrıntı korunur');
      final raw = (await SharedPreferences.getInstance()).getString('evenly_coach_history_v1')!;
      expect(raw, isNot(contains('rom')));
      expect(raw, isNot(contains('faults')));
      expect(raw, contains('"reps":8'));
      expect(mem['${CoachHistory.deviceFile}.json'], contains('rom'));

      final again = CoachHistory();
      await again.ready;
      expect(again.records.first.summary['faults'], {'kneesIn': 2});
    });
  });

  test('Android yedek kuralları cihaz-içi klasörü hariç tutar, gerisini bozmaz', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
    expect(manifest, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
    expect(manifest, isNot(contains('allowBackup="false"')));
    for (final f in ['backup_rules', 'data_extraction_rules']) {
      final xml = File('android/app/src/main/res/xml/$f.xml').readAsStringSync();
      expect(xml, contains('<exclude domain="file" path="${DeviceOnlyStore.folder}/" />'));
      expect(xml, isNot(contains('<include')), reason: 'include eklenirse diğer veriler yedekten düşer');
      expect(xml, isNot(contains('sharedpref')));
    }
    expect(File('ios/Runner/AppDelegate.swift').readAsStringSync(), contains('isExcludedFromBackup = true'));
  });
}
