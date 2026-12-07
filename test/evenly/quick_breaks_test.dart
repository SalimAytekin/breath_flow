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

  test('Mind: her saatte üç farklı ihtiyaç, gece uyku önce', () {
    for (var h = 0; h < 24; h++) {
      expect(MindCatalog.forHour(h).map((m) => m.id).toSet(), hasLength(3));
    }
    expect(MindCatalog.forHour(23).first.id, 'sleep');
    expect(MindCatalog.forHour(8).first.id, 'energy');
  });
}
