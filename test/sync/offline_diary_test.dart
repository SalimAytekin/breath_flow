// İnternetsiz yazılan uyku ve günlük kayıtları çıkışta kaybolmaz, başkasına
// geçmez; kilo ve boy telefonun kendi yedeğine giren ayarlarda durmaz.
import 'dart:convert';

import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/core/storage/local_owner.dart';
import 'package:breathe_flow/evenly/sync/evenly_cloud_backup.dart';
import 'package:breathe_flow/evenly/sync/personal_prefs.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/models/journal_entry.dart';
import 'package:breathe_flow/models/sleep_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/phone.dart';

SleepEntry _night(int day, {int hours = 8}) =>
    SleepEntry(date: DateTime(2026, 12, day), bedTime: DateTime(2026, 12, day, 1), wakeTime: DateTime(2026, 12, day, 1 + hours));
JournalEntry _dream(int day, String text) => JournalEntry(date: DateTime(2026, 12, day), mood: 'good', note: '', dream: text);

Future<(GatedCloud, Phone)> _account() async {
  final cloud = GatedCloud();
  final t = Phone(cloud);
  await t.open();
  await t.onboard();
  await t.login('a', isNew: true);
  await t.sleep.addSleepEntry(_night(1));
  await t.journal.addOrUpdateEntry(_dream(1, 'eski rüya'));
  await t.sync.onLogin('a');
  return (cloud, t);
}

