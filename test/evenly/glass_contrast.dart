import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

double contrastOf(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

/// [root] içindeki her metnin hemen solundaki GERÇEK pikselle kontrastını ölçer.
/// Tahmini renk değil: zemin, cam dolgusu ve ışıklar çizilmiş hâliyle.
Future<List<(String, double)>> measureTextContrast(WidgetTester t, GlobalKey boundary, Finder root) async {
  final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final w = ro.size.width.round(), h = ro.size.height.round();
  final ByteData data =
      (await t.runAsync(() async => (await (await ro.toImage()).toByteData(format: ui.ImageByteFormat.rawRgba))!))!;
  final out = <(String, double)>[];
  for (final e in find.descendant(of: root, matching: find.bySubtype<RichText>()).evaluate()) {
    final p = e.renderObject! as RenderParagraph;
    final text = p.text.toPlainText();
    final boxes = p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length));
    if (boxes.isEmpty || text.runes.every((r) => r > 0xE000)) continue; // simgeler
    final at = p.localToGlobal(Offset(boxes.first.left - 3, (boxes.first.top + boxes.first.bottom) / 2));
    if (at.dx < 0 || at.dy < 0 || at.dx >= w || at.dy >= h) continue;
    Color? color;
    p.text.visitChildren((s) {
      color ??= s.style?.color;
      return color == null;
    });
    color ??= p.text.style?.color;
    if (color == null) continue;
    final i = (at.dy.floor() * w + at.dx.floor()) * 4;
    out.add((text, contrastOf(color!, Color.fromARGB(255, data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2)))));
  }
  return out;
}
