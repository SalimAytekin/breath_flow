import 'dart:math' as math;

import '../coach_trial.dart';
import '../geometry.dart';
import '../movement_spec.dart';
import '../pose_frame.dart';
import 'families.dart';

/// Kamera koçlu hareket tanımları. Eşiklerin gerekçeleri ve kaynakları:
/// `docs/coach/MOVEMENT_RULES.md`. Bu değerler bilimsel kaynaklara dayalı
/// ÖN değerlerdir; gerçek kişilerle doğrulama testlerinden geçmemiştir.
abstract final class CoachSpecs {
  static final Map<String, MovementSpec> all = {
    ...CoachFamilies.byExercise,
    neckSideBend.id: neckSideBend,
    squat.id: squat,
    sitToStand.id: sitToStand,
  };

  /// İçerik JSON'undaki `camera.analyzer` anahtarından spec'e.
  static MovementSpec? byAnalyzerKey(String? key) => switch (key) {
        'neckmovement' || 'neck_side_bend' || 'neck_lateral_flexion' => neckSideBend,
        'squat' => squat,
        'sit_to_stand' => sitToStand,
        _ => key == null ? null : (CoachTrial.on ? CoachFamilies.trial[key] : null) ?? CoachFamilies.byExercise[key],
      };

  // ───────────────────────── ortak metrikler ─────────────────────────

  static Vec2 _mid(PoseFrame f, Lm a, Lm b) => Vec2.mid(f.p(a), f.p(b));

  /// Önden çekimde: kulak hattının omuz hattına göre eğimi (derece).
  /// Pozitif = SOL kulak aşağıda (sola lateral fleksiyon), anatomik.
  static double neckTilt(PoseFrame f, MetricContext c) {
    final le = f.p(Lm.leftEar), re = f.p(Lm.rightEar);
    final ls = f.p(Lm.leftShoulder), rs = f.p(Lm.rightShoulder);
    final ear = math.atan2(le.y - re.y, (le.x - re.x).abs()) * Geo.rad2deg;
    final sh = math.atan2(ls.y - rs.y, (ls.x - rs.x).abs()) * Geo.rad2deg;
    return ear - sh;
  }

  /// Omuz hattının eğimi; pozitif = sol omuz aşağıda.
  static double shoulderTilt(PoseFrame f, MetricContext c) {
    final ls = f.p(Lm.leftShoulder), rs = f.p(Lm.rightShoulder);
    return math.atan2(ls.y - rs.y, (ls.x - rs.x).abs()) * Geo.rad2deg;
  }

  /// Baş rotasyonu göstergesi: burnun kulak orta noktasından yatay sapması,
  /// kulaklar arası mesafeye bölünmüş (boyutsuz). Eğilme yerine dönme.
  static double headTurn(PoseFrame f, MetricContext c) {
    final le = f.p(Lm.leftEar), re = f.p(Lm.rightEar);
    final d = (le.x - re.x).abs();
    if (d < 1e-6) return double.nan;
    return (f.p(Lm.nose).x - (le.x + re.x) / 2) / d;
  }

  /// Önden: omuz orta noktası ile kalça orta noktası arasındaki gövde eğimi.
  static double trunkSideLean(PoseFrame f, MetricContext c) =>
      Geo.signedFromVertical(_mid(f, Lm.leftHip, Lm.rightHip), _mid(f, Lm.leftShoulder, Lm.rightShoulder));

  static Lm _s(MetricContext c, Lm l) => sideLm(c.side, l);

  /// Yandan: diz iç açısı (kalça-diz-ayak bileği). 180 ≈ tam ekstansiyon.
  static double kneeAngle(PoseFrame f, MetricContext c) =>
      Geo.jointAngle(f.p(_s(c, Lm.leftHip)), f.p(_s(c, Lm.leftKnee)), f.p(_s(c, Lm.leftAnkle)));

  /// Yandan: kalça iç açısı (omuz-kalça-diz).
  static double hipAngle(PoseFrame f, MetricContext c) =>
      Geo.jointAngle(f.p(_s(c, Lm.leftShoulder)), f.p(_s(c, Lm.leftHip)), f.p(_s(c, Lm.leftKnee)));

  /// Yandan: gövdenin dikeyden sapması (kalça→omuz).
  static double trunkLean(PoseFrame f, MetricContext c) => Geo.angleFromVertical(f.p(_s(c, Lm.leftHip)), f.p(_s(c, Lm.leftShoulder)));

  /// Yandan: tibianın dikeyden sapması (ayak bileği→diz).
  static double tibiaAngle(PoseFrame f, MetricContext c) => Geo.angleFromVertical(f.p(_s(c, Lm.leftAnkle)), f.p(_s(c, Lm.leftKnee)));

