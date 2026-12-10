import 'package:breathe_flow/core/analytics/analytics_privacy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sağlık, ruh hali, uyku ve kişisel veriler atılır', () {
    final out = AnalyticsPrivacy.sanitize({
      'mood': 'sad',
      'has_note': 'true',
      'sleep_duration_hours': '6.5',
      'bedtime': '2026-12-06T23:00:00',
      'wake_time': '07:00',
      'userEmail': 'a@b.co',
      'user_id': 'abc',
      'camera_rom': '42',
      'free_text': 'ok',
      'id': 'box_breathing',
      'duration': '60',
      'screen_name': 'today',
      'product_id': 'premium_monthly',
      'ref': 'x@y.com',
      'long': 'x' * 60,
    });
    expect(out.keys.toSet(), {'id', 'duration', 'screen_name', 'product_id'});
  });

  test('mevcut olay parametreleri korunur', () {
    for (final k in ['type', 'placement', 'error_code', 'id', 'from', 'duration', 'plan', 'screen_name', 'product_id', 'is_update']) {
      expect(AnalyticsPrivacy.isBlockedKey(k), isFalse, reason: k);
    }
  });

  test('V2 sağlık taraması, rahatsızlık ve yük verisi atılır', () {
    for (final k in ['screening', 'screening_result', 'discomfort', 'pain_flag', 'load_kg', 'effort', 'excluded_exercises', 'exercise_prefs', 'clearance']) {
      expect(AnalyticsPrivacy.isBlockedKey(k), isTrue, reason: k);
    }
    expect(AnalyticsPrivacy.isBlockedKey('screen_name'), isFalse);
  });
}
