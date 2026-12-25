// Bildirim takvimi: her gün en çok bir tane, yapılan günde hiç, uzun arada seyrek.
import 'package:breathe_flow/features/body/application/journey_reminder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 7 Aralık 2026 Pazartesi; plan Pzt, Çar, Cum.
  DateTime d(int day, [int h = 0, int m = 0]) => DateTime(2026, 12, day, h, m);
  const on = JourneyReminderPrefs(on: true);
  List<Reminder> plan(
    DateTime now, {
    JourneyReminderPrefs prefs = on,
    List<int> days = const [1, 3, 5],
    int? goal,
    List<(DateTime, int)> workouts = const [],
    List<DateTime> breaths = const [],
  }) => ReminderPlanner.plan(now: now, prefs: prefs, trainingDays: days, goal: goal ?? days.length, workouts: workouts, breaths: breaths);
  Reminder? onDay(List<Reminder> l, int day) => l.where((r) => r.at == DateTime(2026, 12, day, r.at.hour, r.at.minute)).firstOrNull;
  bool mind(Reminder? r) => const [ReminderKind.breath, ReminderKind.pause, ReminderKind.sleep].contains(r?.kind);

  test('ilk günler her gün, günde bir: antrenman günü antrenman, öbür günler zihin', () {
    final l = plan(d(7, 10), workouts: [(d(4, 18), 1700)]);
    expect(onDay(l, 7)!.kind, ReminderKind.train);
    expect(onDay(l, 7)!.at, d(7, 19));
    expect(onDay(l, 8)!.kind, ReminderKind.missed, reason: 'Pazartesi yapılmazsa Salı bir kez söylenir');
    expect(onDay(l, 9)!.kind, ReminderKind.train);
    expect(mind(onDay(l, 10)), isTrue, reason: 'kaçırma ikinci kez söylenmez');
    expect(onDay(l, 11)!.kind, ReminderKind.train);
    for (final r in l) {
      expect(l.where((o) => o.at.year == r.at.year && o.at.month == r.at.month && o.at.day == r.at.day), hasLength(1));
    }
  });

  test('o gün antrenman yapıldıysa o gün bildirim yok', () {
    expect(onDay(plan(d(7, 12), workouts: [(d(7, 11), 1700)]), 7), isNull);
    expect(onDay(plan(d(7, 12), breaths: [d(7, 11)]), 7)!.kind, ReminderKind.train, reason: 'nefes antrenmanın yerine geçmez');
    expect(onDay(plan(d(8, 12), workouts: [(d(7, 11), 1700)], breaths: [d(8, 11)]), 8), isNull);
    expect(onDay(plan(d(8, 12), workouts: [(d(7, 11), 1700)]), 8), isNotNull);
  });

  test('saati geçmiş bildirim kurulmaz', () {
    expect(onDay(plan(d(7, 19)), 7), isNull);
    expect(onDay(plan(d(7, 18, 59)), 7), isNotNull);
  });

  test('programa bugün başlayana "dünkü antrenman duruyor" denmez', () {
    expect(mind(onDay(plan(d(8, 10)), 8)), isTrue);
    expect(onDay(plan(d(8, 10), workouts: [(d(2, 18), 1700)]), 8)!.kind, ReminderKind.missed);
    // Hafta sonu kaçan antrenman yeni haftaya taşınmaz.
    expect(onDay(plan(d(7, 10), days: const [3, 7], workouts: [(d(2, 18), 1700)]), 7)!.kind, isNot(ReminderKind.missed));
  });

  test('haftanın son antrenmanı, dolan hafta ve pazar özeti', () {
    final two = [(d(7, 18), 1700), (d(9, 18), 1720)];
    final l = plan(d(10, 10), workouts: two);
    expect(onDay(l, 11)!.kind, ReminderKind.lastOne);
    expect(onDay(l, 11)!.weekDone, 2);
    expect(onDay(l, 13)!.kind, ReminderKind.week);
    expect((onDay(l, 13)!.weekDone, onDay(l, 13)!.weekMinutes), (2, 57));
    final full = plan(d(10, 10), workouts: [...two, (d(10, 9), 1700)]);
    expect(mind(onDay(full, 11)), isTrue, reason: 'hedef doldu, antrenman istenmez');
    expect(onDay(plan(d(13, 10)), 13)!.kind, isNot(ReminderKind.week), reason: 'antrenmansız haftanın özeti olmaz');
  });

  test('yalnız antrenman günleri seçilirse dinlenme günlerinde ses yok', () {
    final l = plan(d(7, 10), prefs: on.copyWith(daily: false), workouts: [(d(4, 18), 1700)]);
    expect(l.where((r) => r.at.isBefore(d(13))).map((r) => r.at.day), [7, 9, 11]);
    expect(l.map((r) => r.kind).toSet(), {ReminderKind.train, ReminderKind.back});
  });

  test('uygulama açılmazsa haftada en çok iki, sonra sessizlik', () {
    for (final days in const [[1, 3, 5], [6], [2, 4], [1, 2, 3, 4, 5, 6, 7]]) {
      for (var start = 7; start < 14; start++) {
        final now = d(start, 10), l = plan(now, days: days);
        final late = l.where((r) => r.at.difference(now).inDays >= ReminderPlanner.everyDayFor + 1).toList();
        for (final r in late) {
          final week = late.where((o) => !o.at.isBefore(r.at) && o.at.difference(r.at).inDays < 7);
          expect(week.length, lessThanOrEqualTo(3), reason: '$days $start');
        }
        expect(late, hasLength(8));
        expect(l.last.at.difference(now).inDays, lessThanOrEqualTo(ReminderPlanner.silentAfter));
        expect([for (final r in l) r.at], [...l.map((r) => r.at)]..sort());
        // Bildirim kimlikleri ve iOS'un 64 bekleyen bildirim sınırı.
        expect(l.length, lessThanOrEqualTo(24));
      }
    }
  });

  test('gündüz saatinde uyku önerilmez, akşam önerilir', () {
    Set<ReminderKind> kinds(int hour) => {
      for (var day = 7; day < 28; day++) ...plan(d(day, 0, 1), prefs: on.copyWith(hour: hour)).map((r) => r.kind),
    };
    expect(kinds(9), isNot(contains(ReminderKind.sleep)));
    expect(kinds(20), contains(ReminderKind.sleep));
  });

  test('üst üste iki gün aynı cümle gelmez', () {
    for (var day = 1; day < 28; day++) {
      final l = plan(d(day, 10), days: const [1, 4], workouts: [(d(1, 9), 1700)]);
      for (var i = 1; i < l.length; i++) {
        expect((l[i].kind, l[i].variant), isNot((l[i - 1].kind, l[i - 1].variant)), reason: '$day: ${l[i - 1]} → ${l[i]}');
      }
    }
  });

  test('ayar: varsayılan her gün 19.00; bozuk kayıt sınırlanır', () {
    const p = JourneyReminderPrefs(on: true, daily: false, hour: 7, minute: 15);
    final back = JourneyReminderPrefs.fromJson(p.toJson());
    expect((back.on, back.daily, back.hour, back.minute), (true, false, 7, 15));
    final old = JourneyReminderPrefs.fromJson(const {'on': true, 'weekday': 3, 'weekdays': [1, 3], 'hour': 30});
    expect((old.on, old.daily, old.hour), (true, true, 23));
    expect((const JourneyReminderPrefs().hour, const JourneyReminderPrefs().on), (19, false));
  });
}
