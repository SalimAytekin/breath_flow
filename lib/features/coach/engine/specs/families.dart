import 'dart:math' as math;

import '../geometry.dart';
import '../movement_spec.dart';
import '../pose_frame.dart';
import 'specs.dart';

/// Koçun bir harekette ne yapabildiği. Arayüz bunu kullanıcıya açıkça söyler.
enum CoachTier {
  /// Tekrar sayar ve form uyarısı verir.
  form,

  /// Tekrar sayar (form uyarısı yok).
  count,

  /// Pozisyonu tutma süresini ölçer ve pozisyon bozulunca uyarır.
  hold,

  /// Yalnız kadrajda ve hareket halinde olduğunu izler, süreyi tutar.
  presence,
}

CoachTier tierOf(MovementSpec s) => switch (s.pattern) {
      CyclicPattern() || AlternatingCyclicPattern() || AlternatingHoldPattern() => s.faults.isEmpty ? CoachTier.count : CoachTier.form,
      HoldPattern h => h.metric == 'tracked' ? CoachTier.presence : CoachTier.hold,
      _ => CoachTier.presence,
    };

/// Hareket aileleri: aynı ölçümü ve tekrar desenini paylaşan hareketler.
/// Eşikler bilimsel kaynaklara ve klinik deneyime dayalı ÖN değerlerdir;
/// gerçek kişilerle doğrulanmadıkça hareketler "beta" kalır.
/// Kurallar ve gerekçeler: `docs/coach/MOVEMENT_RULES.md`.
abstract final class CoachFamilies {
  // ───────────────────────── ölçüm yapı taşları ─────────────────────────

  static Lm _s(MetricContext c, Lm l) => sideLm(c.side, l);
  static Vec2 _mid(PoseFrame f, Lm a, Lm b) => Vec2.mid(f.p(a), f.p(b));

  static double torso(PoseFrame f) =>
      Geo.dist(_mid(f, Lm.leftShoulder, Lm.rightShoulder), _mid(f, Lm.leftHip, Lm.rightHip)).clamp(1e-4, 10.0);
  static double shoulderWidth(PoseFrame f) => Geo.dist(f.p(Lm.leftShoulder), f.p(Lm.rightShoulder)).clamp(1e-4, 10.0);
  static double hipWidth(PoseFrame f) => Geo.dist(f.p(Lm.leftHip), f.p(Lm.rightHip)).clamp(1e-4, 10.0);

  static double _knee(PoseFrame f, BodySide s) =>
      Geo.jointAngle(f.p(sideLm(s, Lm.leftHip)), f.p(sideLm(s, Lm.leftKnee)), f.p(sideLm(s, Lm.leftAnkle)));
  static double _hip(PoseFrame f, BodySide s) =>
      Geo.jointAngle(f.p(sideLm(s, Lm.leftShoulder)), f.p(sideLm(s, Lm.leftHip)), f.p(sideLm(s, Lm.leftKnee)));
  static double _elbow(PoseFrame f, BodySide s) =>
      Geo.jointAngle(f.p(sideLm(s, Lm.leftShoulder)), f.p(sideLm(s, Lm.leftElbow)), f.p(sideLm(s, Lm.leftWrist)));
  static double _armRaise(PoseFrame f, BodySide s) =>
      Geo.jointAngle(f.p(sideLm(s, Lm.leftHip)), f.p(sideLm(s, Lm.leftShoulder)), f.p(sideLm(s, Lm.leftElbow)));

  /// Kalçaya göre diz yüksekliği, uyluk boyuyla: ayakta ≈ -1, diz kalça hizasında ≈ 0.
  /// Önden bakışta kalkan uyluk kameraya doğru kısalır; kendi görünen boyuna
  /// bölünürse oran diz kalçaya varana dek -1'de kalır. Bu yüzden ölçü, iki
  /// uyluğun uzununa (yerdeki bacak) ve gövdeye göre alınır.
  static double _kneeLift(PoseFrame f, BodySide s) {
    final hip = f.p(sideLm(s, Lm.leftHip)), knee = f.p(sideLm(s, Lm.leftKnee));
    return (hip.y - knee.y) / _thigh(f);
  }

  static double _thigh(PoseFrame f) => [
        Geo.dist(f.p(Lm.leftHip), f.p(Lm.leftKnee)),
        Geo.dist(f.p(Lm.rightHip), f.p(Lm.rightKnee)),
        0.75 * torso(f),
      ].reduce(math.max);

  /// Üç noktası da güvenle görünen taraflardan [pick] ile seçer (yandan çekimde
  /// uzak kol gövdenin arkasında kaybolabilir). Hiçbiri görünmüyorsa NaN.
  static double _seen(PoseFrame f, MetricContext c, double Function(PoseFrame, BodySide) angle, List<Lm> pts, double Function(double, double) pick) {
    bool ok(BodySide s) => pts.every((l) => f.vis(sideLm(s, l)) >= 0.5);
    final near = ok(c.side), far = ok(c.side == BodySide.left ? BodySide.right : BodySide.left);
    if (near && far) return pick(angle(f, BodySide.left), angle(f, BodySide.right));
    if (near) return angle(f, c.side);
    if (far) return angle(f, c.side == BodySide.left ? BodySide.right : BodySide.left);
    return double.nan;
  }

  static const _elbowPts = [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist];
  static const _kneePts = [Lm.leftHip, Lm.leftKnee, Lm.leftAnkle];

  /// Çalışan kol belirsizken (tek dambıl) görünen kollardan daha çok bükülen.
  static double elbowSeen(PoseFrame f, MetricContext c) => _seen(f, c, _elbow, _elbowPts, math.min);

  /// Arka dizi hep bükük duran hamlede (arka ayak sandalyede) daha düz olan diz.
  static double kneeMax(PoseFrame f, MetricContext c) => _seen(f, c, _knee, _kneePts, math.max);

  static double _thighFromVertical(PoseFrame f, BodySide s) => Geo.angleFromVertical(f.p(sideLm(s, Lm.leftKnee)), f.p(sideLm(s, Lm.leftHip)));

  static double kneeNear(PoseFrame f, MetricContext c) => _knee(f, c.side);
  static double kneeMin(PoseFrame f, MetricContext c) => math.min(_knee(f, BodySide.left), _knee(f, BodySide.right));
  static double hipNear(PoseFrame f, MetricContext c) => _hip(f, c.side);
  static double hipMin(PoseFrame f, MetricContext c) => math.min(_hip(f, BodySide.left), _hip(f, BodySide.right));
  static double elbowNear(PoseFrame f, MetricContext c) => _elbow(f, c.side);
  static double elbowMin(PoseFrame f, MetricContext c) => math.min(_elbow(f, BodySide.left), _elbow(f, BodySide.right));
  static double elbowMean(PoseFrame f, MetricContext c) => (_elbow(f, BodySide.left) + _elbow(f, BodySide.right)) / 2;
  static double armRaiseMean(PoseFrame f, MetricContext c) => (_armRaise(f, BodySide.left) + _armRaise(f, BodySide.right)) / 2;

  /// Omuz-kalça-ayak bileği hattı: düz vücut ≈ 180°.
  static double bodyLine(PoseFrame f, MetricContext c) =>
      Geo.jointAngle(f.p(_s(c, Lm.leftShoulder)), f.p(_s(c, Lm.leftHip)), f.p(_s(c, Lm.leftAnkle)));

  /// Kollar gövdeyi taşıyor mu: omuz, dirsek ya da bileğin belirgin üstünde
  /// (dirsek üstü plankta ≈ 0,55 gövde). Yerde düz yatan kişide hat da düzdür;
  /// bu denetim olmadan yatarak dinlenmek plank süresi sayılıyordu.
  static bool propped(PoseFrame f, MetricContext c) {
    var best = double.negativeInfinity;
    for (final (s, l) in const [(Lm.leftShoulder, Lm.leftElbow), (Lm.leftShoulder, Lm.leftWrist), (Lm.rightShoulder, Lm.rightElbow), (Lm.rightShoulder, Lm.rightWrist)]) {
      if (f.vis(s) >= 0.4 && f.vis(l) >= 0.4) best = math.max(best, f.p(l).y - f.p(s).y);
    }
    // Kollar hiç seçilmiyorsa karar verilmez.
    return best == double.negativeInfinity || best / torso(f) > 0.28;
  }

  static MetricFn _heldUp(MetricFn line, List<Lm> pts) => (f, c) {
        if (pts.any((l) => f.vis(sideLm(c.side, l)) < 0.5)) return double.nan;
        return propped(f, c) ? line(f, c) : 90;
      };

  /// Dizlerin üstünde şınav/plank için omuz-kalça-diz hattı.
  static double bodyLineKnee(PoseFrame f, MetricContext c) => hipNear(f, c);

