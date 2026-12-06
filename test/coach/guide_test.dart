import 'package:flutter_test/flutter_test.dart';
import 'package:breathe_flow/features/coach/application/coach_guide.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';

import 'synthetic_pose.dart';

// Adım adım yönlendirme: kullanıcıya her an tek, net bir yönerge verilir.
void main() {
  final spec = CoachSpecs.neckSideBend;
  late MovementAnalyzer a;
  late AnalyzerOutput out;
  var t = 0;

  void feed(double tiltDeg, int durMs) {
    final end = t + durMs;
    for (; t < end; t += 66) {
      out = a.process(frontNeck(t, tiltDeg: tiltDeg));
    }
  }

  GuideStep? g({bool mirrored = true}) => guideFor(out, spec, mirrored: mirrored);

  setUp(() {
    a = MovementAnalyzer(spec);
    t = 0;
    feed(0, 2500); // kalibrasyon
  });

  test('kalibrasyondan önce yönerge yok', () {
    final b = MovementAnalyzer(spec);
    final o = b.process(frontNeck(0));
    expect(guideFor(o, spec, mirrored: true), isNull);
  });

  test('önce sağ, tut geri sayımı, ortaya dön, sonra sol', () {
    expect(out.state, CoachState.active);
    expect(g()!.key, 'guide.tilt.right');
    expect(g()!.arrow, 1, reason: 'ön kamera aynasında kullanıcının sağı ekranın sağında');
    expect(g(mirrored: false)!.arrow, -1);

    feed(-8, 400); // sağa doğru yarım yol
    expect(g()!.key, 'guide.tilt.right');
    expect(g()!.progress, inInclusiveRange(0.3, 0.8));

    feed(-22, 600); // eşiği geçti → tut
    expect(g()!.key, 'guide.hold');
    expect(g()!.countdown, inInclusiveRange(1, 2));

    feed(-22, 1800); // tutma bitti → ortaya dön
    expect(g()!.key, 'guide.center');

    feed(0, 800); // ortada → sıra sol tarafta
    expect(g()!.key, 'guide.tilt.left');
    expect(g()!.arrow, -1);

    feed(22, 2600);
    expect(g()!.key, 'guide.centerDone');
    feed(0, 800);
    expect(out.reps, 1);
    expect(g()!.key, 'guide.tilt.right', reason: 'yeni tekrar yine sağdan başlar');
  });

  test('aynı tarafa tekrar gidilirse diğer taraf istenir', () {
    feed(-22, 2600);
    feed(0, 800);
    feed(-22, 600);
    expect(g()!.key, 'guide.other.left');
  });
}
