import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'focus_prototype.dart';
import 'proto_harness.dart';

/// Odak bölgesi taslağını çizer. `PROTO_WRITE=1 OUT=<klasör> FIG=<figür klasörü>`.
const _chestSpots = [Spot('Göğüs', 118, 1240, at: 1395), Spot('Omuz', -170, 1300, left: true, at: 1395), Spot('Karın', -20, 1040, left: true, at: 1110)];
const _hipSpots = [Spot('Kalça', 92, 800, at: 985), Spot('Sırt', -90, 1120, left: true, at: 1180), Spot('Bacak', -92, 640, left: true, at: 690)];

/// 10 set motorun bugünkü değeridir (yeni başlayan, 3 gün, 45 dakika, dambıl); 13 öneridir.
const _chestCard = ('Göğsüne haftada', 'Diğer kasların da çalışmaya devam eder.', 10, 13);

/// Kalça bugün de haftada 13 set alıyor: set değil, kalçaya özel hareket artar.
const _hipCard = ('Kalçana özel hareketler artar', 'Bacak günlerinde kalça köprüsü hep olur.', null, null);

Future<void> main() async {
  final fig = Platform.environment['FIG'];
  if (Platform.environment['OUT'] case final o?) outDir = Directory(o);
  setUpAll(protoSetUpAll);

  const front = [
    Spot('Omuz', -196, 1290, left: true, at: 1400),
    Spot('Göğüs', 88, 1232, at: 1400),
    Spot('Kol', 222, 1150, at: 1190),
    Spot('Karın', -42, 1010, left: true, at: 1150),
    Spot('Bacak', 112, 610, at: 760),
  ];
  const back = [
    Spot('Omuz', -186, 1285, left: true, at: 1400),
    Spot('Sırt', 78, 1190, at: 1400),
    Spot('Kol', 212, 1130, at: 1180),
    Spot('Kalça', -84, 800, left: true, at: 960),
    Spot('Bacak', 86, 480, at: 600),
  ];
  final shots = <String, (String, Widget Function(ui.Image))>{
    'odak_1': ('e0', (i) => FocusPrototype(figure: i, meter: 395, cz: 830, spots: front)),
    'odak_2': ('e25_gogus', (i) => FocusPrototype(figure: i, meter: 720, mid: 0.55, cz: 1165, selected: 'Göğüs', spots: _chestSpots, card: _chestCard)),
    'odak_3': ('k180_kalca', (i) => FocusPrototype(figure: i, meter: 640, mid: 0.55, cz: 940, selected: 'Kalça', spots: _hipSpots, card: _hipCard)),
    'odak_4': ('e25_gogus', (i) => FocusPlanPrototype(figure: i)),
    'odak_5': ('k180', (i) => FocusPrototype(figure: i, meter: 395, cz: 830, spots: back)),
  };
  final only = Platform.environment['ONLY']?.split(',');
  for (final MapEntry(key: name, value: (file, make)) in shots.entries) {
    if (only != null && !only.contains(name)) continue;
    testWidgets(name, (t) async {
      final img = await t.runAsync(() async {
        final c = await ui.instantiateImageCodec(await File('$fig/$file.png').readAsBytes());
        return (await c.getNextFrame()).image;
      });
      await pumpProto(t, make(img!), ProtoState.first);
      await t.pump(const Duration(seconds: 1));
      final e = t.takeException();
      if (e != null) stdout.writeln('TASMA $name: ${'$e'.split('\n').first}');
      await capture(t, name);
    }, skip: fig == null);
  }

  // Hareketli taslak: dokun, yaklaş, dön, yeniden dokun. Kareler `$OUT/film_000.png` …
  testWidgets(
    'film',
    (t) async {
      final figs = <String, ui.Image>{};
      await t.runAsync(() async {
        for (final f in Directory('$fig/film/fig').listSync().whereType<File>()) {
          final c = await ui.instantiateImageCodec(await f.readAsBytes());
          figs[f.uri.pathSegments.last.split('.').first] = (await c.getNextFrame()).image;
        }
      });
      final angles = [
        for (final k in figs.keys)
          if (k.endsWith('g')) int.parse(k.substring(0, 3)),
      ]..sort();
      String near(double a) => '${angles.reduce((x, y) => (x - a).abs() <= (y - a).abs() ? x : y)}'.padLeft(3, '0');
      double ramp(double s, double from, double to, [Curve c = Curves.easeInOutCubic]) => c.transform(((s - from) / (to - from)).clamp(0.0, 1.0));
      double mix(double a, double b, double k) => a + (b - a) * k;

      Widget frame(double s) {
        final in1 = ramp(s, 1.15, 2.15), out1 = ramp(s, 4.3, 5.3), turn = ramp(s, 4.7, 6.1), in2 = ramp(s, 7.35, 8.35);
        final z1 = in1 - out1, angle = 25 * in1 + 155 * turn;
        final hip = s >= 7.35, backSide = turn > 0.5;
        final a = near(angle);
        return FocusPrototype(
          figure: (s < 2.6 ? figs['${a}_'] : figs['${a}_g']) ?? figs['${a}_g']!,
          lit: s < 2.6 ? figs['${a}_g'] : (hip ? figs['180_k'] : null),
          glow: hip ? ramp(s, 7.45, 8.3) : ramp(s, 1.3, 2.1),
          meter: 395 * math.pow(720 / 395, z1) * math.pow(640 / 395, in2).toDouble(),
          cz: mix(830, 1165, z1) + 110 * in2,
          mid: 0.60 - 0.05 * z1 - 0.05 * in2,
          turnPress: ramp(s, 3.95, 4.15) - ramp(s, 4.3, 4.6),
          chosen: s >= 1.3,
          selected: hip ? 'Kalça' : (s >= 1.3 && !backSide ? 'Göğüs' : null),
          labels: switch (s) {
            < 1.7 => 1 - ramp(s, 1.1, 1.35, Curves.linear),
            < 5 => ramp(s, 2.05, 2.35, Curves.linear) - ramp(s, 4.2, 4.4, Curves.linear),
            < 7.6 => ramp(s, 6.0, 6.3, Curves.linear) - ramp(s, 7.3, 7.5, Curves.linear),
            _ => ramp(s, 8.25, 8.55, Curves.linear),
          },
          spots: switch (s) {
            < 1.7 => front,
            < 5 => _chestSpots,
            < 7.6 => back,
            _ => _hipSpots,
          },
          card: switch (s) {
            < 1.9 => null,
            < 5 => _chestCard,
            < 8 => null,
            _ => _hipCard,
          },
          cardIn: s < 5 ? ramp(s, 2.05, 2.5, Curves.easeOutCubic) - ramp(s, 4.2, 4.6) : ramp(s, 8.2, 8.65, Curves.easeOutCubic),
          tap: s < 2 ? (front[1], ramp(s, 0.9, 1.45, Curves.easeOut)) : (backSide ? (back[3], ramp(s, 7.1, 7.65, Curves.easeOut)) : null),
        );
      }

      final clock = ValueNotifier<double>(0);
      await pumpProto(t, ValueListenableBuilder(valueListenable: clock, builder: (_, s, __) => frame(s)), ProtoState.first);
      await t.pump(const Duration(seconds: 1));
      final from = int.parse(Platform.environment['FROM'] ?? '0'), to = int.parse(Platform.environment['TO'] ?? '300');
      for (var i = from; i < to; i++) {
        clock.value = i / 30;
        await t.pump(const Duration(milliseconds: 33));
        await capture(t, 'film_${'$i'.padLeft(3, '0')}');
      }
    },
    skip: fig == null || !(only?.contains('film') ?? false),
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