List<int> _days(Phone t) => [for (final e in t.sleep.sleepEntries) e.date.day]..sort();
String _vault(Phone t) => t.files['${PersonalPrefs.vaultFile}.json'] ?? '';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    DeviceOnlyStore.resetForTest();
    LocalOwner.id = LocalOwner.guest;
  });

  group('internetsiz uyku ve günlük', () {
    test('çıkışta saklanır, başka hesapta görünmez, aynı hesap dönünce gelir ve hesaba yazılır', () async {
      final (cloud, t) = await _account();
      cloud.online = false;
      await t.sleep.addSleepEntry(_night(2));
      await t.journal.addOrUpdateEntry(_dream(2, 'çevrimdışı rüya'));
      await t.logout();
      expect(t.sleep.sleepEntries, isEmpty);
      expect(t.journal.entries, isEmpty);
      expect(jsonEncode(t.prefs), isNot(contains('çevrimdışı rüya')));

      cloud.online = true;
      await t.login('b', isNew: true);
      expect(t.sleep.sleepEntries, isEmpty);
      expect(t.journal.entries, isEmpty);
      await t.logout();
      expect('${cloud.data['b/journal_entries']}', isNot(contains('rüya')));

      await t.login('a');
      expect(_days(t), [1, 2]);
      expect(t.journal.entries.map((e) => e.dream), ['çevrimdışı rüya', 'eski rüya']);
      expect(cloud.data['a/sleep_entries']!.keys, containsAll(['2026-12-01', '2026-12-02']));
      expect('${cloud.data['a/journal_entries']}', contains('çevrimdışı rüya'));
      expect(_vault(t), isNot(contains('çevrimdışı')), reason: 'geri verilince kasada kalmaz');
    });

    test('bitmeyen yazma ve uygulamanın kapanması da kaybettirmez', () async {
      final (cloud, t) = await _account();
      cloud
        ..hang = true
        ..server = false;
      await t.sleep.addSleepEntry(_night(3));
      await t.restart();
      cloud.uid = 'a';
      await t.sync.onLogin('a');
      await t.logout().timeout(const Duration(seconds: 2));
      await t.restart();
      cloud
        ..hang = false
        ..server = true;
      await t.login('a');
      expect(_days(t), [1, 3]);
      expect(cloud.data['a/sleep_entries']!.keys, contains('2026-12-03'));
    });

    test('önbellekten okunan cevap "hesaba ulaştı" sayılmaz', () async {
      final (cloud, t) = await _account();
      // Firestore internetsizken bekleyen yazmayı okumada geri verir.
      cloud.hang = true;
      cloud.server = false;
      await t.sleep.addSleepEntry(_night(4));
      await t.sleep.deleteSleepEntry(DateTime(2026, 12, 1));
      final e = t.sleep.sleepEntries.firstWhere((x) => x.date.day == 4);
      cloud.data['a/sleep_entries']!['2026-12-04'] = {...e.toJson(), 'deleted': false};
      await t.sync.onLogin('a');
      final kept = t.sleep.unsent!;
      expect((kept['items'] as List).map((x) => (x as Map)['date']), contains(startsWith('2026-12-04')));
      expect((kept['deleted'] as Map).keys, ['2026-12-01']);
    });

    test('internetsiz silinen kayıt geri gelmez, hesapta da silinir', () async {
      final (cloud, t) = await _account();
      cloud.online = false;
      await t.sleep.deleteSleepEntry(DateTime(2026, 12, 1));
      await t.logout();
      cloud.online = true;
      await t.login('a');
      expect(t.sleep.sleepEntries, isEmpty);
      expect(cloud.data['a/sleep_entries']!['2026-12-01']!['deleted'], isTrue);
    });

    test('bu sırada başka telefonda yazılan daha yeni kayıt ezilmez', () async {
      final (cloud, t) = await _account();
      cloud.online = false;
      await t.journal.addOrUpdateEntry(_dream(1, 'eski telefonda'));
      await t.logout();
      cloud.online = true;
      cloud.data['a/journal_entries']!['2026-12-01'] = {
        ...cloud.data['a/journal_entries']!['2026-12-01']!,
        'dream': 'yeni telefonda',
        'updatedAt': DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
      };
      await t.login('a');
      expect(t.journal.entries.single.dream, 'yeni telefonda');
    });

    test('hesaba ulaşmış kayıt kasaya konmaz', () async {
      final (_, t) = await _account();
      expect(t.sleep.unsent, isNull);
      expect(t.journal.unsent, isNull);
      await t.logout();
      expect(_vault(t), isNot(contains('unsent')));
    });

    test('bu bilgi tutulmadan önce yazılmış kayıtlar bekliyor sayılır', () async {
      final (_, t) = await _account();
      await t.leave();
      t.prefs.remove('flutter.sleep_entries_pending_v1');
      await t.open();
      expect(t.sleep.unsent!['items'], hasLength(1));
    });

    test('hesap silinince kasada bekleyen kayıt kalmaz', () async {
      final (cloud, t) = await _account();
      cloud.online = false;
      await t.journal.addOrUpdateEntry(_dream(2, 'silinecek'));
      await t.logout(deleted: true);
      expect(jsonEncode(t.files), isNot(contains('silinecek')));
    });
  });

  group('hesap sınırı hesaba gitmemiş kaydı düşürmez', () {
    Map<String, dynamic> file(Phone t, String name) => jsonDecode(t.files['$name.json'] ?? '{}') as Map<String, dynamic>;

    /// Dört kişi daha girip çıkar: üç hesaplık sınır aşılır.
    Future<void> others(GatedCloud cloud, Phone t) async {
      cloud.online = true;
      for (final u in ['b', 'c', 'd', 'e']) {
        await t.login(u, isNew: true);
        await t.onboard();
        expect(await t.sync.backup.sync(), isTrue);
        expect(t.sleep.sleepEntries, isEmpty);
        expect(t.progress.history, isEmpty);
        expect(t.profile.weightKg, isNull);
        await t.logout();
      }
      await t.restart();
    }

    test('uyku, günlük, antrenman ve izinsiz ölçüler kalır; ayarlar ve ağrı işaretleri düşer', () async {
      final (cloud, t) = await _account();
      cloud.online = false;
      await t.sleep.addSleepEntry(_night(2));
      await t.journal.addOrUpdateEntry(_dream(2, 'bekleyen rüya'));
      await t.workout(0, pain: true);
      await t.profile.setMetrics(weightKg: 71.5, heightCm: 168);
      await t.logout();
      await others(cloud, t);

      final personal = file(t, PersonalPrefs.vaultFile);
      expect((personal['a'] as Map).keys, unorderedEquals(['at', 'unsent']));
      expect(personal.keys.where((k) => k != 'a'), unorderedEquals(['c', 'd', 'e']), reason: 'öbürlerinde sınır aynı');

      await t.login('a');
      expect(_days(t), [1, 2]);
      expect(t.journal.entries.map((e) => e.dream), contains('bekleyen rüya'));
      expect(t.progress.history, hasLength(1));
      expect((t.profile.weightKg, t.profile.heightCm), (71.5, 168));
      expect(t.progress.hasDiscomfort, isFalse);
      expect(cloud.data['a/sleep_entries']!.keys, contains('2026-12-02'));
      expect('${cloud.data['a/evenly']}', isNot(contains('71.5')), reason: 'izin yoksa ölçü hesaba gitmez');
      expect(file(t, PersonalPrefs.vaultFile).containsKey('a'), isFalse);
      expect(file(t, EvenlyCloudBackup.vaultFile).containsKey('a'), isFalse);
    });

    test('her şeyi hesapta olan en eski hesap eskisi gibi düşer', () async {
      final (cloud, t) = await _account();
      expect(await t.sync.backup.sync(), isTrue);
      await t.logout();
      await others(cloud, t);
      expect(file(t, PersonalPrefs.vaultFile).keys, unorderedEquals(['c', 'd', 'e']));
      expect(file(t, EvenlyCloudBackup.vaultFile).keys, unorderedEquals(['c', 'd', 'e']));
    });

    test('hesabını silen kişinin bekleyen kaydı da silinir; başkasınınki durur', () async {
      final (cloud, t) = await _account();
      cloud.online = false;
      await t.journal.addOrUpdateEntry(_dream(2, 'silinecek rüya'));
      await t.profile.setMetrics(weightKg: 71.5);
      await t.logout();
      await others(cloud, t);
      await t.login('b');
      await t.logout(deleted: true);
      expect(jsonEncode(t.files), contains('silinecek rüya'));
      await t.login('a');
      cloud.online = false;
      await t.journal.addOrUpdateEntry(_dream(3, 'silinecek rüya 2'));
      await t.logout(deleted: true);
      expect(jsonEncode(t.files), isNot(anyOf(contains('silinecek'), contains('71.5'))));
    });
  });

  group('kilo ve boy telefon yedeğine girmez', () {
    const old = {
      'evenly_body_weight_v1': 71.5,
      'evenly_body_weight_log_v1': '[{"at":"2026-12-01T08:00:00.000","kg":71.5}]',
      'evenly_body_metrics_v1': '{"height":168,"birthYear":1990,"sex":"female","target":65.0}',
      'evenly_body_profile_v1': '{"done":true,"minutes":20,"metricsConsent":true,"metricsConsentAt":"2026-12-02T10:00:00.000"}',
    };

    Future<String> prefs() async {
      final p = await SharedPreferences.getInstance();
      return jsonEncode({for (final k in p.getKeys()) k: p.get(k)});
    }

    void expectMetrics(BodyProfile b) {
      expect((b.weightKg, b.heightCm, b.birthYear, b.sex?.name, b.targetWeightKg), (71.5, 168, 1990, 'female', 65.0));
      expect(b.weightLog.single.kg, 71.5);
    }

    test('eski yerinden kayıpsız taşınır; hesapta saklama izni aynı kalır', () async {
      final files = <String, String>{};
      SharedPreferences.setMockInitialValues(Map.of(old));
      DeviceOnlyStore.resetForTest(memoryStore: files);
      final a = BodyProfile();
      await a.ready;
      expectMetrics(a);
      expect(a.metricsConsent, isTrue);
      expect(a.metricsConsentAt, DateTime(2026, 12, 2, 10));
      expect(await prefs(), isNot(anyOf(contains('71.5'), contains('168'), contains('birthYear'))));
      expect(files['${BodyProfile.metricsFile}.json'], contains('71.5'));
      final b = BodyProfile();
      await b.ready;
      expectMetrics(b);
      expect(b.toCloud()['metrics'], isNotNull, reason: 'açık rıza varsa hesap yedeği sürer');
    });

    test('yeni kilo ve boy ayarlara yazılmaz; silinince dosyadan da gider', () async {
      final files = <String, String>{};
      SharedPreferences.setMockInitialValues({});
      DeviceOnlyStore.resetForTest(memoryStore: files);
      final a = BodyProfile();
      await a.ready;
      await a.setMetrics(weightKg: 82.5, heightCm: 181, age: 30);
      await a.save();
      expect(await prefs(), isNot(anyOf(contains('82.5'), contains('181'))));
      final b = BodyProfile();
      await b.ready;
      expect((b.weightKg, b.heightCm), (82.5, 181));
      await b.clearAll();
      expect(files.containsKey('${BodyProfile.metricsFile}.json'), isFalse);
    });

    test('depo yazılamazsa ölçüler kaybolmaz; yazılabilince taşınır', () async {
      SharedPreferences.setMockInitialValues(Map.of(old));
      DeviceOnlyStore.resetForTest(); // testte klasör yok
      final a = BodyProfile();
      await a.ready;
      await a.setMetrics(heightCm: 170);
      DeviceOnlyStore.resetForTest(memoryStore: {});
      final b = BodyProfile();
      await b.ready;
      expect((b.weightKg, b.heightCm), (71.5, 170));
      expect(await prefs(), isNot(contains('71.5')));
    });
  });
}