  /// Gövde eğimi − tibia eğimi. Squatta gövde ile kaval kemiğinin yaklaşık
  /// paralel olması yaygın bir teknik ölçütüdür; büyük pozitif fark aşırı
  /// öne eğilmeyi gösterir. Uzun femurlu kişilerde doğal olarak daha büyüktür.
  static double trunkMinusTibia(PoseFrame f, MetricContext c) => trunkLean(f, c) - tibiaAngle(f, c);

  /// Topuk yükselmesi: kalibrasyondaki topuk yüksekliğine göre, ayak
  /// uzunluğuyla normalize (pozitif = topuk kalktı).
  static double heelRise(PoseFrame f, MetricContext c) {
    final heel = f.p(_s(c, Lm.leftHeel));
    final toe = f.p(_s(c, Lm.leftFootIndex));
    final foot = c.base('footLength', Geo.dist(heel, toe));
    if (foot < 1e-4) return double.nan;
    return (c.base('heelY', heel.y) - heel.y) / foot;
  }

  static double heelY(PoseFrame f, MetricContext c) => f.p(_s(c, Lm.leftHeel)).y;
  static double footLength(PoseFrame f, MetricContext c) => Geo.dist(f.p(_s(c, Lm.leftHeel)), f.p(_s(c, Lm.leftFootIndex)));

  /// Önden mi duruyor: omuz genişliği / gövde uzunluğu yeterince büyük (tam
  /// önden ≈ 0,7, 45° dönükken ≈ 0,5). Kalça görünmüyorsa kulaklara bakılır.
  static bool facingFront(PoseFrame f, BodySide _) {
    final sw = Geo.dist(f.p(Lm.leftShoulder), f.p(Lm.rightShoulder));
    if (f.vis(Lm.leftHip) >= 0.5 && f.vis(Lm.rightHip) >= 0.5) {
      final torso = Geo.dist(_mid(f, Lm.leftShoulder, Lm.rightShoulder), _mid(f, Lm.leftHip, Lm.rightHip));
      return torso > 1e-4 && sw / torso > 0.42;
    }
    final ew = Geo.dist(f.p(Lm.leftEar), f.p(Lm.rightEar));
    // önden bakışta kulaklar arası mesafe omuz genişliğinin ~%35-50'si;
    // yan dönükken çok küçülür.
    return sw > 0 && ew / sw > 0.22;
  }

  /// Yandan mı duruyor: omuzların yatay genişliği gövde uzunluğuna göre küçük.
  /// Yalnız yatay fark: telefon alçaktayken yakın omuz uzak omuzdan yukarıda
  /// görünür ve iki omuz arası uzaklık yandan duran kişide de büyük çıkar.
  static bool facingSide(PoseFrame f, BodySide s) {
    final sw = (f.p(Lm.leftShoulder).x - f.p(Lm.rightShoulder).x).abs();
    final torso = Geo.dist(Vec2.mid(f.p(Lm.leftShoulder), f.p(Lm.rightShoulder)), Vec2.mid(f.p(Lm.leftHip), f.p(Lm.rightHip)));
    if (torso < 1e-4) return false;
    return sw / torso < 0.45;
  }

  // ───────────────────────── boyun yana eğme ─────────────────────────

  /// Servikal lateral fleksiyon. Normal aktif açıklık kaynaklarda ~35-45°
  /// (gonyometrik), ancak burada 2B kulak-omuz hattı ölçülür ve kişi
  /// zorlanmadan rahat açıklıkta çalışır. Tekrar için 15° (nötrden) yeterli
  /// kabul edilir; tutma 2 sn (içerikteki talimatla aynı).
  static final neckSideBend = MovementSpec(
    id: 'neck_side_bend',
    view: CameraView.front,
    required: const [Lm.nose, Lm.leftEar, Lm.leftShoulder],
    minVisibility: 0.6,
    minBodyHeight: 0.05,
    maxBodyHeight: 0.7,
    viewCheck: facingFront,
    calibrationMs: 1500,
    calibrationMetrics: const ['tilt', 'shoulderTilt', 'headTurn'],
    startPosition: (m) => (m['tilt'] ?? 99).abs() < 10,
    startCue: 'headStraight',
    metrics: {
      'tilt': MetricDef('tilt', (f, c) => neckTilt(f, c) - c.base('tilt'), smoothMs: 80),
      'shoulderTilt': const MetricDef('shoulderTilt', shoulderTilt, smoothMs: 80),
      'headTurn': const MetricDef('headTurn', headTurn, unit: 'ratio', smoothMs: 80),
    },
    pattern: const AlternatingHoldPattern(metric: 'tilt', neutralBand: 7, enter: 15, exit: 11, holdMs: 2000),
    faults: const [
      // eğilirken omuzun kulağa doğru kalkması: omuz hattı kalibrasyona göre >6° değişirse
      FaultRule(id: 'shoulderHike', metric: 'shoulderTilt', threshold: 6, relative: true, phases: {'holding', 'tilting'}, minDurationMs: 400),
      FaultRule(id: 'shoulderHike', metric: 'shoulderTilt', threshold: -6, above: false, relative: true, phases: {'holding', 'tilting'}, minDurationMs: 400),
      // yana eğmek yerine başı çevirme
      FaultRule(id: 'noTurn', metric: 'headTurn', threshold: 0.28, relative: true, phases: {'holding', 'tilting'}, minDurationMs: 400),
      FaultRule(id: 'noTurn', metric: 'headTurn', threshold: -0.28, above: false, relative: true, phases: {'holding', 'tilting'}, minDurationMs: 400),
    ],
    romMetric: 'tilt',
    romLabelKey: 'neckTilt',
    hintKey: 'guide.hint.neck_side_bend',
  );

