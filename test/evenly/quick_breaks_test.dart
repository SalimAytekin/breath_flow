import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/today/quick_breaks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuickBreaks', () {
    test('saate göre ilk öneri ve gerekçe', () {
      expect(QuickBreaks.pick(hour: 7).ids.first, 'morning_opener');
      expect(QuickBreaks.pick(hour: 13).ids.first, 'desk_break');
      expect(QuickBreaks.pick(hour: 19).ids.first, 'low_back_hips_break');
      expect(QuickBreaks.pick(hour: 23).ids.first, 'breath_break');
      expect(QuickBreaks.pick(hour: 2).reasonKey, 'ev.today.quickNight');
    });

    test('seans yapıldıysa esneme önce', () {
      final p = QuickBreaks.pick(hour: 13, trainedToday: true);
      expect(p.ids.take(2), ['hip_opener', 'evening_unwind']);
      expect(p.reasonKey, 'ev.today.quickAfter');
    });

    test('duruş hedefinde gündüz boyun-omuz önce, gece değil', () {
      expect(QuickBreaks.pick(hour: 13, posture: true).ids.first, 'neck_shoulder_break');
      expect(QuickBreaks.pick(hour: 23, posture: true).ids.first, 'breath_break');
    });

    test('dinlenme günü gerekçesi; tekrar yok, en fazla 5', () {
      for (var h = 0; h < 24; h++) {
        final p = QuickBreaks.pick(hour: h, posture: true, trainedToday: h.isEven, restDay: true);
        expect(p.ids.toSet(), hasLength(p.ids.length));
        expect(p.ids.length, lessThanOrEqualTo(QuickBreaks.max));
        expect(p.ids.every(QuickBreaks.all.contains), isTrue);
      }
      expect(QuickBreaks.pick(hour: 13, restDay: true).reasonKey, 'ev.today.quickRest');
    });
  });

  group('dört mola (K-53)', () {
    test('saat sırası aynı; yalnız dört mola, Kalça Açılımı ve Nefes Molası yok', () {
      expect(QuickBreaks.pickFour(hour: 7).ids, ['morning_opener', 'low_back_hips_break', 'desk_break']);
      expect(QuickBreaks.pickFour(hour: 13).ids, ['desk_break', 'low_back_hips_break']);
      expect(QuickBreaks.pickFour(hour: 19).ids, ['low_back_hips_break', 'evening_unwind']);
      expect(QuickBreaks.pickFour(hour: 23).ids, ['evening_unwind', 'low_back_hips_break']);
      for (var h = 0; h < 24; h++) {
        for (final trained in [true, false]) {
          for (final posture in [true, false]) {
            final ids = QuickBreaks.pickFour(hour: h, trainedToday: trained, posture: posture).ids;
            expect(ids, isNotEmpty);
            expect(ids.toSet(), hasLength(ids.length));
            expect(ids.every(QuickBreaks.four.contains), isTrue);
          }
        }
      }
    });

    test('masa başı molası yapıldıysa boyun ve omuz onun yerine gelmez; diğer molalar kalır (K-56)', () {
      for (var h = 0; h < 24; h++) {
        final before = QuickBreaks.pickFour(hour: h, posture: true).ids, after = QuickBreaks.pickFour(hour: h, posture: true, deskDone: true).ids;
        expect(before, isNot(contains('neck_shoulder_break')));
        expect(after, isNot(contains('desk_break')));
        expect(after, [for (final id in before) if (id != 'desk_break') id]);
        expect(after, isNotEmpty);
        // Eski listede de ikisi aynı anda önerilmez.
        for (final posture in [true, false]) {
          final all = QuickBreaks.pick(hour: h, posture: posture).ids;
          expect(all.where({'desk_break', 'neck_shoulder_break'}.contains).length, lessThanOrEqualTo(1));
        }
      }
    });

    test('antrenmandan sonra esneme önce: gündüz bel ve kalça, akşam gevşeme', () {
      expect(QuickBreaks.pickFour(hour: 9, trainedToday: true).ids.first, 'low_back_hips_break');
      expect(QuickBreaks.pickFour(hour: 19, trainedToday: true).ids.first, 'evening_unwind');
      expect(QuickBreaks.pickFour(hour: 19, trainedToday: true).reasonKey, 'ev.today.quickAfter');
    });
  });

  test('Mind: her saatte üç farklı ihtiyaç, gece uyku önce', () {
    for (var h = 0; h < 24; h++) {
      expect(MindCatalog.forHour(h).map((m) => m.id).toSet(), hasLength(3));
    }
    expect(MindCatalog.forHour(23).first.id, 'sleep');
    expect(MindCatalog.forHour(8).first.id, 'energy');
  });
}
