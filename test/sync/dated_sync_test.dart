import 'dart:convert';

import 'package:breathe_flow/core/sync/dated_merge.dart';
import 'package:breathe_flow/models/journal_entry.dart';
import 'package:breathe_flow/models/sleep_entry.dart';
import 'package:breathe_flow/providers/journal_provider.dart';
import 'package:breathe_flow/providers/sleep_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cloud_store.dart';

DateTime t(int minute) => DateTime(2026, 12, 6, 10, minute);

SleepEntry night(DateTime day, {int hours = 8, DateTime? updated}) => SleepEntry(
      date: day,
      bedTime: DateTime(day.year, day.month, day.day, 23),
      wakeTime: DateTime(day.year, day.month, day.day, 23).add(Duration(hours: hours)),
      updatedAt: updated,
    );

Map<String, dynamic> remoteSleep(SleepEntry e) => {...e.toJson(), 'deleted': false};

/// Başka bir cihazın Firestore'a yazdığı günlük belgesi.
Map<String, dynamic> remoteJournal(DateTime day, String dream, {DateTime? updated}) => {
      'date': Timestamp.fromDate(day),
      'mood': 'good',
      'note': '',
      'dream': dream,
      if (updated != null) 'updatedAt': updated.toIso8601String(),
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mergeDated', () {
    MergeResult<String> run({
      Map<String, (String, DateTime?)> local = const {},
      Map<String, DateTime?> deleted = const {},
      Map<String, SyncState<String>> remote = const {},
    }) {
      final times = {for (final e in local.entries) e.value.$1: e.value.$2};
      return mergeDated<String>(
        local: {for (final e in local.entries) e.key: e.value.$1},
        updatedOf: (v) => times[v],
        localDeleted: deleted,
        remote: remote,
      );
    }

    test('yalnız cihazda olan yüklenir, yalnız hesapta olan indirilir', () {
      final r = run(local: {'a': ('A', t(1))}, remote: {'b': SyncState.value('B', t(2))});
      expect(r.local, {'a': 'A', 'b': 'B'});
      expect(r.upload.keys, ['a']);
    });

    test('en yeni kazanır; eşitlikte cihaz kalır ve yeniden yazılmaz', () {
      final r = run(
        local: {'a': ('A1', t(1)), 'b': ('B2', t(5)), 'c': ('C', t(3))},
        remote: {'a': SyncState.value('A2', t(2)), 'b': SyncState.value('B1', t(4)), 'c': SyncState.value('C', t(3))},
      );
      expect(r.local, {'a': 'A2', 'b': 'B2', 'c': 'C'});
      expect(r.upload.keys, ['b']);
    });

    test('zamanı olmayan (eski sürüm) kayıt en eski sayılır', () {
      final r = run(local: {'a': ('yeni', t(1))}, remote: {'a': SyncState.value('eski', null)});
      expect(r.local['a'], 'yeni');
      expect(r.upload.keys, ['a']);
    });

    test('cihazda silinen kayıt hesaba silindi olarak yazılır, geri gelmez', () {
      final r = run(deleted: {'a': t(5)}, remote: {'a': SyncState.value('A', t(1))});
      expect(r.local, isEmpty);
      expect(r.upload['a']!.isDeleted, isTrue);
      expect(r.tombstones.keys, ['a']);
    });

    test('başka cihazda silinen kayıt bu cihazdan da gider', () {
      final r = run(local: {'a': ('A', t(1))}, remote: {'a': SyncState.deleted(t(5))});
      expect(r.local, isEmpty);
      expect(r.upload, isEmpty);
      expect(r.tombstones, isEmpty);
    });

    test('silindikten sonra başka cihazda yeniden yazılan kayıt geri gelir', () {
      final r = run(deleted: {'a': t(1)}, remote: {'a': SyncState.value('A yeni', t(5))});
      expect(r.local, {'a': 'A yeni'});
      expect(r.upload, isEmpty);
      expect(r.tombstones, isEmpty);
    });

    test('gün anahtarı eski belge kimliğiyle aynı', () {
      final d = DateTime(2026, 3, 7, 23, 30);
      expect(dayKey(d), d.toIso8601String().split('T')[0]);
    });
  });

  group('SleepProvider senkronu', () {
    final d1 = DateTime(2026, 12, 1);
    final d2 = DateTime(2026, 12, 2);

    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('girişte hesaptaki tüm kayıtlar gelir (30 gün sınırı yok), yerel yenisi yüklenir', () async {
      final cloud = FakeCloudStore();
      final old = DateTime(2025, 1, 10);
      cloud.data['u1/sleep_entries'] = {
        dayKey(old): remoteSleep(night(old)),
        dayKey(d1): remoteSleep(night(d1, hours: 6)),
      };
      SharedPreferences.setMockInitialValues({
        'sleep_entries': [jsonEncode(night(d2, updated: t(1)).toJson())],
      });
      final p = SleepProvider(cloud: cloud);
      await p.ready;
      await p.performFullSync();
      expect(p.sleepEntries.map((e) => e.date), [d2, d1, old]);
      expect(cloud.data['u1/sleep_entries']!.keys, containsAll([dayKey(d2)]));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('sleep_entries'), hasLength(3));
    });

    test('silme hesapta işaretlenir ve sonraki senkronda geri gelmez', () async {
      final cloud = FakeCloudStore();
      final p = SleepProvider(cloud: cloud);
      await p.ready;
      await p.addSleepEntry(night(d1));
      await pumpEventQueue();
      expect(cloud.data['u1/sleep_entries']![dayKey(d1)]!['deleted'], isFalse);
      expect(cloud.data['u1/sleep_entries']![dayKey(d1)]!['updatedAt'], isNotNull);
      await p.deleteSleepEntry(d1);
      await pumpEventQueue();
      final doc = cloud.data['u1/sleep_entries']![dayKey(d1)]!;
      expect(doc['deleted'], isTrue);
      expect(doc['bedTime'], isNotNull, reason: 'eski sürüm belgeyi okuyabilsin');
      await p.performFullSync();
      expect(p.sleepEntries, isEmpty);
    });

    test('çevrimdışı silme saklanır, bağlanınca hesaba yazılır', () async {
      final cloud = FakeCloudStore();
      cloud.data['u1/sleep_entries'] = {dayKey(d1): remoteSleep(night(d1, updated: t(1)))};
      final p = SleepProvider(cloud: cloud);
      await p.ready;
      await p.performFullSync();
      expect(p.sleepEntries, hasLength(1));
      cloud.online = false;
      await p.deleteSleepEntry(d1);
      await pumpEventQueue();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('sleep_deleted_v1'), contains(dayKey(d1)));
      cloud.online = true;
      await p.performFullSync();
      expect(p.sleepEntries, isEmpty);
      expect(cloud.data['u1/sleep_entries']![dayKey(d1)]!['deleted'], isTrue);
      expect(prefs.getString('sleep_deleted_v1'), isNull);
    });

    test('başka cihazdaki düzenleme ve silme gelir', () async {
      final cloud = FakeCloudStore();
      final p = SleepProvider(cloud: cloud);
      await p.ready;
      await p.addSleepEntry(night(d1, hours: 7));
      await p.addSleepEntry(night(d2, hours: 7));
      await pumpEventQueue();
      final later = DateTime.now().add(const Duration(minutes: 5));
      cloud.data['u1/sleep_entries']![dayKey(d1)] = remoteSleep(night(d1, hours: 9, updated: later));
      cloud.data['u1/sleep_entries']![dayKey(d2)] = {
        ...cloud.data['u1/sleep_entries']![dayKey(d2)]!,
        'deleted': true,
        'updatedAt': later.toIso8601String(),
      };
      await p.performFullSync();
      expect(p.sleepEntries.single.actualSleep, const Duration(hours: 9));
    });

    test('senkron sürerken eklenen kayıt kaybolmaz', () async {
      final cloud = FakeCloudStore();
      cloud.data['u1/sleep_entries'] = {dayKey(d1): remoteSleep(night(d1))};
      final p = SleepProvider(cloud: cloud);
      await p.ready;
      final syncing = p.performFullSync();
      await p.addSleepEntry(night(d2));
      await syncing;
      await p.performFullSync();
      expect(p.sleepEntries.map((e) => e.date), [d2, d1]);
      expect(cloud.data['u1/sleep_entries']!.keys, containsAll([dayKey(d1), dayKey(d2)]));
    });

    test('giriş yoksa hiçbir şey yazılmaz, veri cihazda kalır', () async {
      final cloud = FakeCloudStore()..uid = null;
      final p = SleepProvider(cloud: cloud);
      await p.ready;
      await p.addSleepEntry(night(d1));
      await p.performFullSync();
      expect(p.sleepEntries, hasLength(1));
      expect(cloud.writes, 0);
    });

    test('çıkışta kayıtlar ve silme işaretleri temizlenir', () async {
      final p = SleepProvider(cloud: FakeCloudStore()..online = false);
      await p.ready;
      await p.addSleepEntry(night(d1));
      await p.deleteSleepEntry(d1);
      await p.addSleepEntry(night(d2));
      await p.clearAllDataOnLogout();
      final prefs = await SharedPreferences.getInstance();
      expect(p.sleepEntries, isEmpty);
      expect(prefs.getStringList('sleep_entries'), isNull);
      expect(prefs.getString('sleep_deleted_v1'), isNull);
    });
  });

  group('JournalProvider senkronu', () {
    final d1 = DateTime(2026, 12, 1, 8);
    final d2 = DateTime(2026, 12, 2, 8);

    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('eski ekranın yerel kopyası bir kez taşınır, eski anahtar yedek kalır', () async {
      final legacy = jsonEncode([
        {'date': d1.toIso8601String(), 'mood': 'tired', 'dream': 'eski rüya', 'note': '', 'timestamp': d1.toIso8601String()},
        {'date': d2.toIso8601String(), 'mood': 'good', 'dream': 'kopya', 'note': '', 'timestamp': d2.toIso8601String()},
      ]);
      SharedPreferences.setMockInitialValues({
        JournalProvider.legacyKey: legacy,
        'journal_entries': [jsonEncode(JournalEntry(date: d2, mood: 'good', note: '', dream: 'sağlayıcıdaki').toJson())],
      });
      final p = JournalProvider(cloud: FakeCloudStore()..uid = null);
      await p.ready;
      expect(p.entries.map((e) => e.dream), ['sağlayıcıdaki', 'eski rüya']);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(JournalProvider.legacyKey), legacy);
      expect(prefs.getStringList('journal_entries'), hasLength(2));

      // ikinci açılışta tekrar taşınmaz (silinen kayıt geri gelmez)
      await p.deleteEntry(d1);
      final p2 = JournalProvider(cloud: FakeCloudStore()..uid = null);
      await p2.ready;
      expect(p2.entries.map((e) => e.dream), ['sağlayıcıdaki']);
    });

    test('silme ve başka cihazdaki kayıtlar senkronlanır', () async {
      final cloud = FakeCloudStore();
      final later = DateTime.now().add(const Duration(minutes: 5));
      cloud.data['u1/journal_entries'] = {dayKey(d2): remoteJournal(d2, 'diğer cihaz', updated: later)};
      final p = JournalProvider(cloud: cloud);
      await p.ready;
      await p.addOrUpdateEntry(JournalEntry(date: d1, mood: 'good', note: 'n', dream: 'burada'));
      await p.performFullSync();
      expect(p.entries.map((e) => e.dream), ['diğer cihaz', 'burada']);
      expect(cloud.data['u1/journal_entries']![dayKey(d1)]!['dream'], 'burada');

      await p.deleteEntry(d1);
      await pumpEventQueue();
      expect(cloud.data['u1/journal_entries']![dayKey(d1)]!['deleted'], isTrue);
      await p.performFullSync();
      expect(p.entries.map((e) => e.dream), ['diğer cihaz']);
    });

    test('çıkışta eski yerel kopya da temizlenir', () async {
      SharedPreferences.setMockInitialValues({JournalProvider.legacyKey: '[]'});
      final p = JournalProvider(cloud: FakeCloudStore()..uid = null);
      await p.ready;
      await p.clearAllDataOnLogout();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(JournalProvider.legacyKey), isNull);
    });
  });
}
