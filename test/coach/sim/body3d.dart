import 'dart:math' as math;

import 'package:breathe_flow/features/coach/engine/pose_frame.dart';

/// Üç boyutlu iskelet ve kamera: hareketler gerçek uzuv oranlarıyla kurulur,
/// perspektifle 2B'ye düşürülür ve motora ML Kit karesi gibi verilir.
///
/// Gerçek insan verisi DEĞİLDİR. Amacı, 2B izdüşümde bozulan ölçümleri (kısalan
/// uzuv, kadraj dışı kalan kol, öbür taraf, telefonun yüksekliği) yakalamaktır.
///
/// Açılar derece, kişi çerçevesinde: x öne, y sola, z yukarı. Uzuv açısı 0 =
/// aşağı sarkar, +90 = öne, 180 = yukarı; `a` ekli olanlar yana açılmadır.
/// Gövde (`t`) 0 = dik, +90 = yüzükoyun yatay, -90 = sırtüstü.
typedef P = Map<String, double>;

const _both = {'th', 'sn', 'ua', 'fa', 'tha', 'sna', 'uaa', 'faa', 'heel', 'shr'};

/// `th: 40` iki uyluğu, `lth: 40` yalnız solu ayarlar.
P pose(P p, [P? over]) {
  final out = <String, double>{};
  for (final src in [p, if (over != null) over]) {
    src.forEach((k, v) {
      if (_both.contains(k)) {
        out['l$k'] = v;
        out['r$k'] = v;
      } else {
        out[k] = v;
      }
    });
  }
  return out;
}

P lerp(P from, P to, double k) {
  final a = pose(from), b = pose(to);
  return {for (final key in {...a.keys, ...b.keys}) key: (a[key] ?? 0) + ((b[key] ?? 0) - (a[key] ?? 0)) * k};
}

/// Sağ-sol ayna.
P mirror(P p) {
  final out = <String, double>{};
  pose(p).forEach((k, v) {
    if (const {'ts', 'tw', 'atw', 'hy', 'hti', 'dy'}.contains(k)) {
      out[k] = -v;
    } else if (k.startsWith('l') && p.keys.isNotEmpty && _both.contains(k.substring(1))) {
      out['r${k.substring(1)}'] = v;
    } else if (k.startsWith('r') && _both.contains(k.substring(1))) {
      out['l${k.substring(1)}'] = v;
    } else {
      out[k] = v;
    }
  });
  return out;
}

class V3 {
  final double x, y, z;
  const V3(this.x, this.y, this.z);
  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double k) => V3(x * k, y * k, z * k);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get len => math.sqrt(dot(this));
  V3 get unit => this * (1 / math.max(len, 1e-9));
}

double _d(double deg) => deg * math.pi / 180;

/// Vücut ölçüleri (metre).
class Build {
  final double trunk, thigh, shin, upper, fore, shoulders, hips;
  const Build({this.trunk = .50, this.thigh = .43, this.shin = .42, this.upper = .29, this.fore = .26, this.shoulders = .36, this.hips = .20});
}

/// Hangi nokta yerinde durur.
enum Pin { ground, leftAnkle, rightAnkle, knees, hips }

Pin mirrorPin(Pin p) => switch (p) { Pin.leftAnkle => Pin.rightAnkle, Pin.rightAnkle => Pin.leftAnkle, _ => p };