  // ───────────────────────── squat (yandan) ─────────────────────────

  /// Yandan çekim: diz açısı, kalça açısı, gövde/tibia ilişkisi, topuk.
  /// Diz valgusu (içe kapanma) yandan ölçülemez; önden ayrı bir mod gerekir.
  static final squat = MovementSpec(
    id: 'squat',
    view: CameraView.side,
    required: const [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle],
    minVisibility: 0.6,
    minBodyHeight: 0.30,
    maxBodyHeight: 0.95,
    viewCheck: facingSide,
    calibrationMs: 1500,
    calibrationMetrics: const ['knee', 'heelY', 'footLength', 'trunk'],
    startPosition: (m) => (m['knee'] ?? 0) > 155,
    startCue: 'standTall',
    metrics: {
      'knee': const MetricDef('knee', kneeAngle),
      'hip': const MetricDef('hip', hipAngle),
      'trunk': const MetricDef('trunk', trunkLean),
      'trunkVsTibia': const MetricDef('trunkVsTibia', trunkMinusTibia, smoothMs: 120),
      'heelY': const MetricDef('heelY', heelY, unit: 'ratio', needs: [Lm.leftHeel, Lm.rightHeel], minVisibility: 0.0),
      'footLength': const MetricDef('footLength', footLength, unit: 'ratio', smoothMs: 0, needs: [], minVisibility: 0.0),
      'heelRise': const MetricDef('heelRise', heelRise, unit: 'ratio', smoothMs: 120),
    },
    // Diz iç açısı: ayakta ~170-180°. 110° ≈ 70° fleksiyon: sayılan en sığ
    // tekrar (cihaz testi 2026-12-12: 120° ile tam inmeden sayıyordu).
    // 100° ≈ 80° fleksiyon, "iyi derinlik" bilgisi.
    pattern: const CyclicPattern(metric: 'knee', targetIsLower: true, rest: 160, target: 110, good: 100, hysteresis: 5, minRepMs: 900),
    faults: const [
      FaultRule(id: 'chestUp', metric: 'trunkVsTibia', threshold: 20, phases: {'atTarget', 'returning'}, minDurationMs: 300, severity: 2),
      FaultRule(id: 'heelsDown', metric: 'heelRise', threshold: 0.18, phases: {'toTarget', 'atTarget'}, minDurationMs: 300, severity: 2, lowConfidence: true),
    ],
    romMetric: 'knee',
    romTransform: _kneeFlexion,
    romLabelKey: 'kneeFlexion',
    hintKey: 'guide.hint.squat',
  );

  static double _kneeFlexion(double interior) => 180 - interior;

  // ───────────────────────── sandalyeden kalkma (yandan) ─────────────────────────

  /// Oturuş: diz ~90-110°. Tam ayakta: diz ≥ 160° ve kalça ≥ ~160°.
  /// Tekrar, tam ayağa kalkıldığında sayılır (30 sn sandalye kalkış testi
  /// geleneği); oturma hızı ayrı ölçülür.
  static final sitToStand = MovementSpec(
    id: 'sit_to_stand',
    view: CameraView.side,
    required: const [Lm.leftShoulder, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle],
    minVisibility: 0.6,
    minBodyHeight: 0.24,
    maxBodyHeight: 0.95,
    viewCheck: facingSide,
    calibrationMs: 1200,
    calibrationMetrics: const ['knee', 'trunk'],
    startPosition: (m) => (m['knee'] ?? 180) < 125,
    startCue: 'sitDown',
    metrics: {
      'knee': const MetricDef('knee', kneeAngle),
      'hip': const MetricDef('hip', hipAngle),
      'trunk': const MetricDef('trunk', trunkLean),
    },
    pattern: const CyclicPattern(metric: 'knee', targetIsLower: false, rest: 120, target: 160, hysteresis: 5, countOnTarget: true, minRepMs: 800),
    faults: const [
      // ayağa kalkınca kalça tam açılmıyor (öne eğik kalıyor)
      FaultRule(id: 'standTallHips', metric: 'hip', threshold: 155, above: false, phases: {'atTarget'}, minDurationMs: 500, severity: 2),
    ],
    romMetric: 'knee',
    romLabelKey: 'kneeExtension',
    hintKey: 'guide.hint.sit_to_stand',
  );
}
