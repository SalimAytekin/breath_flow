import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'proto_harness.dart';
import 'variant_a_athletic.dart';
import 'variant_b_calm.dart';
import 'variant_c_health.dart';

/// A/B/C prototipleri: mevcut tasarımla aynı boyut, durum, içerik ve dil (TR).
/// Çalıştırma: flutter test test/design_prototypes
final variants = <String, (Widget Function(), Widget Function())>{
  'A': (() => const TodayA(), () => const BodyA()),
  'B': (() => const TodayB(), () => const BodyB()),
  'C': (() => const TodayC(), () => const BodyC()),
};

void main() {
  setUpAll(protoSetUpAll);

  for (final v in variants.entries) {
    for (final state in ProtoState.values) {
      testWidgets('${v.key} today ${state.file}', (t) async {
        await captureBoth(t, v.value.$1, state, '${v.key}_today_${state.file}');
        expect(t.takeException(), isNull);
      });
      testWidgets('${v.key} body ${state.file}', (t) async {
        await captureBoth(t, v.value.$2, state, '${v.key}_body_${state.file}');
        expect(t.takeException(), isNull);
      });
    }
  }
}