  static double trunkLean(PoseFrame f, MetricContext c) => Geo.angleFromVertical(f.p(_s(c, Lm.leftHip)), f.p(_s(c, Lm.leftShoulder)));

  /// Yandan: üst kolun dikeyden sapması (dirsek öne kaçıyor mu).
  static double upperArmDrift(PoseFrame f, MetricContext c) => Geo.angleFromVertical(f.p(_s(c, Lm.leftElbow)), f.p(_s(c, Lm.leftShoulder)));

  /// Önden: bileklerin omuz hizasından yüksekliği, gövde boyuyla (omuz hizası 0, baş üstü ≈ 1).
  /// Öne eğik dururken gövde önden kısalır; ölçü omuz genişliğiyledir (kollar sarkık ≈ -1,5, omuz hizası ≈ 0).
  static double wristsUpBent(PoseFrame f, MetricContext c) {
    final sh = _mid(f, Lm.leftShoulder, Lm.rightShoulder).y;
    final w = (f.p(Lm.leftWrist).y + f.p(Lm.rightWrist).y) / 2;
    return (sh - w) / shoulderWidth(f);
  }

  static double wristsUp(PoseFrame f, MetricContext c) {
    final sh = _mid(f, Lm.leftShoulder, Lm.rightShoulder).y;
    final w = (f.p(Lm.leftWrist).y + f.p(Lm.rightWrist).y) / 2;
    return (sh - w) / torso(f);
  }

  /// Curl: gövdenin kalibrasyondaki dik duruşa göre savrulması (derece).
  static double trunkSwing(PoseFrame f, MetricContext c) => (trunkLean(f, c) - c.base('trunk')).abs();

  /// Önden: dirseklerin omuz hizasından ne kadar aşağıda olduğu / gövde.
  static double elbowDrop(PoseFrame f, MetricContext c) =>
      (_mid(f, Lm.leftElbow, Lm.rightElbow).y - _mid(f, Lm.leftShoulder, Lm.rightShoulder).y) / torso(f);

  /// Önden: bilekler arası mesafe / omuz genişliği.
  static double wristSpread(PoseFrame f, MetricContext c) => Geo.dist(f.p(Lm.leftWrist), f.p(Lm.rightWrist)) / shoulderWidth(f);

  /// Önden: ayak bilekleri arası mesafe / kalça genişliği.
  static double ankleSpread(PoseFrame f, MetricContext c) => Geo.dist(f.p(Lm.leftAnkle), f.p(Lm.rightAnkle)) / hipWidth(f);

  /// Jack açıklığı: kollar yukarıda VE bacaklar açık (ikisinin küçüğü).
  /// 0 = kollar yanda, ayaklar bitişik; 1 = kollar [armUp]'a, ayak arası
  /// [legSpread] kalça genişliğine ulaştı. Yalnız kol kaldırmak sayılmaz
  /// (cihaz testi 2026-12-12). Kayıtta: kapalı ≈ 0,6-1,1, açık ≈ 1,65-2,2.
  static MetricFn jackOpen({required double armUp, required double legSpread}) => (f, c) {
        final arms = (wristsUp(f, c) + 1) / (armUp + 1);
        final legs = (ankleSpread(f, c) - 1) / (legSpread - 1);
        return math.min(arms, legs);
      };

  /// Pozitif = sol diz daha yukarıda.
  static double kneeLiftDiff(PoseFrame f, MetricContext c) => _kneeLift(f, BodySide.left) - _kneeLift(f, BodySide.right);

  /// Pozitif = sol diz daha çok bükülü (topuk kalçaya).
  static double kneeFlexDiff(PoseFrame f, MetricContext c) => _knee(f, BodySide.right) - _knee(f, BodySide.left);

  /// Pozitif = sol kalça daha çok bükülü (diz göğse).
  static double hipFlexDiff(PoseFrame f, MetricContext c) => _hip(f, BodySide.right) - _hip(f, BodySide.left);

  /// Pozitif = sol kalça daha çok açılmış (bacak geriye uzanmış).
  static double hipExtendDiff(PoseFrame f, MetricContext c) => _hip(f, BodySide.left) - _hip(f, BodySide.right);

  /// Ayakta: pozitif = sol uyluk dikeyden daha çok ayrılmış (geriye/yana).
  static double thighDiff(PoseFrame f, MetricContext c) => _thighFromVertical(f, BodySide.left) - _thighFromVertical(f, BodySide.right);

  /// Pozitif = sol bilek daha yukarıda (omuz dokunuşu).
  static double wristLiftDiff(PoseFrame f, MetricContext c) => (f.p(Lm.rightWrist).y - f.p(Lm.leftWrist).y) / torso(f);

  /// Önden: gövdenin yana eğimi, işaretli (derece).
  static double trunkSide(PoseFrame f, MetricContext c) => CoachSpecs.trunkSideLean(f, c);
  static double trunkSideAbs(PoseFrame f, MetricContext c) => CoachSpecs.trunkSideLean(f, c).abs();

  /// Önden: gövde dönüşü, kalibrasyona göre (0 = karşıya bakıyor, 1 = yeterince döndü).
  ///
  /// Asıl ölçü omuzların yatayda daralmasıdır (45°'de ≈ %30). Kişi kameraya
  /// 10–15° dönük durduğunda bir yöne dönüşte omuzlar az daralır; o yönde başın
  /// dönmesi tamamlar. Başın payı 0,6 ile sınırlı: yalnız başını çeviren sayılmaz.
  static double trunkTurn(PoseFrame f, MetricContext c) {
    const need = [Lm.leftShoulder, Lm.rightShoulder, Lm.leftHip, Lm.rightHip];
    if (need.any((l) => f.vis(l) < 0.5)) return double.nan;
    final narrow = 1 - shRatio(f, c) / c.base('shRatio', shRatio(f, c));
    final head = f.vis(Lm.leftEar) < 0.5 || f.vis(Lm.rightEar) < 0.5 || f.vis(Lm.nose) < 0.5
        ? 0.6
        : ((CoachSpecs.headTurn(f, c) - c.base('head', CoachSpecs.headTurn(f, c))).abs() / 0.6).clamp(0.0, 0.6);
    return narrow / 0.14 + head;
  }

  static double shRatio(PoseFrame f, MetricContext c) =>
      (f.p(Lm.leftShoulder).x - f.p(Lm.rightShoulder).x).abs() / (f.p(Lm.leftHip).x - f.p(Lm.rightHip).x).abs().clamp(1e-4, 10.0);

  /// Baş dönüşü, kalibrasyondaki bakışa göre.
  static double headTurnFromStart(PoseFrame f, MetricContext c) => CoachSpecs.headTurn(f, c) - c.base('head', CoachSpecs.headTurn(f, c));

  /// Kalça yüksekliği: ayak bileğinden kalçaya dikey mesafe / bacak boyu (ayakta ≈ 1, yerde ≈ 0).
  static double hipHeight(PoseFrame f, MetricContext c) {
    final hip = f.p(_s(c, Lm.leftHip)), knee = f.p(_s(c, Lm.leftKnee)), ankle = f.p(_s(c, Lm.leftAnkle));
    final leg = (Geo.dist(hip, knee) + Geo.dist(knee, ankle)).clamp(1e-4, 10.0);
    return (ankle.y - hip.y) / leg;
  }

  /// Ayak bileği yükselmesi (parmak ucu), bacak boyuna göre, kalibrasyona göre.
  static double ankleRise(PoseFrame f, MetricContext c) {
    final hip = f.p(_s(c, Lm.leftHip)), knee = f.p(_s(c, Lm.leftKnee)), ankle = f.p(_s(c, Lm.leftAnkle));
    final leg = (Geo.dist(hip, knee) + Geo.dist(knee, ankle)).clamp(1e-4, 10.0);
    return (c.base('ankleY', ankle.y) - ankle.y) / leg;
  }

  static double ankleY(PoseFrame f, MetricContext c) => f.p(_s(c, Lm.leftAnkle)).y;

  /// Önden: iki ayak bileğinin yükseklik farkı / bacak boyu (tek ayak üstünde durma).
  static double footLift(PoseFrame f, MetricContext c) {
    final leg = (Geo.dist(f.p(Lm.leftHip), f.p(Lm.leftAnkle)) + Geo.dist(f.p(Lm.rightHip), f.p(Lm.rightAnkle))) / 2;
    return (f.p(Lm.leftAnkle).y - f.p(Lm.rightAnkle).y).abs() / leg.clamp(1e-4, 10.0);
  }

  /// Önden: ayakların yan yana uzaklığı / kalça genişliği (tandem duruşta küçük).
  static double feetInLine(PoseFrame f, MetricContext c) => (f.p(Lm.leftAnkle).x - f.p(Lm.rightAnkle).x).abs() / hipWidth(f);

