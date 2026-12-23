import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'player_variants.dart';
import 'proto_harness.dart';

/// Oynatıcı önerileri: görüntü (`PROTO_WRITE=1 OUT=<klasör>`) ve yerleşim denetimi.
void main() {
  setUpAll(() async {
    await protoSetUpAll();
    WidgetsApp.debugAllowBannerOverride = false;
    final o = Platform.environment['OUT'];
    if (o != null) outDir = Directory(o);
  });

  for (final v in PlayerVariant.values) {
    for (final c in PlayerCase.values) {
      testWidgets('${v.name}_${c.name}', (t) async {
        await pumpProto(t, PlayerProposal(v, c, w: PlayerWords.all['tr']!), ProtoState.first);
        await capture(t, '${v.name}_${c.index + 1}_${c.name}');
        await t.pumpWidget(const SizedBox());
      });
    }
    testWidgets('${v.name}: küçük ekran örneği', (t) async {
      if (!protoWrite) return;
      for (final c in const [PlayerCase.squat, PlayerCase.rest]) {
        await pumpProto(
          t,
          MediaQuery(
            data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(1.3), padding: protoSafeArea, viewPadding: protoSafeArea),
            child: PlayerProposal(v, c, w: PlayerWords.all['tr']!),
          ),
          ProtoState.first,
          size: const Size(320, 640),
        );
        await capture(t, '${v.name}_kucuk_${c.name}');
        await t.pumpWidget(const SizedBox());
      }
    });

    testWidgets('${v.name}: taşma, kaydırma ve kırpma yok; düğmeler dokunulur', (t) async {
      var taps = <String>[];
      for (final size in const [Size(320, 640), Size(360, 640), Size(360, 800), Size(412, 915)]) {
        for (final lang in PlayerWords.all.keys) {
          for (final scale in const [1.0, 1.3, 1.5]) {
            for (final c in PlayerCase.values) {
              final why = '${v.name} ${c.name} $size $lang x$scale';
              final w = PlayerWords.all[lang]!;
              await t.binding.setSurfaceSize(size);
              await t.pumpWidget(
                MaterialApp(
                  key: UniqueKey(),
                  home: MediaQuery(
                    data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale), padding: protoSafeArea, viewPadding: protoSafeArea),
                    child: PlayerProposal(v, c, w: w, onTap: (s) => taps.add(s)),
                  ),
                ),
              );
              expect(t.takeException(), isNull, reason: why);
              expect(find.byType(Scrollable), findsNothing, reason: why);
              final p = PlayerProposal(v, c, w: w);
              // Kesik metin yok.
              for (final e in find.bySubtype<RichText>().evaluate()) {
                final r = e.renderObject! as dynamic;
                expect(r.didExceedMaxLines, isFalse, reason: '$why: ${(e.widget as RichText).text.toPlainText()}');
              }
              // Görsel 4:3 karesinin tamamı ekranda.
              final pic = find.byKey(const ValueKey('picture'));
              if (c != PlayerCase.breath) {
                final r = t.getRect(pic);
                expect((Offset.zero & size).contains(r.topLeft) && r.right <= size.width && r.bottom <= size.height, isTrue, reason: why);
                expect(t.widget<Image>(pic).fit, BoxFit.contain);
              }
              // Sayı 2 m için en az 90 dp satır yüksekliğinde (rakam ~75 dp, 12 mm).
              final number = find.text(p.number);
              final h = t.getRect(number).height;
              expect(h, greaterThan(86), reason: '$why: sayı $h');
              for (final (label, id) in [(p.skipLabel, 'skip'), if (p.rest) (w.plus, 'plus')]) {
                taps = [];
                expect(t.getSize(find.ancestor(of: find.text(label), matching: find.byType(TextButton))).height, greaterThanOrEqualTo(48), reason: why);
                await t.tap(find.text(label));
                expect(taps, [id], reason: why);
              }
              taps = [];
              if (v == PlayerVariant.c) {
                await t.tapAt(size.center(Offset.zero));
              } else {
                await t.tap(find.byIcon(Icons.pause_rounded));
              }
              expect(taps, ['pause'], reason: why);
            }
          }
        }
      }
      await t.pumpWidget(const SizedBox());
    });
  }
}
