import 'dart:io';

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'proto_harness.dart';
import 'tree_prototype.dart';

/// "Ağacın" önerisinin görüntüleri (`PROTO_WRITE=1 OUT=<klasör>`).
void main() {
  setUpAll(() async {
    await protoSetUpAll();
    final o = Platform.environment['OUT'];
    if (o != null) outDir = Directory(o);
  });

  const dir = 'docs/design/agac';
  const weeks = [1, 2, 3, 3, 2, 3, 3, 0, 1, 3, 3, 3, 2, 3, 3, 3, 2];
  const young = [Offset(0.300, 0.300), Offset(0.735, 0.370)];
  final cases = <String, TreeProto>{
    'agac_1_ilk_gun': const TreeProto(
      image: '$dir/filiz.jpg',
      overline: 'Ağacın',
      title: 'Filiz',
      line: 'İlk antrenmanınla büyümeye başlar.',
      next: 'Fideye 1 antrenman',
      nextValue: 0.03,
    ),
    'agac_2_bir_ay': const TreeProto(
      image: '$dir/fidan.jpg',
      overline: 'Ağacın',
      title: 'Fidan',
      line: '9 antrenman · 3 hafta üst üste',
      done: 2,
      next: 'Genç ağaca 6 antrenman',
      nextValue: 0.6,
    ),
    'agac_3_genc': const TreeProto(
      image: '$dir/genc.jpg',
      overline: 'Ağacın',
      title: 'Genç ağaç',
      line: '41 antrenman · 8 hafta üst üste',
      fresh: young,
      done: 2,
      next: 'Ulu ağaca 19 antrenman',
      nextValue: 0.55,
    ),
    'agac_4_dallar': const TreeProto(
      image: '$dir/genc.jpg',
      overline: 'Her dal vücudunun bir bölgesi',
      title: 'Nefes dalın cılız',
      line: 'Bu ay 1 nefes seansı yaptın.',
      branches: [
        ('Sırt', 'haftada 9 set', Offset(0.300, 0.300), Offset(0.190, 0.150), false),
        ('Nefes', 'ayda 1 seans', Offset(0.519, 0.290), Offset(0.510, 0.105), true),
        ('Göğüs', 'haftada 10 set', Offset(0.770, 0.345), Offset(0.830, 0.185), false),
        ('Omuz ve kol', 'haftada 7 set', Offset(0.215, 0.560), Offset(0.180, 0.665), false),
        ('Karın', 'haftada 6 set', Offset(0.560, 0.450), Offset(0.700, 0.560), false),
        ('Bacak', 'haftada 12 set', Offset(0.500, 0.730), Offset(0.690, 0.740), false),
      ],
      done: 2,
      next: 'Ulu ağaca 19 antrenman',
      nextValue: 0.55,
    ),
    'agac_5_geri_sar': const TreeProto(
      image: '$dir/gecmis.jpg',
      overline: '10 hafta önce',
      title: 'Fidan',
      line: 'Parmağını kaydır, ağacın o güne döner.',
      week: '12 – 18 Ekim',
      weekFacts: '3 antrenman · 74 dk',
      weeks: weeks,
      at: 0.38,
    ),
    'agac_6_ulu': const TreeProto(
      image: '$dir/ulu.jpg',
      overline: 'Ağacın',
      title: 'Ulu ağaç',
      line: '96 antrenman · 7 ay',
      done: 3,
      next: 'Bu haftanın hedefi tamam',
      nextValue: 1,
    ),
  };

  for (final MapEntry(key: name, value: p) in cases.entries) {
    testWidgets(name, (t) async {
      if (!File(p.image).existsSync()) return;
      const size = Size(412, 690);
      await pumpProto(t, Scaffold(body: GlassAtmosphere(child: ListView(padding: EdgeInsets.zero, children: [TreeSection(p, top: 44)]))), ProtoState.first, size: size);
      await settle(t);
      await capture(t, name);
    });
  }
}