Map<Lm, V3> joints(P given, {Build b = const Build(), Pin pin = Pin.ground, P? home}) {
  final p = pose(given);
  double g(String k) => p[k] ?? 0;
  V3 limb(double sag, double abd, double side) =>
      V3(math.sin(_d(sag)) * math.cos(_d(abd)), side * math.sin(_d(abd)), -math.cos(_d(sag)) * math.cos(_d(abd)));

  final t = _d(g('t')), ts = _d(g('ts'));
  // gövde ekseni: öne eğim + yana eğim
  final up = V3(math.sin(t) * math.cos(ts), math.sin(ts), math.cos(t) * math.cos(ts));
  V3 rotZ(V3 v, double deg) => V3(v.x * math.cos(_d(deg)) - v.y * math.sin(_d(deg)), v.x * math.sin(_d(deg)) + v.y * math.cos(_d(deg)), v.z);
  V3 rot(V3 v, V3 axis, double deg) {
    final k = axis.unit, c = math.cos(_d(deg)), s = math.sin(_d(deg));
    return v * c + k.cross(v) * s + k * (k.dot(v) * (1 - c));
  }

  const hip = V3(0, 0, 0);
  final roll = g('roll'); // yan yatış: gövde ekseni çevresinde dönüş
  V3 lateral = rot(const V3(0, 1, 0), up, roll);
  // yana eğimde kalça hattı yatay kalır
  final lh = hip + lateral * (b.hips / 2), rh = hip - lateral * (b.hips / 2);
  var shLat = rot(lateral, up, g('tw'));
  if (g('ts') != 0) shLat = (shLat - up * shLat.dot(up)).unit;
  final fwd = shLat.cross(up); // göğsün baktığı yön
  final top = hip + up * b.trunk - fwd * g('ret') + up * 0;
  final ls = top + shLat * (b.shoulders / 2) + up * g('lshr'), rs = top - shLat * (b.shoulders / 2) + up * g('rshr');
  final lk = lh + limb(g('lth'), g('ltha'), 1) * b.thigh, rk = rh + limb(g('rth'), g('rtha'), -1) * b.thigh;
  final la = lk + limb(g('lsn'), g('lsna'), 1) * b.shin, ra = rk + limb(g('rsn'), g('rsna'), -1) * b.shin;
  V3 arm(double sag, double abd, double side) => rotZ(limb(sag, abd, side), g('atw'));
  final le = ls + arm(g('lua'), g('luaa'), 1) * b.upper, re = rs + arm(g('rua'), g('ruaa'), -1) * b.upper;
  final lw = le + arm(g('lfa'), g('lfaa'), 1) * b.fore, rw = re + arm(g('rfa'), g('rfaa'), -1) * b.fore;
  // baş: gövdeye göre
  final headUp = rot(rot(up, shLat, g('hp')), fwd, -g('hti'));
  final headLat = rot(rot(rot(shLat, shLat, g('hp')), fwd, -g('hti')), headUp, g('hy'));
  final headFwd = headLat.cross(headUp);
  final ear = top + up * .06 + headUp * .13 + fwd * g('hf');
  final lear = ear + headLat * .075, rear = ear - headLat * .075;
  final nose = ear + headFwd * .11 - headUp * .02;
  // ayak: baldırın öne dik yönü; `heel` topuk kalkışı
  V3 footFwd(V3 k, V3 a, double heel) {
    final shin = (k - a).unit;
    final flat = V3(1, 0, 0) - shin * shin.x;
    final f = flat.len < .2 ? const V3(0, 0, -1) : const V3(1, 0, 0);
    return V3(f.x * math.cos(_d(heel)), 0, f.z - math.sin(_d(heel)));
  }

  final lff = footFwd(lk, la, g('lheel')), rff = footFwd(rk, ra, g('rheel'));
  Map<Lm, V3> out = {
    Lm.nose: nose,
    Lm.leftEyeInner: nose + headLat * .015 + headUp * .04,
    Lm.leftEye: nose + headLat * .03 + headUp * .04,
    Lm.leftEyeOuter: nose + headLat * .045 + headUp * .04,
    Lm.rightEyeInner: nose - headLat * .015 + headUp * .04,
    Lm.rightEye: nose - headLat * .03 + headUp * .04,
    Lm.rightEyeOuter: nose - headLat * .045 + headUp * .04,
    Lm.leftEar: lear,
    Lm.rightEar: rear,
    Lm.mouthLeft: nose + headLat * .02 - headUp * .05,
    Lm.mouthRight: nose - headLat * .02 - headUp * .05,
    Lm.leftShoulder: ls,
    Lm.rightShoulder: rs,
    Lm.leftElbow: le,
    Lm.rightElbow: re,
    Lm.leftWrist: lw,
    Lm.rightWrist: rw,
    Lm.leftPinky: lw + (lw - le).unit * .08,
    Lm.rightPinky: rw + (rw - re).unit * .08,
    Lm.leftIndex: lw + (lw - le).unit * .09,
    Lm.rightIndex: rw + (rw - re).unit * .09,
    Lm.leftThumb: lw + (lw - le).unit * .05,
    Lm.rightThumb: rw + (rw - re).unit * .05,
    Lm.leftHip: lh,
    Lm.rightHip: rh,
    Lm.leftKnee: lk,
    Lm.rightKnee: rk,
    Lm.leftAnkle: la,
    Lm.rightAnkle: ra,
    Lm.leftHeel: la - lff * .05 + (la - lk).unit * .06,
    Lm.rightHeel: ra - rff * .05 + (ra - rk).unit * .06,
    Lm.leftFootIndex: la + lff * .15 + (la - lk).unit * .06,
    Lm.rightFootIndex: ra + rff * .15 + (ra - rk).unit * .06,
  };
  // yere oturtma: en alttaki nokta kendi yarıçapı kadar yukarıda
  const radius = {
    Lm.leftAnkle: .08, Lm.rightAnkle: .08, Lm.leftKnee: .06, Lm.rightKnee: .06, Lm.leftHip: .10, Lm.rightHip: .10, //
    Lm.leftShoulder: .09, Lm.rightShoulder: .09, Lm.leftWrist: .04, Lm.rightWrist: .04, Lm.leftElbow: .04, Lm.rightElbow: .04,
  };
  var dz = double.negativeInfinity;
  radius.forEach((l, r) => dz = math.max(dz, r - out[l]!.z));
  V3 at(Map<Lm, V3> j) => switch (pin) {
        Pin.ground => (j[Lm.leftAnkle]! + j[Lm.rightAnkle]!) * .5,
        Pin.leftAnkle => j[Lm.leftAnkle]!,
        Pin.rightAnkle => j[Lm.rightAnkle]!,
        Pin.knees => (j[Lm.leftKnee]! + j[Lm.rightKnee]!) * .5,
        Pin.hips => (j[Lm.leftHip]! + j[Lm.rightHip]!) * .5,
      };
  final anchor = at(out);
  // sabit nokta, başlangıç pozundaki yerinde kalır
  final there = home == null || pin == Pin.ground ? const V3(0, 0, 0) : at(joints(home, b: b));
  final move = V3(there.x - anchor.x + g('dx'), there.y - anchor.y + g('dy'), dz + g('dz'));
  return {for (final e in out.entries) e.key: e.value + move};
}