  /// Önden: kalça orta noktasının yana kayması, kalibrasyona göre, omuz genişliğiyle (patenci adımı).
  static double hipShift(PoseFrame f, MetricContext c) => (_mid(f, Lm.leftHip, Lm.rightHip).x - c.base('hipX')) / shoulderWidth(f);
  static double hipX(PoseFrame f, MetricContext c) => _mid(f, Lm.leftHip, Lm.rightHip).x;

  /// Yandan: omuz-kalça-ayak bileği hattından kalçanın sapması / gövde.
  /// Pozitif = kalça yukarıda (çadır), negatif = kalça sarkmış.
  static double hipOff(PoseFrame f, MetricContext c) => _off(f, c, Lm.leftAnkle);
  static double hipOffKnee(PoseFrame f, MetricContext c) => _off(f, c, Lm.leftKnee);
  static double _off(PoseFrame f, MetricContext c, Lm foot) {
    final a = f.p(_s(c, Lm.leftShoulder)), b = f.p(_s(c, foot)), h = f.p(_s(c, Lm.leftHip));
    final d = b - a;
    if (d.x.abs() < 1e-4) return double.nan;
    // hattın kalça hizasındaki yüksekliği
    final y = a.y + d.y * (h.x - a.x) / d.x;
    return (y - h.y) / torso(f);
  }

  /// Süperman: vücut hattının kalibrasyondaki yatışa göre kavislenmesi (derece, negatif = kalktı).
  static double arch(PoseFrame f, MetricContext c) => bodyLine(f, c) - c.base('lineRaw', bodyLine(f, c));

  /// Burpee: ayakta ≈ 1, çömelip elleri yere koyunca ≈ 0,3, yüksek plankta ≈ -0,5.
  /// Diklikten (kalça yüksekliği ya da gövdenin dikliği), vücudun yatay uzanışı
  /// (omuz–ayak bileği) çıkarılır: yalnız çömelmek plank sayılmaz.
  static double upright(PoseFrame f, MetricContext c) {
    final sh = f.p(_s(c, Lm.leftShoulder)), hip = f.p(_s(c, Lm.leftHip)), knee = f.p(_s(c, Lm.leftKnee)), ankle = f.p(_s(c, Lm.leftAnkle));
    final whole = (Geo.dist(sh, hip) + Geo.dist(hip, knee) + Geo.dist(knee, ankle)).clamp(1e-4, 10.0);
    return math.max(hipHeight(f, c), math.cos(trunkLean(f, c) * math.pi / 180)) - (sh.x - ankle.x).abs() / whole;
  }

  /// Yandan: kulağın omuza göre öne çıkıklığı / gövde (çene içe çekme), kalibrasyona göre.
  static double earForward(PoseFrame f, MetricContext c) {
    final d = (f.p(_s(c, Lm.leftEar)).x - f.p(_s(c, Lm.leftShoulder)).x).abs() / torso(f);
    return d - c.base('earFwd', d);
  }

  static double earFwdRaw(PoseFrame f, MetricContext c) => (f.p(_s(c, Lm.leftEar)).x - f.p(_s(c, Lm.leftShoulder)).x).abs() / torso(f);

  /// Yandan: başın omuza göre yüksekliği, kalibrasyona göre (kedi-inek: pozitif = baş yukarı).
  static double headUp(PoseFrame f, MetricContext c) {
    final v = (f.p(_s(c, Lm.leftShoulder)).y - f.p(Lm.nose).y) / torso(f);
    return v - c.base('headUpRaw', v);
  }

  static double headUpRaw(PoseFrame f, MetricContext c) => (f.p(_s(c, Lm.leftShoulder)).y - f.p(Lm.nose).y) / torso(f);

  /// Yüzüstü: dirseklerin omuz hizasından yükselmesi / gövde.
  static double elbowLift(PoseFrame f, MetricContext c) => (f.p(_s(c, Lm.leftShoulder)).y - f.p(_s(c, Lm.leftElbow)).y) / torso(f);

  /// Omuzun kulağa yaklaşması (omuz silkme), kalibrasyona göre; pozitif = omuz yükseldi.
  static double shoulderShrug(PoseFrame f, MetricContext c) {
    final d = ((f.p(Lm.leftShoulder).y - f.p(Lm.leftEar).y) + (f.p(Lm.rightShoulder).y - f.p(Lm.rightEar).y)) / 2 / torso(f);
    return c.base('earShoulder', d) - d;
  }

  static double earShoulder(PoseFrame f, MetricContext c) =>
      ((f.p(Lm.leftShoulder).y - f.p(Lm.leftEar).y) + (f.p(Lm.rightShoulder).y - f.p(Lm.rightEar).y)) / 2 / torso(f);

  /// Kadrajda izleniyor (süre tutan genel tutuş için sabit).
  static double tracked(PoseFrame f, MetricContext c) => 1;

  // ───────────────────────── ortak parçalar ─────────────────────────

  static const _legs = [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle];
  static const _arms = [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist, Lm.leftHip];
  static const _full = [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle];
  static const _head = [Lm.nose, Lm.leftEar, Lm.leftShoulder];

  static bool _front(PoseFrame f, BodySide s) => CoachSpecs.facingFront(f, s);
  static bool _side(PoseFrame f, BodySide s) => CoachSpecs.facingSide(f, s);

  static MetricDef _m(String id, MetricFn fn, {String unit = 'deg', double smoothMs = 60, bool self = false}) =>
      MetricDef(id, fn, unit: unit, smoothMs: smoothMs, checksItself: self);

  /// Gerekli noktaların kadrajda kaplaması gereken en küçük boy. ML Kit, kişi
  /// en az ~256 piksel görünürken iyi çalışır (640 piksellik karede %40). Ayakta
  /// omuz–ayak bileği boyun ≈ %77'si, omuz–bilek ≈ %33'üdür.
  static const _minFull = 0.30, _minUpper = 0.10, _minLying = 0.18;

  /// Plank ve şınavda vücut hattı: kalça yukarıda mı, sarkmış mı ayrı söylenir.
  /// 0,14 gövde ≈ 7 cm; daha azı kişiden kişiye ve ölçüm hatasıyla değişir.
  static const _hipFaults = [
    FaultRule(id: 'hipsSag', metric: 'hipOff', threshold: -0.14, above: false, minDurationMs: 600, severity: 3),
    FaultRule(id: 'hipsPike', metric: 'hipOff', threshold: 0.20, minDurationMs: 600, severity: 2),
  ];

  // ───────────────────────── aileler ─────────────────────────

  /// Squat ailesi (yandan): diz açısı.
  static MovementSpec squat(String id, {double target = 120, double rest = 158, bool faults = true, int minRepMs = 700, double filterMs = 80}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        minBodyHeight: _minFull,
        viewCheck: _side,
        filterMs: filterMs,
        calibrationMetrics: const ['knee', 'heelY', 'footLength'],
        startPosition: (m) => (m['knee'] ?? 0) > rest - 6,
        startCue: 'standTall',
        partialCue: 'more.lower',
        metrics: {
          'knee': const MetricDef('knee', CoachSpecs.kneeAngle),
          'trunkVsTibia': const MetricDef('trunkVsTibia', CoachSpecs.trunkMinusTibia, smoothMs: 120),
          'heelY': const MetricDef('heelY', CoachSpecs.heelY, unit: 'ratio', needs: [Lm.leftHeel, Lm.rightHeel], minVisibility: 0.0),
          'footLength': const MetricDef('footLength', CoachSpecs.footLength, unit: 'ratio', smoothMs: 0),
          'heelRise': const MetricDef('heelRise', CoachSpecs.heelRise, unit: 'ratio', smoothMs: 120),
        },
        pattern: CyclicPattern(metric: 'knee', targetIsLower: true, rest: rest, target: target, hysteresis: 5, minRepMs: minRepMs),
        faults: faults
            ? const [
                FaultRule(id: 'chestUp', metric: 'trunkVsTibia', threshold: 25, phases: {'atTarget', 'returning'}, minDurationMs: 300),
                FaultRule(id: 'heelsDown', metric: 'heelRise', threshold: 0.18, phases: {'toTarget', 'atTarget'}, minDurationMs: 300, lowConfidence: true),
              ]
            : const [],
        romMetric: 'knee',
        romTransform: (v) => 180 - v,
        romLabelKey: 'kneeFlexion',
      );

