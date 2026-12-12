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
  static double _kneeLift(PoseFrame f, BodySide s) {
    final hip = f.p(sideLm(s, Lm.leftHip)), knee = f.p(sideLm(s, Lm.leftKnee));
    final thigh = Geo.dist(hip, knee).clamp(1e-4, 10.0);
    return (hip.y - knee.y) / thigh;
  }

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

  /// Dizlerin üstünde şınav/plank için omuz-kalça-diz hattı.
  static double bodyLineKnee(PoseFrame f, MetricContext c) => hipNear(f, c);

  static double trunkLean(PoseFrame f, MetricContext c) => Geo.angleFromVertical(f.p(_s(c, Lm.leftHip)), f.p(_s(c, Lm.leftShoulder)));

  /// Yandan: üst kolun dikeyden sapması (dirsek öne kaçıyor mu).
  static double upperArmDrift(PoseFrame f, MetricContext c) => Geo.angleFromVertical(f.p(_s(c, Lm.leftShoulder)), f.p(_s(c, Lm.leftElbow)));

  /// Önden: bileklerin omuz hizasından yüksekliği, gövde boyuyla (omuz hizası 0, baş üstü ≈ 1).
  static double wristsUp(PoseFrame f, MetricContext c) {
    final sh = _mid(f, Lm.leftShoulder, Lm.rightShoulder).y;
    final w = (f.p(Lm.leftWrist).y + f.p(Lm.rightWrist).y) / 2;
    return (sh - w) / torso(f);
  }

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

  /// Önden: gövde dönüşü; omuz genişliği / kalça genişliği, kalibrasyona göre (1 = düz).
  static double shoulderTurn(PoseFrame f, MetricContext c) => (shoulderWidth(f) / hipWidth(f)) / c.base('shRatio', shoulderWidth(f) / hipWidth(f));
  static double shRatio(PoseFrame f, MetricContext c) => shoulderWidth(f) / hipWidth(f);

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

  /// Hareket sinyalleri: noktaların konum toplamı (hızı dedektör ölçer).
  static double _sum(PoseFrame f, List<Lm> ls) => ls.fold(0.0, (s, l) => s + f.p(l).x + f.p(l).y);
  static double wristsSignal(PoseFrame f, MetricContext c) => _sum(f, const [Lm.leftWrist, Lm.rightWrist]);
  static double anklesSignal(PoseFrame f, MetricContext c) => _sum(f, const [Lm.leftAnkle, Lm.rightAnkle]);
  static double shouldersSignal(PoseFrame f, MetricContext c) => _sum(f, const [Lm.leftShoulder, Lm.rightShoulder]) * 2;
  static double hipsSignal(PoseFrame f, MetricContext c) => _sum(f, const [Lm.leftHip, Lm.rightHip]) * 2;
  static double wholeSignal(PoseFrame f, MetricContext c) =>
      _sum(f, const [Lm.leftWrist, Lm.rightWrist, Lm.leftAnkle, Lm.rightAnkle, Lm.leftKnee, Lm.rightKnee]);

  // ───────────────────────── ortak parçalar ─────────────────────────

  static const _legs = [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle];
  static const _arms = [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist, Lm.leftHip];
  static const _full = [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle];
  static const _head = [Lm.nose, Lm.leftEar, Lm.leftShoulder];

  static bool _front(PoseFrame f, BodySide s) => CoachSpecs.facingFront(f, s);
  static bool _side(PoseFrame f, BodySide s) => CoachSpecs.facingSide(f, s);

  static MetricDef _m(String id, MetricFn fn, {String unit = 'deg', double smoothMs = 60}) => MetricDef(id, fn, unit: unit, smoothMs: smoothMs);

  static const _bodyLineFault = FaultRule(id: 'bodyLine', metric: 'line', threshold: 158, above: false, minDurationMs: 500, severity: 3);

  // ───────────────────────── aileler ─────────────────────────

  /// Squat ailesi (yandan): diz açısı.
  static MovementSpec squat(String id, {double target = 120, double rest = 158, bool faults = true}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        viewCheck: _side,
        calibrationMetrics: const ['knee', 'heelY', 'footLength'],
        startPosition: (m) => (m['knee'] ?? 0) > rest - 3,
        startCue: 'standTall',
        metrics: {
          'knee': const MetricDef('knee', CoachSpecs.kneeAngle),
          'trunkVsTibia': const MetricDef('trunkVsTibia', CoachSpecs.trunkMinusTibia, smoothMs: 120),
          'heelY': const MetricDef('heelY', CoachSpecs.heelY, unit: 'ratio', needs: [Lm.leftHeel, Lm.rightHeel], minVisibility: 0.0),
          'footLength': const MetricDef('footLength', CoachSpecs.footLength, unit: 'ratio', smoothMs: 0),
          'heelRise': const MetricDef('heelRise', CoachSpecs.heelRise, unit: 'ratio', smoothMs: 120),
        },
        pattern: CyclicPattern(metric: 'knee', targetIsLower: true, rest: rest, target: target, hysteresis: 5, minRepMs: 700),
        faults: faults
            ? const [
                FaultRule(id: 'chestUp', metric: 'trunkVsTibia', threshold: 22, phases: {'atTarget', 'returning'}, minDurationMs: 300),
                FaultRule(id: 'heelsDown', metric: 'heelRise', threshold: 0.18, phases: {'toTarget', 'atTarget'}, minDurationMs: 300, lowConfidence: true),
              ]
            : const [],
        romMetric: 'knee',
        romTransform: (v) => 180 - v,
        romLabelKey: 'kneeFlexion',
      );

  /// Lunge ailesi (yandan): bükülen dizin açısı (iki dizin küçüğü); gövde dik.
  static MovementSpec lunge(String id, {double target = 112, CameraView view = CameraView.side}) => MovementSpec(
        id: id,
        view: view,
        required: _legs,
        bilateralRequired: true,
        viewCheck: view == CameraView.side ? null : _front,
        startPosition: (m) => (m['knee'] ?? 0) > 150,
        startCue: 'standTall',
        metrics: {
          'knee': _m('knee', kneeMin),
          'trunk': _m('trunk', view == CameraView.side ? trunkLean : trunkSideAbs, smoothMs: 120),
        },
        pattern: CyclicPattern(metric: 'knee', targetIsLower: true, rest: 152, target: target, hysteresis: 5, minRepMs: 700),
        faults: const [FaultRule(id: 'torsoUpright', metric: 'trunk', threshold: 25, phases: {'atTarget', 'returning'}, minDurationMs: 300)],
        romMetric: 'knee',
        romTransform: (v) => 180 - v,
        romLabelKey: 'kneeFlexion',
      );

  /// Kalça menteşesi (yandan): kalça açısı küçülür; diz fazla bükülürse squat'a dönmüştür.
  static MovementSpec hinge(String id, {double target = 125, double minKnee = 130, bool bilateral = false}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        bilateralRequired: bilateral,
        viewCheck: _side,
        startPosition: (m) => (m['hip'] ?? 0) > 155,
        startCue: 'standTall',
        metrics: {
          'hip': _m('hip', bilateral ? hipMin : hipNear),
          'knee': _m('knee', kneeNear),
        },
        pattern: CyclicPattern(metric: 'hip', targetIsLower: true, rest: 155, target: target, hysteresis: 5, minRepMs: 800),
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
        minBodyHeight: 0.3,
        startPosition: (m) => (m['hip'] ?? 180) < 150,
        startCue: 'lieBridge',
        metrics: {'hip': _m('hip', hipNear)},
        pattern: CyclicPattern(metric: 'hip', targetIsLower: false, rest: 148, target: target, hysteresis: 4, minRepMs: 800),
        romMetric: 'hip',
        romLabelKey: 'hipExtension',
        guideGo: 'guide.hipsUp',
        guideBack: 'guide.hipsDown',
      );

  /// Şınav ailesi (yandan): dirsek açısı; vücut hattı düz kalmalı.
  static MovementSpec pushUp(String id, {double target = 105, bool knees = false, bool lineFault = true, bool lying = true}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: knees ? const [Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist, Lm.leftHip, Lm.leftKnee] : _full,
        lying: lying,
        minBodyHeight: 0.3,
        startPosition: (m) => (m['elbow'] ?? 0) > 145,
        startCue: 'armsStraight',
        metrics: {
          'elbow': _m('elbow', elbowMin),
          'line': _m('line', knees ? bodyLineKnee : bodyLine, smoothMs: 120),
        },
        pattern: CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 148, target: target, hysteresis: 5, minRepMs: 700),
        faults: lineFault ? const [_bodyLineFault] : const [],
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
      );

  /// Yatarak pres (yandan): dirsek açısı.
  static MovementSpec floorPress(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        lying: true,
        minBodyHeight: 0.25,
        startPosition: (m) => (m['elbow'] ?? 0) > 145,
        startCue: 'armsStraight',
        metrics: {'elbow': _m('elbow', elbowMin)},
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 150, target: 105, hysteresis: 5, minRepMs: 700),
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
      );

  /// Gövdenin (omuz → ayak bileği, dizde diz) dikeyden açısı: ayakta ≈ 0°, yerde ≈ 90°.
  static double _bodyTilt(PoseFrame f, MetricContext c, {bool knees = false}) {
    final a = f.p(_s(c, Lm.leftShoulder)), b = f.p(_s(c, knees ? Lm.leftKnee : Lm.leftAnkle));
    return math.atan2((a.x - b.x).abs(), (a.y - b.y).abs()) * 180 / math.pi;
  }

  /// Yerde yapılan plank'te vücut hattı yalnız gövde yatayken ölçülür; ayakta
  /// dik duran kişinin düz hattı plank sayılmaz (cihaz testi 2026-12-12).
  static MetricFn _plankLine({required bool knees, required bool lying}) => (f, c) {
        if (lying && _bodyTilt(f, c, knees: knees) < 35) return 0; // sandalyede plank ≈ 45-60°
        return knees ? bodyLineKnee(f, c) : bodyLine(f, c);
      };

  /// Plank ailesi (yandan, tutuş): vücut hattı düz.
  /// Kalibrasyon ancak plank pozisyonunda başlar: koç önce "plank pozisyonuna geç"
  /// der, pozisyon alınınca "birkaç saniye hareketsiz kal".
  static MovementSpec plank(String id, {bool knees = false, bool lying = true, CameraView view = CameraView.side}) => MovementSpec(
        id: id,
        view: view,
        required: knees ? const [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee] : _legs,
        lying: lying,
        minBodyHeight: 0.3,
        startPosition: (m) => (m['line'] ?? 0) >= 150,
        startCue: 'plankStart',
        metrics: {'line': _m('line', _plankLine(knees: knees, lying: lying), smoothMs: 150)},
        // Tutuş 150°'de kesilir; 158° altı "vücudu düz tut" uyarısıdır. Eşik
        // ikisinde aynıyken ML Kit'in ±5° oynaması sayacı sürekli durduruyordu
        // (cihaz testi 2026-12-12).
        pattern: const HoldPattern(metric: 'line', min: 150, graceMs: 900),
        faults: const [_bodyLineFault],
      );

  /// Çekiş (yandan): dirsek bükülür.
  static MovementSpec row(String id, {double target = 100, bool hinged = false}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        startPosition: (m) => (m['elbow'] ?? 0) > 140,
        startCue: 'armsStraight',
        metrics: {
          'elbow': _m('elbow', elbowMin),
          'trunk': _m('trunk', trunkLean, smoothMs: 150),
        },
        pattern: CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 145, target: target, hysteresis: 5, minRepMs: 700),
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
        startPosition: (m) => (m['elbow'] ?? 0) > 140,
        startCue: 'armsStraight',
        metrics: {
          'elbow': _m('elbow', elbowNear),
          'drift': _m('drift', upperArmDrift, smoothMs: 120),
        },
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 140, target: 70, hysteresis: 6, minRepMs: 700),
        faults: const [FaultRule(id: 'elbowsStill', metric: 'drift', threshold: 30, minDurationMs: 400)],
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
        minBodyHeight: 0.25,
        startPosition: (m) => (m['elbow'] ?? 0) > 145,
        startCue: 'armsStraight',
        metrics: {'elbow': _m('elbow', elbowNear)},
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 150, target: 100, hysteresis: 5, minRepMs: 700),
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
      );

  /// Dips (yandan): dirsek bükülür.
  static MovementSpec dip(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        startPosition: (m) => (m['elbow'] ?? 0) > 145,
        startCue: 'armsStraight',
        metrics: {'elbow': _m('elbow', elbowMin)},
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: true, rest: 150, target: 105, hysteresis: 5, minRepMs: 700),
        romMetric: 'elbow',
        romTransform: (v) => 180 - v,
        romLabelKey: 'elbowFlexion',
      );

  /// Baş üstüne itme (önden): bilekler omuz hizasından yukarı.
  static MovementSpec overhead(String id, {double target = 0.7, double rest = 0.2}) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _arms,
        viewCheck: _front,
        calibrationMetrics: const ['earShoulder'],
        metrics: {
          'up': _m('up', wristsUp, unit: 'ratio'),
          'shrug': _m('shrug', shoulderShrug, unit: 'ratio', smoothMs: 120),
          'earShoulder': _m('earShoulder', earShoulder, unit: 'ratio', smoothMs: 0),
          'lean': _m('lean', trunkSideAbs, smoothMs: 150),
        },
        pattern: CyclicPattern(metric: 'up', targetIsLower: false, rest: rest, target: target, hysteresis: 0.05, minRepMs: 700),
        faults: const [FaultRule(id: 'noLean', metric: 'lean', threshold: 10, minDurationMs: 500)],
        romMetric: 'up',
        romLabelKey: 'reach',
        guideGo: 'guide.press',
        guideBack: 'guide.lowerSlow',
      );

  /// Kolları yana/öne kaldırma (önden): kalça-omuz-dirsek açısı.
  static MovementSpec armRaise(String id, {double target = 75, double rest = 30, double? maxSafe = 105}) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _arms,
        viewCheck: _front,
        calibrationMetrics: const ['earShoulder'],
        metrics: {
          'raise': _m('raise', armRaiseMean),
          'shrug': _m('shrug', shoulderShrug, unit: 'ratio', smoothMs: 120),
          'earShoulder': _m('earShoulder', earShoulder, unit: 'ratio', smoothMs: 0),
        },
        pattern: CyclicPattern(metric: 'raise', targetIsLower: false, rest: rest, target: target, hysteresis: 5, minRepMs: 700),
        faults: [
          const FaultRule(id: 'shoulderHike', metric: 'shrug', threshold: 0.08, phases: {'atTarget', 'toTarget'}, minDurationMs: 400),
          if (maxSafe != null) FaultRule(id: 'noHigher', metric: 'raise', threshold: maxSafe, minDurationMs: 300),
        ],
        romMetric: 'raise',
        romLabelKey: 'shoulderRaise',
        guideGo: 'guide.raise',
        guideBack: 'guide.lowerSlow',
      );

  /// Kolları açma (önden): bilekler arası mesafe.
  static MovementSpec pullApart(String id, {double target = 1.7, double rest = 1.25}) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _arms,
        viewCheck: _front,
        metrics: {'spread': _m('spread', wristSpread, unit: 'ratio')},
        pattern: CyclicPattern(metric: 'spread', targetIsLower: false, rest: rest, target: target, hysteresis: 0.06, minRepMs: 700),
        romMetric: 'spread',
        romLabelKey: 'reach',
        guideGo: 'guide.open',
        guideBack: 'guide.release',
      );

  /// Kollar öne itme (önden, Pallof): dirsek açılır.
  static MovementSpec pressOut(String id) => MovementSpec(
        id: id,
        view: CameraView.front,
        required: _arms,
        viewCheck: _front,
        metrics: {
          'elbow': _m('elbow', elbowMean),
          'lean': _m('lean', trunkSideAbs, smoothMs: 150),
        },
        pattern: const CyclicPattern(metric: 'elbow', targetIsLower: false, rest: 110, target: 150, hysteresis: 5, minRepMs: 800),
        faults: const [FaultRule(id: 'noLean', metric: 'lean', threshold: 8, minDurationMs: 500)],
        guideGo: 'guide.press',
        guideBack: 'guide.release',
      );

  /// Yüzüstü dirsek kaldırma (yandan).
  static MovementSpec proneRow(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _arms,
        lying: true,
        minBodyHeight: 0.25,
        metrics: {'lift': _m('lift', elbowLift, unit: 'ratio')},
        pattern: const CyclicPattern(metric: 'lift', targetIsLower: false, rest: 0.03, target: 0.12, hysteresis: 0.02, minRepMs: 700),
        guideGo: 'guide.pull',
        guideBack: 'guide.release',
      );

  /// Superman (yandan, yüzüstü): omuz-kalça-ayak hattı kavislenir.
  static MovementSpec superman(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        lying: true,
        minBodyHeight: 0.3,
        metrics: {'line': _m('line', bodyLine, smoothMs: 100)},
        pattern: const CyclicPattern(metric: 'line', targetIsLower: true, rest: 173, target: 163, hysteresis: 2, minRepMs: 800),
        guideGo: 'guide.lift',
        guideBack: 'guide.lowerSlow',
      );

  /// Parmak ucunda yükselme (yandan): ayak bileği yükselir.
  static MovementSpec calfRaise(String id) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        viewCheck: _side,
        calibrationMetrics: const ['ankleY'],
        metrics: {
          'ankleY': _m('ankleY', ankleY, unit: 'ratio', smoothMs: 0),
          'rise': _m('rise', ankleRise, unit: 'ratio', smoothMs: 80),
        },
        pattern: const CyclicPattern(metric: 'rise', targetIsLower: false, rest: 0.012, target: 0.035, hysteresis: 0.005, minRepMs: 600),
        guideGo: 'guide.rise',
        guideBack: 'guide.lowerSlow',
      );

  /// Ayağa kalkış / burpee (yandan): kalça yüksekliği.
  static MovementSpec getUp(String id, {bool countOnStand = false}) => MovementSpec(
        id: id,
        view: CameraView.side,
        required: _legs,
        metrics: {'height': _m('height', hipHeight, unit: 'ratio', smoothMs: 80)},
        pattern: countOnStand
            ? const CyclicPattern(metric: 'height', targetIsLower: false, rest: 0.45, target: 0.85, hysteresis: 0.05, countOnTarget: true, minRepMs: 1200, maxRepMs: 30000)
            : const CyclicPattern(metric: 'height', targetIsLower: true, rest: 0.78, target: 0.4, hysteresis: 0.05, minRepMs: 1000, maxRepMs: 20000),
        guideGo: countOnStand ? 'guide.standUp' : 'guide.down',
        guideBack: countOnStand ? 'guide.down' : 'guide.standUp',
      );

  /// İki yana sırayla tekrar (genel).
  static MovementSpec alternate(String id, MetricFn fn,
      {required double target,
      required double rest,
      CameraView view = CameraView.front,
      List<Lm> req = _legs,
      bool lying = false,
      String unit = 'ratio',
      List<FaultRule> faults = const [],
      Map<String, MetricDef> extra = const {},
      List<String> calib = const [],
      int minRepMs = 250}) =>
      MovementSpec(
        id: id,
        view: view,
        required: req,
        bilateralRequired: true,
        lying: lying,
        minBodyHeight: lying ? 0.25 : 0.35,
        viewCheck: view == CameraView.front && !lying ? _front : null,
        calibrationMetrics: calib,
        metrics: {'alt': _m('alt', fn, unit: unit, smoothMs: 60), ...extra},
        pattern: AlternatingCyclicPattern(metric: 'alt', rest: rest, target: target, minRepMs: minRepMs),
        faults: faults,
        guideGo: 'guide.alternate',
        guideBack: 'guide.alternate',
      );

  /// Tek yönlü tekrar (genel).
  static MovementSpec cyclic(String id, MetricFn fn,
      {required double rest,
      required double target,
      required bool lower,
      CameraView view = CameraView.front,
      List<Lm> req = _legs,
      bool lying = false,
      String unit = 'ratio',
      double hysteresis = 0.04,
      List<String> calib = const [],
      Map<String, MetricDef> extra = const {},
      String go = 'guide.down',
      String back = 'guide.up'}) =>
      MovementSpec(
        id: id,
        view: view,
        required: req,
        lying: lying,
        minBodyHeight: lying ? 0.25 : 0.12,
        viewCheck: view == CameraView.front && !lying ? _front : null,
        calibrationMetrics: calib,
        metrics: {'v': _m('v', fn, unit: unit, smoothMs: 80), ...extra},
        pattern: CyclicPattern(metric: 'v', targetIsLower: lower, rest: rest, target: target, hysteresis: hysteresis, minRepMs: 700),
        guideGo: go,
        guideBack: back,
      );

  /// Pozisyonu tutma (genel). [fn] null ise kadrajda kaldığı sürece süre işler.
  static MovementSpec hold(String id,
      {MetricFn? fn,
      double min = double.negativeInfinity,
      double max = double.infinity,
      CameraView view = CameraView.side,
      List<Lm> req = _legs,
      bool lying = false,
      String unit = 'deg',
      List<FaultRule> faults = const [],
      Map<String, MetricDef> extra = const {}}) {
    final key = fn == null ? 'tracked' : 'h';
    return MovementSpec(
      id: id,
      view: view,
      required: req,
      lying: lying,
      minBodyHeight: lying ? 0.25 : 0.12,
      metrics: {key: _m(key, fn ?? tracked, unit: unit, smoothMs: 150), ...extra},
      pattern: fn == null ? const HoldPattern(metric: 'tracked', min: 0.5, max: 1.5, graceMs: 900) : HoldPattern(metric: key, min: min, max: max, graceMs: 900),
      faults: faults,
    );
  }

  /// Hareketin sürdüğünü izleme (genel).
  static MovementSpec activity(String id, MetricFn signal,
      {double minSpeed = 0.15, CameraView view = CameraView.front, List<Lm> req = _full, bool lying = false}) =>
      MovementSpec(
        id: id,
        view: view,
        required: req,
        lying: lying,
        minBodyHeight: lying ? 0.25 : 0.12,
        metrics: {'signal': _m('signal', signal, unit: 'ratio', smoothMs: 40)},
        pattern: ActivityPattern(metric: 'signal', minSpeed: minSpeed),
      );

  // ───────────────────────── hareket → tanım ─────────────────────────

  static const _noLean = FaultRule(id: 'noLean', metric: 'lean', threshold: 10, minDurationMs: 500);
  static final _leanMetric = {'lean': _m('lean', trunkSideAbs, smoothMs: 150)};
  static final _lineMetric = {'line': _m('line', bodyLine, smoothMs: 150)};

  /// Hareket kimliğinden tanıma. Nefes hareketleri yok (Mind'da).
  static final Map<String, MovementSpec> byExercise = {
    for (final s in <MovementSpec>[
      // squat
      squat('box_squat', target: 125),
      squat('sumo_squat', target: 118),
      squat('tempo_squat'),
      squat('goblet_squat'),
      squat('dumbbell_sumo_squat', target: 118),
      squat('jump_squat', target: 125, faults: false),
      hold('wall_sit', fn: kneeNear, min: 70, max: 118, req: _legs),
      // lunge
      lunge('split_squat'),
      lunge('reverse_lunge'),
      lunge('bulgarian_split_squat', target: 105),
      lunge('dumbbell_reverse_lunge'),
      lunge('dumbbell_split_squat'),
      lunge('side_lunge', target: 120, view: CameraView.front),
      // menteşe
      hinge('dumbbell_rdl'),
      hinge('barbell_rdl'),
      hinge('barbell_deadlift', target: 115, minKnee: 105),
      hinge('pick_up_hinge', target: 110, minKnee: 95),
      hinge('hip_hinge_drill', target: 130),
      hinge('single_leg_rdl', target: 120, bilateral: true),
      hinge('dumbbell_single_leg_rdl', target: 120, bilateral: true),
      alternate('standing_hip_extension', thighDiff, target: 18, rest: 7, view: CameraView.side, unit: 'deg'),
      // köprü
      bridge('glute_bridge'),
      bridge('single_leg_glute_bridge', target: 158),
      bridge('dumbbell_glute_bridge'),
      bridge('barbell_glute_bridge'),
      superman('superman'),
      // şınav ve itme
      pushUp('wall_push_up', target: 115, lineFault: false, lying: false),
      pushUp('incline_push_up', target: 110),
      pushUp('knee_push_up', knees: true),
      pushUp('push_up'),
      pushUp('decline_push_up'),
      pushUp('pike_push_up', target: 110, lineFault: false),
      pushUp('plank_to_push_up', target: 110),
      floorPress('dumbbell_floor_press'),
      floorPress('barbell_floor_press'),
      dip('chair_dip'),
      overhead('dumbbell_shoulder_press'),
      overhead('dumbbell_thruster', rest: 0.1),
      // çekiş
      row('band_row'),
      row('seated_towel_row'),
      row('dumbbell_row', hinged: true),
      row('barbell_row', hinged: true),
      proneRow('prone_elbow_row'),
      pullApart('band_pull_apart'),
      pullApart('dumbbell_reverse_fly', target: 1.8, rest: 1.1),
      hold('towel_pull_apart', fn: wristsUp, min: -0.35, max: 0.45, view: CameraView.front, req: _arms, unit: 'ratio'),
      armRaise('ytw_raise', target: 95, rest: 40, maxSafe: null),
      // kollar ve omuz
      armRaise('dumbbell_lateral_raise'),
      curl('dumbbell_biceps_curl'),
      curl('barbell_curl'),
      tricepsLying('dumbbell_lying_triceps_extension'),
      cyclic('wall_angel', wristsUp, rest: 0.35, target: 0.75, lower: false, req: _arms, go: 'guide.raise', back: 'guide.lowerSlow'),
      // baldır
      calfRaise('calf_raise'),
      calfRaise('dumbbell_calf_raise'),
      // core
      plank('plank'),
      plank('incline_plank'),
      plank('wall_plank', lying: false),
      plank('side_plank', view: CameraView.front),
      alternate('dead_bug', hipExtendDiff, target: 35, rest: 12, view: CameraView.side, lying: true, unit: 'deg', req: _full),
      cyclic('leg_raise', hipNear, rest: 165, target: 115, lower: true, view: CameraView.side, lying: true, unit: 'deg', hysteresis: 5, go: 'guide.legsUp', back: 'guide.lowerSlow'),
      // 55°: bacak kalça hizasına yakın uzanmalı; yarım uzanma sayılmaz (cihaz testi 2026-12-12: 45° ile fazla sayıyordu).
      alternate('bird_dog', hipExtendDiff, target: 55, rest: 20, view: CameraView.side, lying: true, unit: 'deg', req: _full, minRepMs: 600),
      alternate('standing_bird_dog', thighDiff, target: 22, rest: 8, view: CameraView.side, unit: 'deg', req: _full),
      alternate('shoulder_tap', wristLiftDiff, target: 0.15, rest: 0.06, view: CameraView.side, lying: true, req: _full,
          extra: _lineMetric, faults: const [_bodyLineFault]),
      pressOut('pallof_press'),
      alternate('bicycle_crunch', hipFlexDiff, target: 40, rest: 15, view: CameraView.side, lying: true, unit: 'deg'),
      alternate('standing_side_crunch', kneeLiftDiff, target: 0.45, rest: 0.18),
      alternate('seated_march', kneeLiftDiff, target: 0.18, rest: 0.07),
      // kardiyo
      alternate('march_in_place', kneeLiftDiff, target: 0.4, rest: 0.15),
      alternate('high_knees', kneeLiftDiff, target: 0.6, rest: 0.2),
      alternate('standing_knee_drive', kneeLiftDiff, target: 0.5, rest: 0.18),
      alternate('butt_kicks', kneeFlexDiff, target: 60, rest: 25, view: CameraView.side, unit: 'deg'),
      cyclic('step_jack', jackOpen(armUp: 0.7, legSpread: 1.5), rest: 0.4, target: 1.0, lower: false, req: _full, hysteresis: 0.05, go: 'guide.jackOpen', back: 'guide.jackClose'),
      cyclic('jumping_jack', jackOpen(armUp: 0.75, legSpread: 1.6), rest: 0.4, target: 1.0, lower: false, req: _full, hysteresis: 0.05, go: 'guide.jackOpen', back: 'guide.jackClose'),
      alternate('incline_mountain_climber', hipFlexDiff, target: 40, rest: 15, view: CameraView.side, lying: true, unit: 'deg', req: _full),
      alternate('mountain_climber', hipFlexDiff, target: 45, rest: 15, view: CameraView.side, lying: true, unit: 'deg', req: _full),
      alternate('skater_step', hipShift, target: 0.5, rest: 0.2, calib: const ['hipX'], extra: {'hipX': _m('hipX', hipX, unit: 'ratio', smoothMs: 0)}),
      alternate('skater_jump', hipShift, target: 0.7, rest: 0.25, calib: const ['hipX'], extra: {'hipX': _m('hipX', hipX, unit: 'ratio', smoothMs: 0)}),
      activity('plank_jack', anklesSignal, view: CameraView.side, lying: true),
      activity('shadow_boxing', wristsSignal, minSpeed: 0.25),
      activity('fast_feet', anklesSignal, minSpeed: 0.2),
      getUp('step_back_burpee'),
      getUp('burpee'),
      // taşıma ve fonksiyonel
      alternate('farmer_carry_march', kneeLiftDiff, target: 0.3, rest: 0.12, extra: _leanMetric, faults: const [_noLean]),
      alternate('dumbbell_suitcase_carry', kneeLiftDiff, target: 0.3, rest: 0.12, extra: _leanMetric, faults: const [_noLean]),
      getUp('floor_to_stand', countOnStand: true),
      // denge
      hold('single_leg_stand', fn: footLift, min: 0.06, view: CameraView.front, unit: 'ratio', extra: _leanMetric, faults: const [_noLean]),
      hold('tandem_stance', fn: feetInLine, max: 0.7, view: CameraView.front, unit: 'ratio', extra: _leanMetric, faults: const [_noLean]),
      activity('heel_toe_walk', anklesSignal, minSpeed: 0.08),
      activity('clock_reach', wristsSignal, minSpeed: 0.1),
      // mobilite
      alternate('neck_rotation', CoachSpecs.headTurn, target: 0.22, rest: 0.08, req: _head),
      cyclic('chin_tuck', earForward, rest: -0.01, target: -0.04, lower: true, view: CameraView.side, req: _head, hysteresis: 0.008,
          calib: const ['earFwd'], extra: {'earFwd': _m('earFwd', earFwdRaw, unit: 'ratio', smoothMs: 0)}, go: 'guide.chinIn', back: 'guide.release'),
      activity('scapular_retraction', shouldersSignal, minSpeed: 0.04, req: _arms),
      cyclic('seated_thoracic_rotation', shoulderTurn, rest: 0.93, target: 0.8, lower: true, req: _arms, hysteresis: 0.03,
          calib: const ['shRatio'], extra: {'shRatio': _m('shRatio', shRatio, smoothMs: 0)}, go: 'guide.rotate', back: 'guide.center'),
      cyclic('standing_trunk_rotation', shoulderTurn, rest: 0.93, target: 0.8, lower: true, req: _arms, hysteresis: 0.03,
          calib: const ['shRatio'], extra: {'shRatio': _m('shRatio', shRatio, smoothMs: 0)}, go: 'guide.rotate', back: 'guide.center'),
      activity('open_book', wristsSignal, minSpeed: 0.08, view: CameraView.side, lying: true, req: _arms),
      alternate('cat_cow', headUp, target: 0.1, rest: 0.03, view: CameraView.side, lying: true, req: _arms,
          calib: const ['headUpRaw'], extra: {'headUpRaw': _m('headUpRaw', headUpRaw, smoothMs: 0)}),
      alternate('seated_cat_cow', headUp, target: 0.08, rest: 0.03, view: CameraView.side, req: _arms,
          calib: const ['headUpRaw'], extra: {'headUpRaw': _m('headUpRaw', headUpRaw, smoothMs: 0)}),
      activity('thoracic_extension_chair', shouldersSignal, minSpeed: 0.04, view: CameraView.side, req: _arms),
      activity('hip_circles', hipsSignal, minSpeed: 0.05, req: _legs),
      activity('pelvic_tilt', hipsSignal, minSpeed: 0.02, view: CameraView.side, lying: true, req: _legs),
      activity('standing_pelvic_tilt', hipsSignal, minSpeed: 0.02, view: CameraView.side, req: _legs),
      activity('shoulder_roll', shouldersSignal, minSpeed: 0.04, req: _arms),
      activity('arm_circles', wristsSignal, minSpeed: 0.2, req: _arms),
      activity('ankle_circles', anklesSignal, minSpeed: 0.03, req: _legs),
      activity('wrist_mobility', wristsSignal, minSpeed: 0.03, req: _arms),
      // esneme (tutuş)
      hold('doorway_chest_stretch', req: _arms),
      hold('upper_trap_stretch', fn: (f, c) => CoachSpecs.neckTilt(f, c).abs(), min: 12, view: CameraView.front, req: _head),
      hold('hamstring_stretch', fn: hipMin, max: 125, lying: true),
      hold('hip_flexor_stretch', fn: kneeMin, max: 125),
      hold('figure_four_stretch', lying: true),
      hold('childs_pose', fn: hipNear, max: 75, lying: true),
      hold('standing_quad_stretch', fn: kneeMin, max: 75),
      hold('calf_stretch'),
      hold('side_bend_stretch', fn: trunkSideAbs, min: 10, view: CameraView.front, req: _arms),
      hold('seated_forward_fold', fn: hipNear, max: 115, lying: true),
    ])
      s.id: s,
  };
}
