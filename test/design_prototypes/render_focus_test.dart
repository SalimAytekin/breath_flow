import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'focus_prototype.dart';
import 'proto_harness.dart';

/// Odak bölgesi taslağını çizer. `PROTO_WRITE=1 OUT=<klasör> FIG=<figür klasörü>`.
///
/// Figür dosyaları `<açı>_<seçili bölgeler>.png`: g göğüs, o omuz, s sırt; açı büyüdükçe figür ekranda sağa döner.
const _front = [
  Spot('Omuz', -225, 1350, left: true, at: 1395),
  Spot('Göğüs', 82, 1300, at: 1395),
  Spot('Kol', 262, 1180, at: 1160),
  Spot('Karın', -35, 1085, left: true, at: 1130),
  Spot('Bacak', 112, 620, at: 700),
];
const _back = [
  Spot('Omuz', -208, 1342, left: true, at: 1395),
  Spot('Sırt', 76, 1200, at: 1395),
  Spot('Kol', 246, 1150, at: 1150),
  Spot('Kalça', -100, 838, left: true, at: 930),
  Spot('Bacak', 122, 420, at: 560),
];
const _near = [Spot('Omuz', -190, 1345, left: true, at: 1405), Spot('Göğüs', 118, 1295, at: 1405), Spot('Karın', 40, 1085, at: 1120)];
const _nearBack = [Spot('Omuz', -208, 1342, left: true, at: 1405), Spot('Sırt', 76, 1200, at: 1405), Spot('Kalça', -100, 838, left: true, at: 930)];

/// 10 set motorun bugünkü değeridir (yeni başlayan, 3 gün, 45 dakika, dambıl); 13 öneridir.
const _chestCard = ('Göğsüne haftada', 'Diğer kasların da çalışmaya devam eder.', 10, 13);
const _twoCard = ('Göğsüne ve omzuna öncelik', 'Antrenmanın uzamaz, diğer kasların da çalışır.', null, null);
const _threeCard = ('Göğsüne, omzuna ve sırtına öncelik', 'Antrenmanın uzamaz, diğer kasların da çalışır.', null, null);