  /// Lunge ailesi (yandan): bükülen dizin açısı; gövde dik. [rearBent]: arka diz
  /// hep bükük (Bulgar squat), ölçü daha düz olan ön dizdir.
  static MovementSpec lunge(String id, {double target = 112, double rest = 150, CameraView view = CameraView.side, bool rearBent = false, bool leanFault = true}) => MovementSpec(
        id: id,
        view: view,
        required: _legs,
        minBodyHeight: _minFull,
        bilateralRequired: true,
        viewCheck: view == CameraView.side ? null : _front,
        startPosition: (m) => (m['knee'] ?? 0) > rest - 4,
        startCue: rearBent || id.contains('split') ? 'splitStance' : 'standTall',
        partialCue: 'more.lower',
        metrics: {
          'knee': _m('knee', rearBent ? kneeMax : kneeMin, self: rearBent),
          'trunk': _m('trunk', view == CameraView.side ? trunkLean : trunkSideAbs, smoothMs: 120),
        },
        pattern: CyclicPattern(metric: 'knee', targetIsLower: true, rest: rest, target: target, hysteresis: 5, minRepMs: 700),
        faults: [if (leanFault) FaultRule(id: 'torsoUpright', metric: 'trunk', threshold: view == CameraView.side ? 32 : 25, phases: const {'atTarget', 'returning'}, minDurationMs: 300)],
        romMetric: 'knee',
        romTransform: (v) => 180 - v,
        romLabelKey: 'kneeFlexion',
      );

  /// Kalça menteşesi (yandan): kalça açısı küçülür; diz fazla bükülürse squat'a dönmüştür.
  static MovementSpec hinge(String id, {double target = 125, double minKnee = 130, bool bilateral = false, int cyclesPerRep = 1}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        minBodyHeight: _minFull,
        bilateralRequired: bilateral,
        viewCheck: _side,
        startPosition: (m) => (m['hip'] ?? 0) > 152,
        startCue: 'standTall',
        partialCue: 'more.hinge',
        metrics: {
          'hip': _m('hip', bilateral ? hipMin : hipNear),
          'knee': _m('knee', kneeNear),
        },
        pattern: CyclicPattern(metric: 'hip', targetIsLower: true, rest: 155, target: target, hysteresis: 5, minRepMs: 800, cyclesPerRep: cyclesPerRep),
        faults: [FaultRule(id: 'hipsBack', metric: 'knee', threshold: minKnee, above: false, phases: const {'atTarget'}, minDurationMs: 400)],
        romMetric: 'hip',
        romTransform: (v) => 180 - v,
        romLabelKey: 'hipFlexion',
        guideGo: 'guide.hingeDown',
        guideBack: 'guide.hingeUp',
      );

  /// Köprü (yandan, sırtüstü): kalça açısı büyür.
  static MovementSpec bridge(String id, {double target = 162}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        lying: true,
        posture: Posture.flat,
        minBodyHeight: _minLying,
        startPosition: (m) => (m['hip'] ?? 180) < 150,
        startCue: 'lieBridge',
        partialCue: 'more.hipsUp',
        metrics: {'hip': _m('hip', hipNear)},
        pattern: CyclicPattern(metric: 'hip', targetIsLower: false, rest: 148, target: target, hysteresis: 4, minRepMs: 800),
        romMetric: 'hip',
        romLabelKey: 'hipExtension',
        guideGo: 'guide.hipsUp',
        guideBack: 'guide.hipsDown',
      );

