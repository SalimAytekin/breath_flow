// Hareket karesi: kişi kendi renklerinde, arka plan uygulamanın tonunda.
//
// iPhone'un çizim motorunda (Impeller) kişi simsiyah çıkıyordu; olağan test motoru bunu
// göstermez. O motorla denemek için: flutter test --enable-impeller test/evenly/player_frame_test.dart
import 'dart:ui' as ui;

import 'package:breathe_flow/features/body/ui/player_picture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> _paint(int w, int h, void Function(Canvas c) draw) {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec));
  return rec.endRecording().toImage(w, h);
}

void main() {
  testWidgets('maskenin içi fotoğraf olarak kalır, dışı tona boyanır', (t) async {
    await t.runAsync(() async {
      const w = 240, h = 180;
      const grey = Color(0xFF8C8C8C), skin = Color(0xFFD9A07A), tint = Color(0xFF47614F);
      const person = Rect.fromLTWH(80, 30, 80, 120);
      final photo = await _paint(w, h, (c) => c..drawColor(grey, BlendMode.src)..drawRect(person, Paint()..color = skin));
      // Maske dosyası: üst yarısı kişi (beyaz), alt yarısı gölge haritası (burada gölgesiz).
      final mask = await _paint(w ~/ 2, h, (c) {
        c.drawColor(Colors.black, BlendMode.src);
        final white = Paint()..color = Colors.white;
        c.drawRect(Rect.fromLTRB(person.left / 2, person.top / 2, person.right / 2, person.bottom / 2), white);
        c.drawRect(const Rect.fromLTWH(0, h / 2, w / 2, h / 2), white);
      });
      final frame = await composePlayerFrame(photo, mask, tint);
      final px = (await frame.toByteData())!;
      (int, int, int) at(double x, double y) {
        final i = ((y * frame.height).round() * frame.width + (x * frame.width).round()) * 4;
        return (px.getUint8(i), px.getUint8(i + 1), px.getUint8(i + 2));
      }

      final (r, g, b) = at(0.5, 0.5);
      expect(r, closeTo(0xD9, 12), reason: 'kişi kendi renginde değil: $r $g $b');
      expect(g, closeTo(0xA0, 12));
      expect(b, closeTo(0x7A, 12));
      final (br, bg, bb) = at(0.12, 0.5);
      expect(bg, greaterThan(br), reason: 'arka plan yeşil tona girmedi: $br $bg $bb');
    });
  });
}