Future<void> main() async {
  final fig = Platform.environment['FIG'];
  if (Platform.environment['OUT'] case final o?) outDir = Directory(o);
  setUpAll(protoSetUpAll);

  final shots = <String, (String, Widget Function(ui.Image))>{
    'odak_1': ('000_', (i) => FocusPrototype(figure: i, meter: 385, cz: 880, mid: 0.62, spots: _front, hint: 1)),
    'odak_2': ('020_g', (i) => FocusPrototype(figure: i, meter: 660, mid: 0.58, cx: 20, cz: 1165, selected: const {'Göğüs'}, spots: _near, card: _chestCard)),
    'odak_3': (
      '180_gos',
      (i) => FocusPrototype(figure: i, meter: 540, mid: 0.60, cz: 1100, selected: const {'Göğüs', 'Omuz', 'Sırt'}, spots: _nearBack, card: _threeCard),
    ),
    'odak_4': ('020_g', (i) => FocusPlanPrototype(figure: i)),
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

  // Hareketli taslak: kaydır, dön, dokun, yaklaş. Kareler `$OUT/film_000.png` …
  testWidgets(
    'film',
    (t) async {
      final figs = <String, ui.Image>{};
      await t.runAsync(() async {
        for (final f in Directory(fig!).listSync().whereType<File>()) {
          final c = await ui.instantiateImageCodec(await f.readAsBytes());
          figs[f.uri.pathSegments.last.split('.').first] = (await c.getNextFrame()).image;
        }
      });
      final angles = [
        for (final k in figs.keys)
          if (k.endsWith('_')) int.parse(k.substring(0, 3)),
      ];
      double gap(num x, double a) => ((x - a + 540) % 360 - 180).abs();
      String near(double a) => '${angles.reduce((x, y) => gap(x, a) <= gap(y, a) ? x : y)}'.padLeft(3, '0');
      double ramp(double s, double from, double to, [Curve c = Curves.easeInOutCubic]) => c.transform(((s - from) / (to - from)).clamp(0.0, 1.0));
      double mix(double a, double b, double k) => a + (b - a) * k;
      double line(double s, double from, double to) => ramp(s, from, to, Curves.linear);

      /// Parmak [from]–[to] arasında ekranda soldan sağa kayar.
      (Offset, double)? drag(double s, double from, double to) =>
          s < from - 0.25 || s > to + 0.1
              ? null
              : (Offset(mix(0.24, 0.80, ramp(s, from, to, Curves.easeInOut)), 0.66), line(s, from - 0.25, from) - line(s, to - 0.12, to + 0.1));

      Widget frame(double s) {
        final angle =
            180 * ramp(s, 1.0, 2.5, Curves.easeOutCubic) + 200 * ramp(s, 3.7, 5.3, Curves.easeOutCubic) + 160 * ramp(s, 10.6, 12.1, Curves.easeOutCubic);
        final z1 = ramp(s, 6.2, 7.2) - ramp(s, 9.6, 10.5), z2 = ramp(s, 13.1, 14.1);
        final a = near(angle);
        final (from, to, glow) = switch (s) {
          < 6.2 => ('', '', 0.0),
          < 8.6 => ('', 'g', ramp(s, 6.25, 6.95)),
          < 13.1 => ('g', 'go', ramp(s, 8.65, 9.3)),
          _ => ('go', 'gos', ramp(s, 13.15, 13.85)),
        };
        return FocusPrototype(
          figure: figs['${a}_$from'] ?? figs['${a}_$to']!,
          lit: figs['${a}_$to'],
          glow: glow,
          meter: 385 * math.pow(660 / 385, z1) * math.pow(540 / 385, z2).toDouble(),
          cx: 20 * z1,
          cz: mix(880, 1165, z1) + 220 * z2,
          mid: 0.62 - 0.04 * z1 - 0.02 * z2,
          hint: 1 - line(s, 0.9, 1.3),
          finger: drag(s, 1.0, 1.9) ?? drag(s, 3.7, 4.7) ?? drag(s, 10.6, 11.5),
          selected: {if (s >= 6.2) 'Göğüs', if (s >= 8.6) 'Omuz', if (s >= 13.1) 'Sırt'},
          labels: switch (s) {
            < 3 => 1 - line(s, 0.95, 1.15) + line(s, 2.4, 2.7),
            < 5.4 => 1 - line(s, 3.6, 3.8),
            < 10.4 => line(s, 7.05, 7.35) - line(s, 9.5, 9.7),
            < 13.2 => line(s, 12.0, 12.3) - line(s, 13.0, 13.2),
            _ => line(s, 14.0, 14.3),
          },
          spots: switch (s) {
            < 1.8 => _front,
            < 5 => _back,
            < 11 => _near,
            < 13.25 => _back,
            _ => _nearBack,
          },
          card: switch (s) {
            < 6.9 => null,
            < 8.6 => _chestCard,
            < 10.6 => _twoCard,
            < 13.8 => null,
            _ => _threeCard,
          },
          cardIn: s < 11 ? ramp(s, 7.05, 7.5, Curves.easeOutCubic) - ramp(s, 9.5, 9.95) : ramp(s, 14.0, 14.45, Curves.easeOutCubic),
          tap: switch (s) {
            < 7.5 => (_near[1], ramp(s, 6.0, 6.6, Curves.easeOut)),
            < 10 => (_near[0], ramp(s, 8.4, 9.0, Curves.easeOut)),
            _ => (_back[1], ramp(s, 12.9, 13.5, Curves.easeOut)),
          },
        );
      }

      final clock = ValueNotifier<double>(0);
      await pumpProto(t, ValueListenableBuilder(valueListenable: clock, builder: (_, s, __) => frame(s)), ProtoState.first);
      await t.pump(const Duration(seconds: 1));
      final from = int.parse(Platform.environment['FROM'] ?? '0'), to = int.parse(Platform.environment['TO'] ?? '480');
      final step = int.parse(Platform.environment['STEP'] ?? '1');
      for (var i = from; i < to; i += step) {
        clock.value = i / 30;
        await t.pump(const Duration(milliseconds: 33));
        await capture(t, 'film_${'$i'.padLeft(3, '0')}');
      }
    },
    skip: fig == null || !(only?.contains('film') ?? false),
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
