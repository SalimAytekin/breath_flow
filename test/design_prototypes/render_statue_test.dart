import 'dart:io';

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'proto_harness.dart';
import 'statue_prototype.dart';

/// "Heykelin" önerisinin görüntüleri (`PROTO_WRITE=1 OUT=<klasör>`).
void main() {
  setUpAll(() async {
    await protoSetUpAll();
    final o = Platform.environment['OUT'];
    if (o != null) outDir = Directory(o);
  });

  const cases = <String, Widget>{
    'heykel_1_tas': StatueProgress(image: 'tas', title: 'Ham taş', line: 'İçinde sen varsın.', next: 'İlk vuruş: ilk antrenmanın', value: 0.02, turn: false),
    'heykel_2_erken': StatueProgress(image: 'erken', title: 'İlk hatlar', line: '9 antrenman · 3 hafta üst üste', done: 2, next: 'Belirginleşmeye 6 antrenman', value: 0.6),
    'heykel_3_orta': StatueProgress(image: 'orta', title: 'Belirginleşti', line: '38 antrenman · 3 ay', done: 2, next: 'Tamamlanmaya 27 antrenman', value: 0.58),
    'heykel_4_tam': StatueProgress(image: 'tam', title: 'Tamamlandı', line: '65 antrenman · 5 ay', done: 3, next: 'Sıradaki heykel: bronz', value: 1),
    'heykel_5_once': StatueReward(struck: false, hits: 0),
    'heykel_5_vurus': StatueReward(struck: false),
    'heykel_6_sonuc': StatueReward(struck: true),
    'heykel_7_bolgeler': StatueProgress(
      image: 'orta',
      overline: 'Neresi geride?',
      title: 'Bacakların taşta',
      line: 'Üst vücudun 2 kat fazla çalıştı.',
      labels: [
        ('Zihin', '14 nefes', Offset(0.520, 0.215), Offset(0.740, 0.115), false),
        ('Göğüs', 'haftada 10 set', Offset(0.470, 0.300), Offset(0.165, 0.225), false),
        ('Kol ve omuz', 'haftada 9 set', Offset(0.615, 0.330), Offset(0.840, 0.300), false),
        ('Karın', 'haftada 7 set', Offset(0.480, 0.430), Offset(0.155, 0.420), false),
        ('Bacak', 'haftada 4 set', Offset(0.560, 0.700), Offset(0.850, 0.610), true),
      ],
      done: 2,
      next: 'Bacağa 5 set: bugünkü antrenmanda',
      value: 0.44,
    ),
    'heykel_9_kadin': StatueProgress(image: 'kadin', title: 'Az kaldı', line: '47 antrenman · 4 ay', done: 1, next: 'Tamamlanmaya 18 antrenman', value: 0.72),
    'heykel_8_arka': StatueProgress(
      image: 'arka',
      overline: 'Heykelini çevir',
      title: 'Sırtın geliyor',
      line: 'Aynada göremediğin yer.',
      labels: [('Sırt', 'haftada 7 set', Offset(0.500, 0.330), Offset(0.800, 0.230), false)],
      done: 2,
      next: 'Tamamlanmaya 27 antrenman',
      value: 0.58,
    ),
  };

  for (final MapEntry(key: name, value: page) in cases.entries) {
    testWidgets(name, (t) async {
      if (!File('$statueDir/tas.jpg').existsSync()) return;
      final reward = page is StatueReward;
      await pumpProto(
        t,
        Scaffold(body: GlassAtmosphere(child: reward ? page : ListView(padding: EdgeInsets.zero, children: [page]))),
        ProtoState.first,
        size: Size(412, reward ? 860 : 690),
      );
      await settle(t);
      await capture(t, name);
    });
  }
}