  /// Şınav ailesi (yandan): dirsek açısı; vücut hattı düz kalmalı. [wall]: ayakta, duvarda.
  static MovementSpec pushUp(String id, {double target = 115, bool knees = false, bool lineFault = true, bool wall = false, bool fromForearms = false}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: knees ? const [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist, Lm.leftHip, Lm.leftKnee] : _full,
        lying: !wall,
        posture: wall ? Posture.any : Posture.flat,
        minBodyHeight: wall ? _minFull : _minLying,
        startPosition: fromForearms ? (m) => (m['line'] ?? 0) >= 150 : (m) => (m['elbow'] ?? 0) > 143,
        startCue: fromForearms ? 'plankStart' : (wall ? 'wallStart' : (knees ? 'kneePushStart' : 'pushStart')),
        partialCue: wall ? 'more.wall' : 'more.chest',
        metrics: {
          'elbow': _m('elbow', elbowNear),
          'line': _m('line', knees ? bodyLineKnee : bodyLine, smoothMs: 120),
          'hipOff': _m('hipOff', knees ? hipOffKnee : hipOff, unit: 'ratio', smoothMs: 120),
        },
        pattern: CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 146, target: target, hysteresis: 5, minRepMs: 600),
        faults: lineFault ? _hipFaults : const [],
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
        guideGo: fromForearms ? 'guide.forearms' : 'guide.down',
        guideBack: fromForearms ? 'guide.hands' : 'guide.push',
      );

  /// Yatarak pres (yandan): dirsek açısı.
  static MovementSpec floorPress(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        lying: true,
        posture: Posture.flat,
        minBodyHeight: _minUpper,
        startPosition: (m) => (m['elbow'] ?? 0) > 143,
        startCue: 'pressStart',
        partialCue: 'more.lower',
        metrics: {'elbow': _m('elbow', elbowNear)},
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 146, target: 110, hysteresis: 5, minRepMs: 700),
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
        guideBack: 'guide.press',
      );

  /// Plank ailesi (yandan, tutuş): vücut hattı düz.
  /// Kalibrasyon ancak plank pozisyonunda başlar: koç önce "plank pozisyonuna geç"
  /// der, pozisyon alınınca "birkaç saniye hareketsiz kal".
  static MovementSpec plank(String id, {bool knees = false, bool wall = false, bool side = false}) => MovementSpec(
        id: id,
        view: side ? CameraView.front : CameraView.side,
        required: knees ? const [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee] : _legs,
        lying: !wall,
        posture: wall ? Posture.any : Posture.flat,
        minBodyHeight: wall ? _minFull : (knees ? 0.2 : _minLying),
        startPosition: (m) => (m['line'] ?? 0) >= 150,
        startCue: side ? 'sidePlankStart' : (wall ? 'wallPlankStart' : 'plankStart'),
        metrics: {
          'line': wall
              ? _m('line', bodyLine, smoothMs: 150)
              : _m('line', _heldUp(knees ? bodyLineKnee : bodyLine, [Lm.leftShoulder, Lm.leftHip, knees ? Lm.leftKnee : Lm.leftAnkle]), smoothMs: 150, self: true),
          'hipOff': _m('hipOff', knees ? hipOffKnee : hipOff, unit: 'ratio', smoothMs: 150),
        },
        // Tutuş 150°'de kesilir; daha küçük sapmalar yalnız uyarıdır. Eşik
        // ikisinde aynıyken ML Kit'in ±5° oynaması sayacı sürekli durduruyordu
        // (cihaz testi 2026-12-12).
        pattern: const HoldPattern(metric: 'line', min: 150, graceMs: 900),
        // Duvarda vücut hattı dikeye yakındır: yatay sapma ölçüsü orada çalışmaz.
        faults: wall ? const [FaultRule(id: 'bodyLine', metric: 'line', threshold: 158, above: false, minDurationMs: 600, severity: 3)] : _hipFaults,
      );

  /// Çekiş (yandan): dirsek bükülür. [hinged]: öne eğik, dirsek gövde boyunca gider
  /// ve önkol sarkar; açı dik duruştaki çekişten büyük kalır.
  static MovementSpec row(String id, {double target = 100, bool hinged = false, bool oneArm = false}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: oneArm ? const [Lm.leftShoulder, Lm.leftHip] : _arms,
        minBodyHeight: _minUpper,
        lying: hinged,
        viewCheck: _side,
        startPosition: (m) => (m['elbow'] ?? 0) > 138 && (!hinged || (m['trunk'] ?? 0) > 25),
        startCue: hinged ? 'hingeStart' : 'armsForward',
        partialCue: 'more.pull',
        metrics: {
          'elbow': _m('elbow', oneArm ? elbowSeen : elbowNear, self: oneArm),
          'trunk': _m('trunk', trunkLean, smoothMs: 150),
        },
        pattern: CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 142, target: target, hysteresis: 5, minRepMs: 600),
        faults: hinged ? const [FaultRule(id: 'stayHinged', metric: 'trunk', threshold: 25, above: false, minDurationMs: 600)] : const [],
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
        guideGo: 'guide.pull',
        guideBack: 'guide.release',
      );

  /// Curl (yandan): dirsek bükülür; üst kol gövdenin yanında kalmalı.
  static MovementSpec curl(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        minBodyHeight: _minUpper,
        viewCheck: _side,
        startPosition: (m) => (m['elbow'] ?? 0) > 138,
        startCue: 'armsDown',
        partialCue: 'more.curl',
        metrics: {
          'elbow': _m('elbow', elbowNear),
          'drift': _m('drift', upperArmDrift, smoothMs: 120),
          'trunk': _m('trunk', trunkSwing, smoothMs: 120),
        },
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 140, target: 75, hysteresis: 6, minRepMs: 700),
        faults: const [
          FaultRule(id: 'elbowsStill', metric: 'drift', threshold: 30, minDurationMs: 400),
          FaultRule(id: 'noSwing', metric: 'trunk', threshold: 14, minDurationMs: 250),
        ],
        calibrationMetrics: const ['trunk'],
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
        guideGo: 'guide.curlUp',
        guideBack: 'guide.lowerSlow',
      );

  /// Triceps açış (yandan, sırtüstü): dirsek bükülüp açılır.
  static MovementSpec tricepsLying(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        lying: true,
        posture: Posture.flat,
        minBodyHeight: _minUpper,
        startPosition: (m) => (m['elbow'] ?? 0) > 143,
        startCue: 'pressStart',
        partialCue: 'more.lower',
        metrics: {'elbow': _m('elbow', elbowNear)},
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 146, target: 100, hysteresis: 5, minRepMs: 700),
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
        guideBack: 'guide.extendArms',
      );

  /// Dips (yandan): dirsek bükülür. Anlatım en çok 90° ister; 112° iç açı
  /// (≈ 68° bükülme) yeterli sayılır, daha derini omzu zorlar.
  static MovementSpec dip(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        minBodyHeight: _minUpper,
        viewCheck: _side,
        startPosition: (m) => (m['elbow'] ?? 0) > 143,
        startCue: 'dipStart',
        partialCue: 'more.lower',
        metrics: {'elbow': _m('elbow', elbowNear)},
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 146, target: 112, hysteresis: 5, minRepMs: 700),
        faults: const [FaultRule(id: 'notDeeper', metric: 'elbow', threshold: 72, above: false, minDurationMs: 250, severity: 3)],
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
        guideBack: 'guide.push',
      );

  /// Baş üstüne itme (önden): bilekler omuz hizasından yukarı.
  static MovementSpec overhead(String id, {double target = 0.88, double rest = 0.32, bool legs = false}) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _arms,
        minBodyHeight: _minUpper * 0.7,
        reachUp: true,
        viewCheck: _front,
        startPosition: (m) => (m['up'] ?? 9) < rest + 0.1 && (m['up'] ?? -9) > -0.45,
        startCue: 'rackStart',
        partialCue: 'more.press',
        metrics: {
          'up': _m('up', wristsUp, unit: 'ratio'),
          'lean': _m('lean', trunkSideAbs, smoothMs: 150),
        },
        pattern: CyclicPattern(metric: 'up', targetIsLower: false, rest: rest, target: target, hysteresis: 0.05, minRepMs: 600),
        faults: const [FaultRule(id: 'noLean', metric: 'lean', threshold: 10, minDurationMs: 500)],
        romMetric: 'up',
        romLabelKey: 'reach',
        guideGo: legs ? 'guide.squatPress' : 'guide.press',
        guideBack: 'guide.lowerSlow',
      );

  /// Kolları yana kaldırma (önden): kalça-omuz-dirsek açısı.
  static MovementSpec armRaise(String id, {double target = 72, double rest = 32, double maxSafe = 108}) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _arms,
        minBodyHeight: _minUpper,
        reachSide: true,
        viewCheck: _front,
        calibrationMetrics: const ['earShoulder'],
        startPosition: (m) => (m['raise'] ?? 99) < rest + 5,
        startCue: 'armsDown',
        partialCue: 'more.raise',
        metrics: {
          'raise': _m('raise', armRaiseMean),
          'shrug': _m('shrug', shoulderShrug, unit: 'ratio', smoothMs: 120),
          'earShoulder': _m('earShoulder', earShoulder, unit: 'ratio', smoothMs: 0),
          'lean': _m('lean', trunkSideAbs, smoothMs: 150),
        },
        pattern: CyclicPattern(metric: 'raise', targetIsLower: false, rest: rest, target: target, hysteresis: 5, minRepMs: 700),
        faults: [
          const FaultRule(id: 'shoulderHike', metric: 'shrug', threshold: 0.10, phases: {'atTarget', 'toTarget'}, minDurationMs: 400),
          FaultRule(id: 'noHigher', metric: 'raise', threshold: maxSafe, minDurationMs: 300),
          const FaultRule(id: 'noLean', metric: 'lean', threshold: 10, minDurationMs: 500),
        ],
        romMetric: 'raise',
        romLabelKey: 'shoulderRaise',
        guideGo: 'guide.raise',
        guideBack: 'guide.lowerSlow',
      );

  /// Kolları açma (önden): bilekler arası mesafe / omuz genişliği. Kollar öndeyken
  /// eller kameraya yakındır; omuz genişliğindeki eller 1,3–1,7 kat görünür.
  static MovementSpec pullApart(String id, {double target = 3.4, double rest = 1.85, bool bent = false}) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _arms,
        minBodyHeight: _minUpper,
        reachSide: true,
        viewCheck: _front,
        startPosition: (m) => (m['spread'] ?? 9) < rest,
        startCue: bent ? 'hingeStart' : 'armsForward',
        partialCue: 'more.open',
        metrics: {'spread': _m('spread', wristSpread, unit: 'ratio')},
        pattern: CyclicPattern(metric: 'spread', targetIsLower: false, rest: rest, target: target, hysteresis: 0.08, minRepMs: 600),
        romMetric: 'spread',
        romLabelKey: 'reach',
        guideGo: 'guide.open',
        guideBack: 'guide.release',
      );

  /// Y-T-W (önden, öne eğik): her harf bir kaldırma, üçü bir tekrar.
  static MovementSpec ytw(String id) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: const [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist],
        minBodyHeight: 0.05,
        viewCheck: _front,
        startPosition: (m) => (m['up'] ?? 9) < -0.7,
        startCue: 'hingeStart',
        partialCue: 'more.raise',
        metrics: {'up': _m('up', wristsUpBent, unit: 'ratio')},
        pattern: const CyclicPattern(metric: 'up', targetIsLower: false, rest: -0.75, target: -0.15, hysteresis: 0.08, minRepMs: 600, cyclesPerRep: 3),
        guideGo: 'guide.ytw',
        guideBack: 'guide.lowerSlow',
      );

  /// Kollar öne itme (önden, Pallof): eller göğüsteyken dirsekler gövdenin yanında
  /// aşağıdadır, kollar uzayınca omuz hizasına çıkar. Önden bakışta uzanan kol
  /// kısaldığı için açı ya da kol boyu ölçülemez; dirseğin yüksekliği ölçülür.
  static MovementSpec pressOut(String id) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: const [Lm.leftShoulder, Lm.leftElbow, Lm.leftHip],
        bilateralRequired: true,
        minBodyHeight: 0.1,
        viewCheck: _front,
        startPosition: (m) => (m['drop'] ?? 0) > 0.36,
        startCue: 'handsChest',
        partialCue: 'more.press',
        metrics: {
          'drop': _m('drop', elbowDrop, unit: 'ratio'),
          'lean': _m('lean', trunkSideAbs, smoothMs: 150),
        },
        pattern: const CyclicPattern(metric: 'drop', targetIsLower: true, rest: 0.34, target: 0.15, hysteresis: 0.03, minRepMs: 800),
        faults: const [FaultRule(id: 'noLean', metric: 'lean', threshold: 8, minDurationMs: 500)],
        guideGo: 'guide.press',
        guideBack: 'guide.toChest',
      );

  /// Yüzüstü dirsek kaldırma (yandan).
  static MovementSpec proneRow(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        lying: true,
        posture: Posture.flat,
        minBodyHeight: _minUpper,
        calibrationMetrics: const ['liftRaw'],
        startCue: 'lieProne',
        partialCue: 'more.pull',
        metrics: {
          'lift': _m('lift', (f, c) => elbowLift(f, c) - c.base('liftRaw', elbowLift(f, c)), unit: 'ratio'),
          'liftRaw': _m('liftRaw', elbowLift, unit: 'ratio', smoothMs: 0),
        },
        pattern: const CyclicPattern(metric: 'lift', targetIsLower: false, rest: 0.07, target: 0.18, hysteresis: 0.02, minRepMs: 700),
        guideGo: 'guide.pull',
        guideBack: 'guide.release',
      );

  /// Superman (yandan, yüzüstü): omuz-kalça-ayak hattı kavislenir. Yatarken hat
  /// kişiye göre 170–180° olduğu için kavis, kalibrasyondaki yatışa göre ölçülür.
  static MovementSpec superman(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        lying: true,
        posture: Posture.flat,
        minBodyHeight: _minLying,
        calibrationMetrics: const ['lineRaw'],
        startPosition: (m) => (m['lineRaw'] ?? 0) > 160,
        startCue: 'lieProne',
        partialCue: 'more.raise',
        metrics: {
          'line': _m('line', arch, smoothMs: 120),
          'lineRaw': _m('lineRaw', bodyLine, smoothMs: 0),
        },
        pattern: const CyclicPattern(metric: 'line', targetIsLower: true, rest: -5, target: -13, hysteresis: 2, minRepMs: 800),
        guideGo: 'guide.lift',
        guideBack: 'guide.lowerSlow',
      );

  /// Parmak ucunda yükselme (yandan): ayak bileği yükselir. Bacak boyunun
  /// %5'i ≈ 4–5 cm; tam yükselişte bilek 7–9 cm kalkar.
  static MovementSpec calfRaise(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        minBodyHeight: _minFull,
        viewCheck: _side,
        calibrationMetrics: const ['ankleY'],
        startCue: 'standTall',
        partialCue: 'more.heels',
        metrics: {
          'ankleY': _m('ankleY', ankleY, unit: 'ratio', smoothMs: 0),
          'rise': _m('rise', ankleRise, unit: 'ratio', smoothMs: 80),
        },
        pattern: const CyclicPattern(metric: 'rise', targetIsLower: false, rest: 0.022, target: 0.055, hysteresis: 0.005, minRepMs: 600),
        guideGo: 'guide.rise',
        guideBack: 'guide.lowerSlow',
      );

  /// Burpee (yandan): ayakta → yüksek plank → ayakta.
  static MovementSpec burpee(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        lying: true,
        minBodyHeight: _minFull,
        travels: true,
        filterMs: 50,
        startPosition: (m) => (m['height'] ?? 0) > 0.8,
        startCue: 'standTall',
        partialCue: 'more.plank',
        metrics: {'height': _m('height', upright, unit: 'ratio', smoothMs: 60)},
        pattern: const CyclicPattern(metric: 'height', targetIsLower: true, rest: 0.75, target: -0.1, hysteresis: 0.06, minRepMs: 1000, maxRepMs: 30000),
        guideGo: 'guide.toPlank',
        guideBack: 'guide.standUp',
      );

  /// Yerden kalkma (yandan): oturuştan tam ayağa; ayakta sayılır.
  static MovementSpec getUp(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        lying: true,
        minBodyHeight: 0.18,
        travels: true,
        startPosition: (m) => (m['height'] ?? 9) < 0.45,
        startCue: 'sitFloor',
        partialCue: 'more.stand',
        metrics: {'height': _m('height', hipHeight, unit: 'ratio', smoothMs: 80)},
        pattern: const CyclicPattern(metric: 'height', targetIsLower: false, rest: 0.45, target: 0.88, hysteresis: 0.05, countOnTarget: true, minRepMs: 1200, maxRepMs: 60000),
        guideGo: 'guide.standUp',
        guideBack: 'guide.toFloor',
      );

  /// İki yana sırayla tekrar (genel).
  static MovementSpec alternate(String id, MetricFn fn,
          {required double target,
          required double rest,
          CameraView view = CameraView.front,
          List<Lm> req = _legs,
          bool lying = false,
          Posture posture = Posture.any,
          bool reachUp = false,
          bool viewWhileActive = true,
          bool travels = false,
          String unit = 'ratio',
          List<FaultRule> faults = const [],
          Map<String, MetricDef> extra = const {},
          List<String> calib = const [],
          String startCue = 'startPosition',
          String partialCue = 'partial',
          String guide = 'guide.alternate',
          double? minBody,
          double filterMs = 80,
          int minRepMs = 250}) =>
      MovementSpec(
        id: id,
        view: view,
        required: req,
        bilateralRequired: true,
        lying: lying,
        posture: posture,
        reachUp: reachUp,
        viewWhileActive: viewWhileActive,
        travels: travels,
        filterMs: filterMs,
        minBodyHeight: minBody ?? (lying ? _minLying : _minFull),
        viewCheck: view == CameraView.front && !lying ? _front : null,
        calibrationMetrics: calib,
        startCue: startCue,
        partialCue: partialCue,
        metrics: {'alt': _m('alt', fn, unit: unit, smoothMs: filterMs < 80 ? 30 : 60), ...extra},
        pattern: AlternatingCyclicPattern(metric: 'alt', rest: rest, target: target, minRepMs: minRepMs),
        faults: faults,
        guideGo: guide,
        guideBack: guide,
      );

  /// Tek yönlü tekrar (genel).
  static MovementSpec cyclic(String id, MetricFn fn,
          {required double rest,
          required double target,
          required bool lower,
          CameraView view = CameraView.front,
          List<Lm> req = _legs,
          bool lying = false,
          Posture posture = Posture.any,
          bool reachUp = false,
          bool reachSide = false,
          bool viewWhileActive = true,
          String unit = 'ratio',
          double hysteresis = 0.04,
          int minRepMs = 700,
          double filterMs = 80,
          double minBody = 0.12,
          bool Function(Map<String, double>)? start,
          String startCue = 'startPosition',
          String partialCue = 'partial',
          List<String> calib = const [],
          Map<String, MetricDef> extra = const {},
          String go = 'guide.down',
          String back = 'guide.up'}) =>
      MovementSpec(
        id: id,
        view: view,
        required: req,
        lying: lying,
        posture: posture,
        reachUp: reachUp,
        reachSide: reachSide,
        viewWhileActive: viewWhileActive,
        filterMs: filterMs,
        minBodyHeight: minBody,
        viewCheck: view == CameraView.front && !lying ? _front : null,
        calibrationMetrics: calib,
        startPosition: start,
        startCue: startCue,
        partialCue: partialCue,
        metrics: {'v': _m('v', fn, unit: unit, smoothMs: filterMs < 80 ? 30 : 80), ...extra},
        pattern: CyclicPattern(metric: 'v', targetIsLower: lower, rest: rest, target: target, hysteresis: hysteresis, minRepMs: minRepMs),
        guideGo: go,
        guideBack: back,
      );

  /// Gövdeyi iki yana çevirme (önden): her yöne dönüş bir tekrar.
  static MovementSpec trunkRotation(String id, {required String startCue}) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _trunk,
        minBodyHeight: _minUpper,
        viewCheck: _front,
        viewWhileActive: false,
        calibrationMetrics: const ['shRatio', 'head'],
        startCue: startCue,
        partialCue: 'more.rotate',
        metrics: {
          'turn': _m('turn', trunkTurn, unit: 'ratio', smoothMs: 80, self: true),
          'shRatio': _m('shRatio', shRatio, unit: 'ratio', smoothMs: 0),
          'head': _m('head', CoachSpecs.headTurn, unit: 'ratio', smoothMs: 0),
        },
        pattern: const CyclicPattern(metric: 'turn', targetIsLower: false, rest: 0.45, target: 1.25, hysteresis: 0.08, minRepMs: 700),
        guideGo: 'guide.rotate',
        guideBack: 'guide.center2',
      );

  /// Pozisyonu tutma (genel). [fn] null ise kadrajda kaldığı sürece süre işler.
  static MovementSpec hold(String id,
      {MetricFn? fn,
      double min = double.negativeInfinity,
      double max = double.infinity,
      CameraView view = CameraView.side,
      List<Lm> req = _legs,
      bool bilateral = false,
      bool lying = false,
      bool reachUp = false,
      double minBody = 0.12,
      String unit = 'deg',
      String startCue = 'startPosition',
      String getIn = 'guide.getInPos',
      List<FaultRule> faults = const [],
      Map<String, MetricDef> extra = const {}}) {
    final key = fn == null ? 'tracked' : 'h';
    return MovementSpec(
      id: id,
      view: view,
      required: req,
      bilateralRequired: bilateral,
      lying: lying,
      reachUp: reachUp,
      minBodyHeight: minBody,
      startCue: startCue,
      metrics: {key: _m(key, fn ?? tracked, unit: unit, smoothMs: 150), ...extra},
      pattern: fn == null ? const HoldPattern(metric: 'tracked', min: 0.5, max: 1.5, graceMs: 900) : HoldPattern(metric: key, min: min, max: max, graceMs: 900),
      faults: faults,
      guideGo: getIn,
    );
  }

  /// Hareketin sürdüğünü izleme (genel): [points] noktalarının gezdiği genişlik.
  static MovementSpec activity(String id, List<Lm> points,
          {double minRange = 0.12, int windowMs = 1000, CameraView view = CameraView.front, List<Lm> req = _legs, bool lying = false, Posture posture = Posture.any, String startCue = 'startPosition', double filterMs = 60, int idleMs = 2500}) =>
      MovementSpec(
        id: id,
        view: view,
        required: req,
        lying: lying,
        posture: posture,
        filterMs: filterMs,
        minBodyHeight: 0.12,
        startCue: startCue,
        metrics: {'signal': _m('signal', (f, c) => points.fold(0.0, (s, l) => s + f.p(l).y), unit: 'ratio', smoothMs: 0)},
        pattern: ActivityPattern(metric: 'signal', points: points, minRange: minRange, windowMs: windowMs, idleMs: idleMs),
      );

  // ───────────────────────── hareket → tanım ─────────────────────────

  static const _noLean = FaultRule(id: 'noLean', metric: 'lean', threshold: 10, minDurationMs: 500);
  static final _leanMetric = {'lean': _m('lean', trunkSideAbs, smoothMs: 150)};
  static final _hipOffMetric = {'hipOff': _m('hipOff', hipOff, unit: 'ratio', smoothMs: 150)};
  static final _hipXMetric = {'hipX': _m('hipX', hipX, unit: 'ratio', smoothMs: 0)};
  static const _wrists = [Lm.leftWrist, Lm.rightWrist];
  static const _ankles = [Lm.leftAnkle, Lm.rightAnkle];
  static const _shoulders = [Lm.leftShoulder, Lm.rightShoulder];
  static const _trunk = [Lm.leftShoulder, Lm.leftHip];

  /// Hareket kimliğinden tanıma. Nefes hareketleri yok (Mind'da).
  /// Telefonda doğrulanmamış deneme değerleri: yalnız [CoachTrial.on] iken
  /// [byExercise] yerine kullanılır.
  static final Map<String, MovementSpec> trial = {
    'wall_sit': hold('wall_sit', fn: kneeNear, min: 70, max: 150, getIn: 'guide.wallSit'),
  };

  static final Map<String, MovementSpec> byExercise = {
    for (final s in <MovementSpec>[
      // squat
      squat('box_squat', target: 125),
      squat('sumo_squat', target: 122),
      squat('tempo_squat'),
      squat('goblet_squat'),
      squat('dumbbell_sumo_squat', target: 122),
      squat('jump_squat', target: 125, faults: false, minRepMs: 250, filterMs: 40),
      // Yukarıda kalmak hata değil, kolay seçenek: "biraz daha in" uyarısı yok.
      // Kart yukarıda kalmaya izin verir ama 125°'nin üstü sayılmıyor, 150° ([trial])
      // telefonda doğrulanmadı: o zamana kadar normal sürümde süre sayacıyla yapılır.
      hold('wall_sit', fn: kneeNear, min: 70, max: 125, getIn: 'guide.wallSit'),
      // lunge
      lunge('split_squat'),
      lunge('reverse_lunge'),
      lunge('bulgarian_split_squat', target: 115, rearBent: true),
      lunge('dumbbell_reverse_lunge'),
      lunge('dumbbell_split_squat'),
      // Yana adımda gövde doğal olarak eğilir: "gövdeni dik tut" uyarısı yok.
      lunge('side_lunge', target: 125, view: CameraView.front, leanFault: false),
      // menteşe
      hinge('dumbbell_rdl'),
      hinge('barbell_rdl'),
      hinge('barbell_deadlift', target: 115, minKnee: 95),
      // Al ve bırak: iki eğilme bir tekrar.
      hinge('pick_up_hinge', target: 115, minKnee: 80, cyclesPerRep: 2),
      hinge('hip_hinge_drill', target: 135),
      hinge('single_leg_rdl', target: 125, bilateral: true),
      hinge('dumbbell_single_leg_rdl', target: 125, bilateral: true),
      alternate('standing_hip_extension', thighDiff,
          target: 18, rest: 7, view: CameraView.side, unit: 'deg', startCue: 'wallHands', partialCue: 'more.legBack', guide: 'guide.legBack', minRepMs: 400),
      // köprü
      bridge('glute_bridge'),
      bridge('single_leg_glute_bridge', target: 160),
      bridge('dumbbell_glute_bridge'),
      bridge('barbell_glute_bridge'),
      superman('superman'),
      // şınav ve itme
      pushUp('wall_push_up', target: 118, lineFault: false, wall: true),
      pushUp('incline_push_up', target: 118),
      pushUp('knee_push_up', knees: true),
      pushUp('push_up'),
      pushUp('decline_push_up'),
      pushUp('pike_push_up', target: 112, lineFault: false),
      pushUp('plank_to_push_up', target: 112, fromForearms: true),
      floorPress('dumbbell_floor_press'),
      floorPress('barbell_floor_press'),
      dip('chair_dip'),
      overhead('dumbbell_shoulder_press'),
      overhead('dumbbell_thruster', legs: true),
      // çekiş
      row('band_row', target: 105),
      row('seated_towel_row', target: 110),
      row('dumbbell_row', target: 118, hinged: true, oneArm: true),
      row('barbell_row', target: 118, hinged: true),
      proneRow('prone_elbow_row'),
      pullApart('band_pull_apart'),
      pullApart('dumbbell_reverse_fly', target: 3.2, bent: true),
      hold('towel_pull_apart', fn: wristsUp, min: -0.45, max: 1.3, view: CameraView.front, req: _arms, unit: 'ratio', startCue: 'armsForward', getIn: 'armsForward'),
      ytw('ytw_raise'),
      // kollar ve omuz
      armRaise('dumbbell_lateral_raise'),
      curl('dumbbell_biceps_curl'),
      curl('barbell_curl'),
      tricepsLying('dumbbell_lying_triceps_extension'),
      cyclic('wall_angel', wristsUp,
          rest: 0.42, target: 0.8, lower: false, req: _arms, reachUp: true, startCue: 'wallW', partialCue: 'more.press', go: 'guide.raise', back: 'guide.lowerSlow'),
      // baldır
      calfRaise('calf_raise'),
      calfRaise('dumbbell_calf_raise'),
      // core
      plank('plank'),
      plank('incline_plank'),
      plank('wall_plank', wall: true),
      // Anlatım dizlerin üstünde başlar; bacaklar uzatılınca da omuz–kalça–diz hattı aynıdır.
      plank('side_plank', side: true, knees: true),
      alternate('dead_bug', hipExtendDiff,
          target: 48, rest: 15, view: CameraView.side, lying: true, posture: Posture.flat, unit: 'deg', req: _full, startCue: 'lieKnees', partialCue: 'more.legOut', guide: 'guide.oppositeOut', minRepMs: 500),
      cyclic('leg_raise', hipNear,
          rest: 160, target: 115, lower: true, view: CameraView.side, lying: true, posture: Posture.flat, unit: 'deg', hysteresis: 5, minBody: _minLying,
          start: (m) => (m['v'] ?? 0) > 150, startCue: 'lieFlat', partialCue: 'more.legsUp', go: 'guide.legsUp', back: 'guide.lowerSlow'),
      // 55°: bacak kalça hizasına yakın uzanmalı; yarım uzanma sayılmaz (cihaz testi 2026-12-12: 45° ile fazla sayıyordu).
      alternate('bird_dog', hipExtendDiff,
          target: 55, rest: 20, view: CameraView.side, lying: true, posture: Posture.flat, unit: 'deg', req: _full, startCue: 'allFours', partialCue: 'more.legOut', guide: 'guide.oppositeOut', minRepMs: 600, minBody: 0.18),
      alternate('standing_bird_dog', thighDiff,
          target: 22, rest: 8, view: CameraView.side, unit: 'deg', req: _full, startCue: 'standTall', partialCue: 'more.legBack', guide: 'guide.oppositeOut', minRepMs: 400),
      alternate('shoulder_tap', wristLiftDiff,
          target: 0.6, rest: 0.2, view: CameraView.side, lying: true, posture: Posture.flat, req: _full, startCue: 'pushStart', partialCue: 'more.shoulder', guide: 'guide.tap', extra: _hipOffMetric, faults: _hipFaults),
      pressOut('pallof_press'),
      alternate('bicycle_crunch', hipFlexDiff,
          target: 40, rest: 15, view: CameraView.side, lying: true, posture: Posture.flat, unit: 'deg', startCue: 'lieKnees', partialCue: 'more.kneeChest', guide: 'guide.elbowKnee', filterMs: 50, minRepMs: 150),
      alternate('standing_side_crunch', kneeLiftDiff, target: 0.4, rest: 0.15, startCue: 'standTall', partialCue: 'more.knee', guide: 'guide.elbowKneeSide', minRepMs: 200),
      alternate('seated_march', kneeLiftDiff, target: 0.35, rest: 0.12, minBody: 0.2, startCue: 'sitTall', partialCue: 'more.knee', guide: 'guide.knees', filterMs: 50, minRepMs: 100),
      // kardiyo: süzgeç kısa, tepe törpülenmesin; hızlı adım "titreşim" sayılmasın
      alternate('march_in_place', kneeLiftDiff, target: 0.32, rest: 0.12, startCue: 'standTall', partialCue: 'more.knee', guide: 'guide.knees', filterMs: 40, minRepMs: 90),
      alternate('high_knees', kneeLiftDiff, target: 0.42, rest: 0.15, startCue: 'standTall', partialCue: 'more.knee', guide: 'guide.kneesFast', filterMs: 25, minRepMs: 60),
      alternate('standing_knee_drive', kneeLiftDiff,
          target: 0.45, rest: 0.18, reachUp: true, startCue: 'standTall', partialCue: 'more.knee', guide: 'guide.kneeToHands', filterMs: 50, minRepMs: 100),
      alternate('butt_kicks', kneeFlexDiff,
          target: 50, rest: 22, view: CameraView.side, unit: 'deg', startCue: 'standTall', partialCue: 'more.heelUp', guide: 'guide.heels', filterMs: 25, minRepMs: 60),
      cyclic('step_jack', jackOpen(armUp: 0.85, legSpread: 1.6),
          rest: 0.4, target: 0.95, lower: false, req: _full, reachUp: true, reachSide: true, minBody: _minFull, hysteresis: 0.05, minRepMs: 350, filterMs: 40,
          startCue: 'standTall', partialCue: 'more.jack', go: 'guide.jackOpen', back: 'guide.jackClose'),
      cyclic('jumping_jack', jackOpen(armUp: 0.85, legSpread: 1.7),
          rest: 0.4, target: 0.9, lower: false, req: _full, reachUp: true, reachSide: true, minBody: _minFull, hysteresis: 0.05, minRepMs: 250, filterMs: 25,
          startCue: 'standTall', partialCue: 'more.jack', go: 'guide.jackOpen', back: 'guide.jackClose'),
      alternate('incline_mountain_climber', hipFlexDiff,
          target: 50, rest: 18, view: CameraView.side, lying: true, posture: Posture.flat, unit: 'deg', req: _full, startCue: 'pushStart', partialCue: 'more.kneeChest', guide: 'guide.kneeChest', filterMs: 40, minRepMs: 90),
      alternate('mountain_climber', hipFlexDiff,
          target: 50, rest: 18, view: CameraView.side, lying: true, posture: Posture.flat, unit: 'deg', req: _full, startCue: 'pushStart', partialCue: 'more.kneeChest', guide: 'guide.kneeChest', filterMs: 25, minRepMs: 60),
      alternate('skater_step', hipShift,
          target: 0.5, rest: 0.2, calib: const ['hipX'], extra: _hipXMetric, viewWhileActive: false, travels: true, startCue: 'standMiddle', partialCue: 'more.wider', guide: 'guide.sideToSide', filterMs: 50),
      alternate('skater_jump', hipShift,
          target: 0.6, rest: 0.25, calib: const ['hipX'], extra: _hipXMetric, viewWhileActive: false, travels: true, startCue: 'standMiddle', partialCue: 'more.wider', guide: 'guide.sideToSide', filterMs: 40, minRepMs: 150),
      // Yandan bacak açma derinliğe gider, görünmez: ölçü zıplarken kalçanın ve ayakların kıpırdamasıdır.
      activity('plank_jack', const [Lm.leftAnkle, Lm.rightAnkle, Lm.leftKnee, Lm.rightKnee], minRange: 0.09, view: CameraView.side, lying: true, posture: Posture.flat, startCue: 'pushStart'),
      activity('shadow_boxing', _wrists, minRange: 0.16, req: _arms, filterMs: 30),
      activity('fast_feet', const [Lm.leftKnee, Lm.rightKnee, Lm.leftAnkle, Lm.rightAnkle], minRange: 0.1, filterMs: 20),
      burpee('step_back_burpee'),
      burpee('burpee'),
      // taşıma ve fonksiyonel
      alternate('farmer_carry_march', kneeLiftDiff,
          target: 0.22, rest: 0.09, extra: _leanMetric, faults: const [_noLean], startCue: 'standTall', partialCue: 'more.knee', guide: 'guide.knees', filterMs: 50, minRepMs: 100),
      alternate('dumbbell_suitcase_carry', kneeLiftDiff,
          target: 0.2, rest: 0.08, extra: _leanMetric, faults: const [_noLean], startCue: 'standTall', partialCue: 'more.knee', guide: 'guide.knees', filterMs: 50, minRepMs: 100),
      getUp('floor_to_stand'),
      // denge
      hold('single_leg_stand', fn: footLift, min: 0.05, view: CameraView.front, bilateral: true, unit: 'ratio', extra: _leanMetric, faults: const [_noLean], getIn: 'guide.oneFoot'),
      hold('tandem_stance', fn: feetInLine, max: 0.75, view: CameraView.front, bilateral: true, unit: 'ratio', extra: _leanMetric, faults: const [_noLean], getIn: 'guide.feetInLine'),
      activity('heel_toe_walk', _ankles, minRange: 0.08, windowMs: 1600, filterMs: 90),
      activity('clock_reach', const [Lm.leftKnee, Lm.rightKnee, Lm.leftAnkle, Lm.rightAnkle], minRange: 0.09, windowMs: 2500, filterMs: 90, idleMs: 4000),
      // mobilite
      alternate('neck_rotation', headTurnFromStart,
          target: 0.5, rest: 0.2, calib: const ['head'], extra: {'head': _m('head', CoachSpecs.headTurn, unit: 'ratio', smoothMs: 0)}, req: _head, minBody: 0.05, viewWhileActive: false, startCue: 'headStraight', partialCue: 'more.turn', guide: 'guide.turnHead', minRepMs: 400),
      cyclic('chin_tuck', earForward, rest: -0.01, target: -0.04, lower: true, view: CameraView.side, req: _head, hysteresis: 0.008,
          calib: const ['earFwd'], extra: {'earFwd': _m('earFwd', earFwdRaw, unit: 'ratio', smoothMs: 0)}, go: 'guide.chinIn', back: 'guide.release'),
      // Kürek kemikleri 3–4 cm oynar: tek kamerayla ölçülmez, yalnız kadrajda olduğu izlenir.
      hold('scapular_retraction', view: CameraView.front, req: _trunk, getIn: 'guide.keepGoing'),
      trunkRotation('seated_thoracic_rotation', startCue: 'sitTall'),
      trunkRotation('standing_trunk_rotation', startCue: 'standTall'),
      activity('open_book', _wrists, view: CameraView.side, lying: true, posture: Posture.flat, req: _trunk, startCue: 'lieSide', idleMs: 4000),
      // Bir tekrar = yuvarla + aç. Yalnız yuvarlanma (baş aşağı) sayılır; ikisi ayrı sayılırsa set yarıda biterdi.
      cyclic('cat_cow', headUp, rest: -0.07, target: -0.17, lower: true, view: CameraView.side, lying: true, posture: Posture.flat, req: _trunk, hysteresis: 0.02, startCue: 'allFours', partialCue: 'more.round',
          calib: const ['headUpRaw'], extra: {'headUpRaw': _m('headUpRaw', headUpRaw, unit: 'ratio', smoothMs: 0)}, go: 'guide.roundBack', back: 'guide.openChest'),
      cyclic('seated_cat_cow', headUp, rest: -0.06, target: -0.15, lower: true, view: CameraView.side, req: _trunk, hysteresis: 0.02, startCue: 'sitTall', partialCue: 'more.round',
          calib: const ['headUpRaw'], extra: {'headUpRaw': _m('headUpRaw', headUpRaw, unit: 'ratio', smoothMs: 0)}, go: 'guide.roundBack', back: 'guide.openChest'),
      activity('thoracic_extension_chair', const [Lm.leftShoulder, Lm.rightShoulder, Lm.nose], view: CameraView.side, req: _trunk, startCue: 'sitTall', idleMs: 4000),
      activity('hip_circles', const [Lm.leftKnee, Lm.rightKnee], startCue: 'standTall'),
      activity('pelvic_tilt', const [Lm.leftHip, Lm.rightHip], minRange: 0.06, windowMs: 2500, filterMs: 140, idleMs: 5000, view: CameraView.side, lying: true),
      activity('standing_pelvic_tilt', const [Lm.leftHip, Lm.rightHip], minRange: 0.06, windowMs: 2500, filterMs: 140, idleMs: 5000, view: CameraView.side),
      activity('shoulder_roll', _shoulders, minRange: 0.06, windowMs: 1800, filterMs: 140, req: _trunk, idleMs: 3500),
      activity('arm_circles', _wrists, req: _arms),
      activity('ankle_circles', _ankles, minRange: 0.06, windowMs: 1800, filterMs: 140, idleMs: 4000),
      // Bilek kıvırma ölçülemeyecek kadar küçük: yalnız kolların uzatılmış olduğu izlenir.
      hold('wrist_mobility', view: CameraView.front, req: _trunk, getIn: 'guide.keepGoing'),
      // esneme (tutuş)
      hold('doorway_chest_stretch', req: _trunk),
      hold('upper_trap_stretch', fn: (f, c) => CoachSpecs.neckTilt(f, c).abs(), min: 12, view: CameraView.front, req: _head, minBody: 0.05, startCue: 'headStraight'),
      hold('hamstring_stretch', fn: hipNear, max: 125, lying: true),
      hold('hip_flexor_stretch', fn: kneeNear, max: 125),
      hold('figure_four_stretch', req: _trunk),
      hold('childs_pose', fn: hipNear, max: 75, lying: true, req: const [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee]),
      hold('standing_quad_stretch', fn: kneeMin, max: 85),
      hold('calf_stretch'),
      hold('side_bend_stretch', fn: trunkSideAbs, min: 9, view: CameraView.front, req: _trunk, reachUp: true),
      hold('seated_forward_fold', fn: hipNear, max: 85, lying: true),
    ])
      s.id: s,
  };
}
