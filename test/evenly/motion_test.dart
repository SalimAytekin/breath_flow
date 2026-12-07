import 'package:breathe_flow/evenly/widgets/ev_celebration.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// J5: arayüz hareketleri; "animasyonları azalt" ayarına uyum.
Widget _host(Widget child, {bool still = false}) => Builder(
      key: ValueKey(still),
      builder: (context) => MediaQuery(
        data: MediaQueryData.fromView(View.of(context)).copyWith(disableAnimations: still),
        child: MaterialApp(home: Scaffold(body: Center(child: child))),
      ),
    );

double _opacityOf(WidgetTester t, Finder f) => t.widget<Opacity>(find.ancestor(of: f, matching: find.byType(Opacity)).first).opacity;

void main() {
  group('EvFadeIn', () {
    testWidgets('gecikmeyle sırayla gelir; zamanlayıcı bırakmaz', (t) async {
      await t.pumpWidget(_host(const EvFadeIn(delay: 300, child: Text('a'))));
      expect(_opacityOf(t, find.text('a')), 0);
      await t.pump(const Duration(milliseconds: 250));
      expect(_opacityOf(t, find.text('a')), 0); // hâlâ beklemede
      await t.pump(const Duration(milliseconds: 300));
      expect(_opacityOf(t, find.text('a')), greaterThan(0));
      await t.pumpAndSettle();
      expect(_opacityOf(t, find.text('a')), 1);
    });

    testWidgets('animasyonları azalt açıksa hemen görünür', (t) async {
      await t.pumpWidget(_host(const EvFadeIn(delay: 300, child: Text('a')), still: true));
      expect(_opacityOf(t, find.text('a')), 1);
    });

    testWidgets('sekmeye dönünce giriş yeniden oynar', (t) async {
      final replay = ValueNotifier(0);
      await t.pumpWidget(_host(EvEntranceScope(replay: replay, child: const EvFadeIn(child: Text('a')))));
      await t.pumpAndSettle();
      expect(_opacityOf(t, find.text('a')), 1);
      replay.value++;
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      expect(_opacityOf(t, find.text('a')), lessThan(0.5));
      await t.pumpAndSettle();
      expect(_opacityOf(t, find.text('a')), 1);
    });

    test('kademeli gecikme sınırlı; boşluklar sarılmaz', () {
      expect([for (var i = 0; i < 10; i++) EvFadeIn.stagger(i)], [0, 60, 120, 180, 240, 300, 360, 360, 360, 360]);
      final out = evStaggered(const [Text('a'), SizedBox(height: 8), SizedBox(height: 40, child: Text('b')), Text('c')]);
      expect(out.map((w) => w.runtimeType), [EvFadeIn, SizedBox, EvFadeIn, EvFadeIn]);
      expect((out[3] as EvFadeIn).delay, 120);
    });
  });

  group('basma geri bildirimi', () {
    testWidgets('kart basılınca küçülür, bırakınca döner; dokunma çalışır', (t) async {
      var taps = 0;
      await t.pumpWidget(_host(EvCard(onTap: () => taps++, child: const Text('kart'))));
      double scale() => t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
      expect(scale(), 1);
      final g = await t.startGesture(t.getCenter(find.text('kart')));
      await t.pump(const Duration(milliseconds: 150));
      expect(scale(), lessThan(1));
      await g.up();
      await t.pumpAndSettle();
      expect(scale(), 1);
      expect(taps, 1);
    });

    testWidgets('dokunulamayan kart ve azaltılmış hareket: ölçek yok', (t) async {
      await t.pumpWidget(_host(const EvCard(child: Text('kart'))));
      expect(find.byType(AnimatedScale), findsNothing);
      await t.pumpWidget(_host(EvCard(onTap: () {}, child: const Text('kart')), still: true));
      expect(find.byType(AnimatedScale), findsNothing);
    });
  });

  group('sayaç, geçiş ve kutlama', () {
    testWidgets('sayı sayarak hedefe ulaşır', (t) async {
      await t.pumpWidget(_host(const EvCountUp(42)));
      expect(find.text('0'), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.text('42'), findsOneWidget);
      await t.pumpWidget(_host(const EvCountUp(42), still: true));
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('sayfa geçişi: Android\'de kayarak belirir; azaltılmış harekette anında', (t) async {
      for (final still in [false, true]) {
        await t.pumpWidget(_host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const Text('yeni'))),
              child: const Text('aç'),
            ),
          ),
          still: still,
        ));
        await t.tap(find.text('aç'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        final fades = find.ancestor(of: find.text('yeni'), matching: find.byType(FadeTransition));
        if (still) {
          expect(fades, findsNothing);
        } else {
          expect(t.widget<FadeTransition>(fades.first).opacity.value, lessThan(1));
        }
        await t.pumpAndSettle();
        expect(find.text('yeni'), findsOneWidget);
      }
    });

    testWidgets('kutlama biter ve simge tam boyutta kalır', (t) async {
      await t.pumpWidget(_host(const EvCelebration(child: Icon(Icons.check))));
      await t.pump(const Duration(milliseconds: 30));
      expect(t.widget<Transform>(find.ancestor(of: find.byIcon(Icons.check), matching: find.byType(Transform)).first).transform.storage[0], lessThan(1));
      await t.pumpAndSettle();
      expect(t.widget<Transform>(find.ancestor(of: find.byIcon(Icons.check), matching: find.byType(Transform)).first).transform.storage[0], closeTo(1, 0.01));
      await t.pumpWidget(_host(const EvCelebration(child: Icon(Icons.star)), still: true));
      expect(t.widget<Transform>(find.ancestor(of: find.byIcon(Icons.star), matching: find.byType(Transform)).first).transform.storage[0], closeTo(1, 0.01));
    });
  });
}
