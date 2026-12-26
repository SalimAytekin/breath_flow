// 26 Aralık 2026 egzersiz kütüphanesi kararları (docs/review/KARAR_KONTROLU.md):
// süreler, yer filtresi, kaldırılan ve birleşen hareketler, bağlantılar, kamera.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final content = () {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    return BodyContent.fromData(p.$1, p.$2);
  }();
  Exercise ex(String id) => content.exercise(id)!;

  group('süre', () {
    test('bir tekrarı üç saniyeye sığmayan hareketlerin süresi yazılı (telefon ölçümüne kadar geçici)', () {
      const seconds = {
        'ytw_raise': 9, // üç kaldırış
        'clock_reach': 9, // üç dokunuş
        'plank_to_push_up': 4,
        'floor_to_stand': 12,
        'step_back_burpee': 6,
        'burpee': 5,
      };
      seconds.forEach((id, s) => expect(ex(id).dosage.secondsPerRep, s, reason: id));
      expect(ex('ytw_raise').dosage.workSeconds, 54);
      expect(ex('clock_reach').dosage.workSeconds, 72);
    });

    test('kutu nefesi tam tura bölünür: 4 tur, 64 saniye', () {
      expect(ex('box_breathing').dosage.amount, 64);
      expect(ex('box_breathing').dosage.amount % 16, 0);
    });

    test('quad set her bacakta beş kez; toplam süre eskisi gibi', () {
      final d = ex('quad_set').dosage;
      expect((d.amount, d.perSide, d.workSeconds), (5, true, 60));
    });
  });

  group('yer filtresi', () {
    const noFloor = {MovementPreference.noFloor};
    test('eller yere inen burpee yer hareketidir; yere inmeyene ayakta seçenek gelir', () {
      const ctx = BuildContextData(preferences: noFloor, equipment: {Equipment.none});
      for (final id in ['step_back_burpee', 'burpee']) {
        expect(ex(id).position, Position.floor, reason: id);
        expect(SessionBuilder.conflicts(ex(id), ctx), isTrue, reason: id);
        final to = content.builder.resolve(ex(id), ctx);
        expect(to?.id, 'step_jack', reason: id);
      }
    });

    test('adımlarında ya da ipucunda "yere koy" diyen hareket ayakta kayıtlı değildir', () {
      final raw = (jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
      for (final e in raw.where((e) => e['position'] != 'floor')) {
        final t = (e['steps']['tr'] as List).join(' ').toLowerCase();
        expect(t.contains(RegExp(r'(ellerini|önkollarını|dizlerini)[^.]*\byere koy')), isFalse, reason: '${e['id']}: $t');
      }
    });
  });
}