/// Telefon: [azimuth] 0 = kişinin tam önünde, 90 = solunda, -90 = sağında.
class Cam {
  final double azimuth, height, distance, aspect, vfov;
  final V3 aim;
  const Cam({this.azimuth = 0, this.height = .8, this.distance = 2.6, this.aspect = .75, this.vfov = 66, this.aim = const V3(0, 0, .9)});

  Cam at(double d) => Cam(azimuth: azimuth, height: height, distance: d, aspect: aspect, vfov: vfov, aim: aim);

  Vec2 project(V3 w) {
    final a = _d(azimuth);
    final pos = V3(aim.x + distance * math.cos(a), aim.y + distance * math.sin(a), height);
    final f = (aim - pos).unit;
    final right = f.cross(const V3(0, 0, 1)).unit;
    final up = right.cross(f);
    final r = w - pos;
    final depth = math.max(r.dot(f), .05);
    final k = 1 / (2 * math.tan(_d(vfov) / 2));
    return Vec2(aspect / 2 + k * r.dot(right) / depth, .5 - k * r.dot(up) / depth);
  }
}

/// Kişinin hareket boyunca kadraja sığdığı en yakın uzaklık.
Cam fit(Cam c, Iterable<Map<Lm, V3>> frames, {double margin = .04, double min = 1.0}) {
  var lo = const V3(9, 9, 9), hi = const V3(-9, -9, -9);
  final all = frames.toList();
  for (final f in all) {
    for (final v in f.values) {
      lo = V3(math.min(lo.x, v.x), math.min(lo.y, v.y), math.min(lo.z, v.z));
      hi = V3(math.max(hi.x, v.x), math.max(hi.y, v.y), math.max(hi.z, v.z));
    }
  }
  final aim = (lo + hi) * .5;
  for (var d = min; d < 8; d += .1) {
    final cam = Cam(azimuth: c.azimuth, height: c.height, distance: d, aspect: c.aspect, vfov: c.vfov, aim: aim);
    final ok = all.every((f) => f.values.every((v) {
          final q = cam.project(v);
          return q.x > margin && q.x < c.aspect - margin && q.y > margin && q.y < 1 - margin;
        }));
    if (ok) return cam;
  }
  return Cam(azimuth: c.azimuth, height: c.height, distance: 8, aspect: c.aspect, vfov: c.vfov, aim: aim);
}

const _left = 'left';

/// Karede öbür taraf daha gürültülü ve daha düşük güvenle gelir.
PoseFrame shoot(int t, Map<Lm, V3> j, Cam cam, {double noise = .003, double farVis = .75, math.Random? rnd, bool front = true}) {
  double n(double s) {
    if (rnd == null) return 0;
    // iki düzgün sayının toplamı: yaklaşık normal
    return (rnd.nextDouble() + rnd.nextDouble() - 1) * 1.6 * s;
  }

  final az = cam.azimuth % 360;
  final side = az > 30 && az < 150 ? _left : (az > 210 && az < 330 ? 'right' : null);
  final pts = <Lm, Vec2>{}, vis = <Lm, double>{};
  j.forEach((l, w) {
    final far = side != null && !l.name.startsWith(side) && (l.name.startsWith('left') || l.name.startsWith('right'));
    final q = cam.project(w);
    final s = noise * (far ? 2 : 1);
    pts[l] = Vec2(q.x + n(s), q.y + n(s));
    final inside = q.x > -.02 && q.x < cam.aspect + .02 && q.y > -.02 && q.y < 1.02;
    vis[l] = !inside ? .1 : (far ? farVis : .95);
  });
  return PoseFrame.fromPoints(t, pts, aspect: cam.aspect, vis: vis, front: front);
}
