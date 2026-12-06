import 'dart:math' as math;

import 'package:breathe_flow/features/coach/engine/pose_frame.dart';

/// Sentetik iskelet üreticileri. Gerçek insan verisi değildir: algoritmanın
/// matematiksel/mantıksal davranışını test etmek içindir.
const double aspect = 0.75;

double _r(double deg) => deg * math.pi / 180;

/// Önden duran kişi, baş [tiltDeg] kadar yana eğik (pozitif = sola).
/// [shoulderTiltDeg]: omuz hattı eğimi (pozitif = sol omuz aşağıda).
/// [turn]: burnun yatay kayması (kulak mesafesi oranı).
PoseFrame frontNeck(int t, {double tiltDeg = 0, double shoulderTiltDeg = 0, double turn = 0, double vis = 0.95, double noise = 0, math.Random? rnd}) {
  double n() => rnd == null ? 0 : (rnd.nextDouble() - 0.5) * 2 * noise;
  const cx = 0.375;
  const shY = 0.62;
  const halfSh = 0.13;
  // omuz hattı: sol omuz görüntüde sağda (x büyük)
  final st = _r(shoulderTiltDeg);
  final ls = Vec2(cx + halfSh * math.cos(st), shY + halfSh * math.sin(st));
  final rs = Vec2(cx - halfSh * math.cos(st), shY - halfSh * math.sin(st));
  // baş merkezi boyun üstünde
  const headC = Vec2(cx, 0.44);
  const halfEar = 0.055;
  final et = _r(tiltDeg + shoulderTiltDeg);
  // eğilme: baş merkezi de hafifçe yana kayar
  final hc = Vec2(headC.x + 0.12 * math.sin(_r(tiltDeg)), headC.y);
  final le = Vec2(hc.x + halfEar * math.cos(et) + n(), hc.y + halfEar * math.sin(et) + n());
  final re = Vec2(hc.x - halfEar * math.cos(et) + n(), hc.y - halfEar * math.sin(et) + n());
  final nose = Vec2(hc.x + turn * 2 * halfEar + n(), hc.y + 0.02);
  return PoseFrame.fromPoints(
    t,
    {
      Lm.nose: nose,
      Lm.leftEar: le,
      Lm.rightEar: re,
      Lm.leftShoulder: ls,
      Lm.rightShoulder: rs,
      Lm.leftHip: Vec2(cx + 0.09, 0.95),
      Lm.rightHip: Vec2(cx - 0.09, 0.95),
    },
    aspect: aspect,
    visibility: vis,
  );
}

/// Yandan (sol taraf kameraya dönük) duran/çömelen kişi.
/// [kneeInterior]: diz iç açısı (180 = düz). [extraTrunk]: gövdenin
/// tibiaya göre fazladan öne eğimi. [heelRise]: topuk yükselmesi (boy oranı).
PoseFrame sideBody(int t, {double kneeInterior = 178, double extraTrunk = 0, double heelRise = 0, double vis = 0.95, double hipInterior = 178, bool seatedHipModel = false}) {
  final flex = 180 - kneeInterior;
  // tibia öne eğilir, uyluk geriye; gövde tibiaya paralel (+ fazlası)
  final tibia = flex * 0.40;
  final thigh = flex - tibia; // dikeyden geriye
  final trunk = tibia + extraTrunk;
  const ankle = Vec2(0.40, 0.90);
  const shin = 0.23, femur = 0.23, torso = 0.30;
  final knee = Vec2(ankle.x + shin * math.sin(_r(tibia)), ankle.y - shin * math.cos(_r(tibia)) - heelRise);
  final hip = Vec2(knee.x - femur * math.sin(_r(thigh)), knee.y - femur * math.cos(_r(thigh)));
  final shoulder = Vec2(hip.x + torso * math.sin(_r(trunk)), hip.y - torso * math.cos(_r(trunk)));
  final heel = Vec2(ankle.x - 0.03, 0.93 - heelRise);
  const toe = Vec2(0.50, 0.93);
  Vec2 o(Vec2 p, double dx) => Vec2(p.x + dx, p.y);
  return PoseFrame.fromPoints(
    t,
    {
      Lm.nose: Vec2(shoulder.x + 0.05, shoulder.y - 0.10),
      Lm.leftEar: Vec2(shoulder.x, shoulder.y - 0.10),
      Lm.rightEar: o(Vec2(shoulder.x, shoulder.y - 0.10), 0.01),
      Lm.leftShoulder: shoulder,
      Lm.rightShoulder: o(shoulder, 0.02),
      Lm.leftHip: hip,
      Lm.rightHip: o(hip, 0.02),
      Lm.leftKnee: knee,
      Lm.rightKnee: o(knee, 0.02),
      Lm.leftAnkle: ankle,
      Lm.rightAnkle: o(ankle, 0.02),
      Lm.leftHeel: heel,
      Lm.rightHeel: o(heel, 0.02),
      Lm.leftFootIndex: toe,
      Lm.rightFootIndex: o(toe, 0.02),
    },
    aspect: aspect,
    visibility: vis,
    vis: {Lm.rightShoulder: vis * 0.6, Lm.rightHip: vis * 0.6, Lm.rightKnee: vis * 0.6, Lm.rightAnkle: vis * 0.6},
  );
}

/// Kare dizisi üretir: [fps] hızında, [values] üzerinde doğrusal geçişler.
/// keyframes: (süre ms, hedef değer)
List<(int, double)> timeline(double start, List<(int, double)> keyframes, {int fps = 15, int t0 = 0}) {
  final out = <(int, double)>[];
  var t = t0;
  var v = start;
  final step = 1000 ~/ fps;
  for (final (dur, target) in keyframes) {
    final n = math.max(1, dur ~/ step);
    final from = v;
    for (var i = 1; i <= n; i++) {
      t += step;
      v = from + (target - from) * i / n;
      out.add((t, v));
    }
  }
  return out;
}
