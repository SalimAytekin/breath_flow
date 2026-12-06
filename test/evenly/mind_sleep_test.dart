import 'dart:convert';

import 'package:breathe_flow/evenly/mind/sleep/dream_journal_store.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_logic.dart';
import 'package:breathe_flow/models/journal_entry.dart';
import 'package:breathe_flow/models/sleep_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

SleepEntry _night(DateTime day, int bedH, int bedM, int wakeH, int wakeM) => SleepEntry(
  date: day,
  bedTime: DateTime(day.year, day.month, day.day, bedH, bedM),
  wakeTime: DateTime(day.year, day.month, day.day, wakeH, wakeM),
);

void main() {
  group('Uyku istatistikleri', () {
    // 4 Aralık 2026 Cuma; hafta 30 Kasım Pazartesi başlar.
    final now = DateTime(2026, 12, 4, 9);
    final mon = DateTime(2026, 11, 30);

    test('hafta Pazartesi başlar, bugüne kadar sürer', () {
      final s = SleepStats(const [], now: now);
      expect(s.weekStart, mon);
      expect(s.week, hasLength(5));
      expect(s.weekNights, 0);
      expect(s.weekAverage, Duration.zero);
      expect(s.weekScore, 0);
      expect(s.latest, isNull);
    });

    test('ortalama, fark, puan, ay', () {
      final entries = [
        _night(mon, 23, 0, 7, 0), // 8 sa
        _night(mon.add(const Duration(days: 1)), 0, 0, 6, 0), // 6 sa
        _night(mon.subtract(const Duration(days: 10)), 22, 0, 9, 0), // 11 sa, geçen ay penceresinde
      ];
      final s = SleepStats(entries, now: now);
      expect(s.weekNights, 2);
      expect(s.weekAverage, const Duration(hours: 7));
      expect(s.weekBalance, const Duration(hours: -2));
      expect(s.weekScore, ((100 + 50) / 2).round());
      expect(s.monthNights, 3);
      expect(s.monthLongest!.actualSleep, const Duration(hours: 11));
      expect(s.monthShortest!.actualSleep, const Duration(hours: 6));
      expect(s.latest!.date, mon.add(const Duration(days: 1)));
      expect(s.sorted.first.date, mon.add(const Duration(days: 1)));
    });

    test('puan aralıkları SleepProvider ile aynı', () {
      int sc(int minutes) => SleepStats.scoreFor(Duration(minutes: minutes));
      expect(sc(0), 0);
      expect(sc(150), 10); // 2,5 sa
      expect(sc(360), 50); // 6 sa
      expect(sc(420), 85); // 7 sa: hedefe 1 sa
      expect(sc(480), 100); // 8 sa
      expect(sc(540), 85); // 9 sa
      expect(sc(600), 65); // 10 sa
      expect(sc(900), 20); // 15 sa
    });
  });

  group('Uyku girişi', () {
    final day = DateTime(2026, 12, 6);

    test('kalkış yatıştan önceyse ertesi gün', () {
      expect(SleepInput.span(day, const TimeOfDay(hour: 23, minute: 0), const TimeOfDay(hour: 7, minute: 0)), const Duration(hours: 8));
      expect(
        SleepInput.span(day, const TimeOfDay(hour: 1, minute: 15), const TimeOfDay(hour: 7, minute: 0)),
        const Duration(hours: 5, minutes: 45),
      );
    });

    test('en az 1 sa, en çok 16 sa', () {
      expect(SleepInput.validate(const Duration(minutes: 59)), 'ev.sleep.tooShort');
      expect(SleepInput.validate(const Duration(minutes: 60)), isNull);
      expect(SleepInput.validate(const Duration(hours: 16, minutes: 59)), isNull);
      expect(SleepInput.validate(const Duration(hours: 17)), 'ev.sleep.tooLong');
    });

    test('kayıt biçimi eskisiyle aynı: saatler seçilen güne yazılır', () {
      final e = SleepInput.entry(day, const TimeOfDay(hour: 23, minute: 30), const TimeOfDay(hour: 6, minute: 30));
      expect(e.bedTime, DateTime(2026, 12, 6, 23, 30));
      expect(e.wakeTime, DateTime(2026, 12, 6, 6, 30));
      expect(e.actualSleep, const Duration(hours: 7));
      expect(SleepEntry.fromJson(e.toJson()).actualSleep, e.actualSleep);
    });

    test('yorum: 7–9 sa sağlıklı', () {
      expect(SleepInput.verdictKey(const Duration(hours: 6, minutes: 59)), 'ev.sleep.verdictShort');
      expect(SleepInput.verdictKey(const Duration(hours: 7)), 'ev.sleep.verdictGood');
      expect(SleepInput.verdictKey(const Duration(hours: 9)), 'ev.sleep.verdictGood');
      expect(SleepInput.verdictKey(const Duration(hours: 9, minutes: 1)), 'ev.sleep.verdictLong');
    });
  });

  group('Rüya günlüğü', () {
    final now = DateTime(2026, 12, 6, 8);
    JournalEntry j(DateTime d) => JournalEntry(date: d, mood: 'good', note: 'n', dream: 'd');

    test('ruh hali kimlikleri eski ekranla aynı', () {
      expect(JournalMood.all.map((m) => m.id), ['great', 'good', 'neutral', 'tired', 'bad']);
      expect(JournalMood.of('unknown').id, 'neutral');
    });

    test('ücretsiz sürümde ayda 5 yeni kayıt; düzenleme ve premium serbest', () {
      final five = [for (var i = 1; i <= 5; i++) j(DateTime(2026, 12, i))];
      final four = five.take(4).toList();
      final lastMonth = [for (var i = 1; i <= 9; i++) j(DateTime(2026, 11, i))];
      expect(JournalLimit.blocks(premium: false, isNew: true, entries: four, now: now), isFalse);
      expect(JournalLimit.blocks(premium: false, isNew: true, entries: five, now: now), isTrue);
      expect(JournalLimit.blocks(premium: false, isNew: false, entries: five, now: now), isFalse);
      expect(JournalLimit.blocks(premium: true, isNew: true, entries: five, now: now), isFalse);
      expect(JournalLimit.blocks(premium: false, isNew: true, entries: lastMonth, now: now), isFalse);
    });

    test('depo: aynı gün tek kayıt, yeniden eskiye, hesaptan birleştirme', () {
      final store = DreamJournalStore.memory();
      store.upsert(DreamRecord(date: DateTime(2026, 12, 5, 7), mood: 'good', dream: 'a', note: '', timestamp: now));
      store.upsert(DreamRecord(date: DateTime(2026, 12, 6, 7), mood: 'bad', dream: 'b', note: '', timestamp: now));
      store.upsert(DreamRecord(date: DateTime(2026, 12, 5, 21), mood: 'great', dream: 'c', note: '', timestamp: now));
      expect(store.items.map((r) => r.dream), ['b', 'c']);
      expect(store.mergeFrom([j(DateTime(2026, 12, 5)), j(DateTime(2026, 12, 1))]), isTrue);
      expect(store.items.map((r) => r.date.day), [6, 5, 1]);
      expect(store.mergeFrom([j(DateTime(2026, 12, 1))]), isFalse);
      store.remove(DateTime(2026, 12, 6));
      expect(store.on(DateTime(2026, 12, 6)), isNull);
      expect(store.entries.first, isA<JournalEntry>());
    });

    test('saklama biçimi eskisiyle aynı (sleep_journal_entries)', () async {
      final old = jsonEncode([
        {'date': '2026-12-01T08:00:00.000', 'mood': 'tired', 'dream': 'rüya', 'note': 'not', 'timestamp': '2026-12-01T08:05:00.000'},
      ]);
      SharedPreferences.setMockInitialValues({DreamJournalStore.prefsKey: old});
      final store = DreamJournalStore();
      await store.load();
      expect(store.items.single.mood, 'tired');
      expect(store.items.single.timestamp, DateTime(2026, 12, 1, 8, 5));
      store.upsert(DreamRecord(date: DateTime(2026, 12, 2, 8), mood: 'good', dream: '', note: 'x', timestamp: DateTime(2026, 12, 2, 8)));
      await store.save();
      final prefs = await SharedPreferences.getInstance();
      final saved = jsonDecode(prefs.getString(DreamJournalStore.prefsKey)!) as List;
      expect(saved, hasLength(2));
      expect((saved.first as Map).keys.toSet(), {'date', 'mood', 'dream', 'note', 'timestamp'});
      expect(saved.last, jsonDecode(old).first);
    });

    test('bozuk veri boş liste olarak okunur', () {
      expect(DreamJournalStore.decode('{bozuk'), isEmpty);
      expect(DreamJournalStore.decode(null), isEmpty);
    });
  });
}
