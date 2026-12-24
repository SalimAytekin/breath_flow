import 'dart:math' as math;
import 'dart:typed_data';

import 'pose_frame.dart';

/// Ham landmark'lar için güvenilirlik denetimi. Filtreden ÖNCE uygulanır.
///
/// Yaptıkları (hepsi muhafazakârdır; gerçek hızlı hareketi hata saymamak
/// önceliklidir, bkz. test/coach/pose_guard_test.dart):
/// - **Ani sıçrama:** tek bir nokta gövde boyuna göre fiziksel olarak
///   olanaksız bir hızla yer değiştirirse en fazla [maxHeldFrames] kare eski
///   yerinde tutulur. Sıçrama sürerse yeni konum kabul edilir (gerçek
///   hareket ya da yeniden yakalama). Bütün vücut birlikte sıçrıyorsa tek tek
///   tutulmaz; bu kişi değişimi şüphesi olarak raporlanır.
/// - **Anatomik tutarsızlık:** kalibrasyonda ölçülen uzuv uzunluğunun
///   [boneStretchLimit] katından uzun görünen bir segmentin uç noktası o
///   karede görünmez sayılır (2B izdüşüm uzuvu kısaltabilir, uzatamaz).
/// - **Sağ-sol karışması (önden çekim):** omuzlar VE kalçalar kalibrasyondaki
///   yönün tersine dönmüşse etiketler karışmış kabul edilir ve sol/sağ
///   noktalar yer değiştirilir. ML Kit kişinin yüzünü görmeye ihtiyaç
///   duyduğu için arkasını dönmüş kişi zaten algılanmaz.
/// - **Kişi değişimi şüphesi:** gövde ölçeği ya da bütün vücudun konumu tek
///   karede olağan dışı değişirse işaretlenir. Bu bir kimlik doğrulaması
///   DEĞİLDİR; yalnızca değerlendirmeyi güvenle durdurmak için bir sinyaldir.
class PoseGuard {
  /// Bir noktanın kabul edilen en yüksek hızı (gövde boyu / saniye).
  /// Gövde boyu (omuz ortası–kalça ortası) yetişkinde ~0,5 m: 30 gövde/sn
  /// ≈ 15 m/sn; yumruk ve hızlı kol hareketlerinin (~5-9 m/sn) üstündedir.
  final double maxSpeedTorsoPerSec;

  /// Bundan küçük yer değiştirmeler (gövde boyu) hız hesabına girmez:
  /// kısa kare aralıklarında titreşim hız gibi görünmesin.
  final double minJumpTorso;
  final int maxHeldFrames;
  final double boneStretchLimit;

  /// Gövde ölçeğinin bir karede değişebileceği en büyük oran.
  final double scaleJumpLimit;

  /// Bütün vücudun tek karede (< 150 ms) kayabileceği en büyük mesafe
  /// (gövde boyu). 0,8 gövde / 66 ms ≈ 6 m/sn: adım atan biri için olanaksız.
  final double centroidJumpTorso;

  /// Bu süreden uzun aradan sonra gelen kare karşılaştırılmaz.
  final int gapResetMs;

  PoseGuard({
    this.maxSpeedTorsoPerSec = 30,
    this.minJumpTorso = 0.35,
    this.maxHeldFrames = 2,
    this.boneStretchLimit = 1.6,
    this.scaleJumpLimit = 0.4,
    this.centroidJumpTorso = 0.8,
    this.gapResetMs = 400,
  });

  static const double _vis = 0.5;
  static const _segments = [
    (Lm.leftShoulder, Lm.leftElbow),
    (Lm.leftElbow, Lm.leftWrist),
    (Lm.leftHip, Lm.leftKnee),
    (Lm.leftKnee, Lm.leftAnkle),
    (Lm.rightShoulder, Lm.rightElbow),
    (Lm.rightElbow, Lm.rightWrist),
    (Lm.rightHip, Lm.rightKnee),
    (Lm.rightKnee, Lm.rightAnkle),
  ];

  Float64List? _prevXY;
  Float64List? _prevV;
  int? _prevT;
  double? _torso;
  final List<int> _held = List.filled(PoseFrame.landmarkCount, 0);
  final Map<int, List<double>> _boneSamples = {};
  final Map<int, double> boneRef = {};

  /// Kalibrasyondaki gövde boyu: uzuv referansları kişi kameraya
  /// yaklaşıp uzaklaştıkça bununla ölçeklenir (cihaz testi 2026-12-12:
  /// kalibrasyondan sonra yaklaşan kişide kaldırılan dizin baldırı
  /// "fazla uzun" sayılıp ayak bileği atılıyordu).
  double? _torsoRef;
  final List<double> _torsoSamples = [];
  int? _frontSign;
  final List<int> _signSamples = [];

  void reset() {
    _prevXY = null;
    _prevV = null;
    _prevT = null;
    _torso = null;
    _held.fillRange(0, _held.length, 0);
  }

  /// Kalibrasyonu sıfırlar (yeni kişi/yeniden kalibrasyon).
  void resetCalibration() {
    _boneSamples.clear();
    boneRef.clear();
    _torsoRef = null;
    _torsoSamples.clear();
    _frontSign = null;
    _signSamples.clear();
  }

  double? get torsoLength => _torso;

  /// Gövde boyu. Yandan çekimde örtülen taraf güvenle görünmüyorsa görünen taraftan.
  static double? torsoOf(PoseFrame f) {
    final left = f.vis(Lm.leftShoulder) >= _vis && f.vis(Lm.leftHip) >= _vis;
    final right = f.vis(Lm.rightShoulder) >= _vis && f.vis(Lm.rightHip) >= _vis;
    if (!left && !right) return null;
    final Vec2 s, h;
    if (left && right) {
      s = Vec2.mid(f.p(Lm.leftShoulder), f.p(Lm.rightShoulder));
      h = Vec2.mid(f.p(Lm.leftHip), f.p(Lm.rightHip));
    } else {
      s = f.p(left ? Lm.leftShoulder : Lm.rightShoulder);
      h = f.p(left ? Lm.leftHip : Lm.rightHip);
    }
    final d = (s - h).length;
    return d > 1e-4 ? d : null;
  }

  /// Uzuvların gövde boyuna oranı (kol 0,55, önkol 0,5, uyluk 0,85, baldır 0,85).
  /// Kalibrasyonda kameraya uzanan kol ya da bacak kısa görünür; bu alt sınır
  /// olmasa hareket sırasında açılan sağlam kol "fazla uzun" sayılıp atılıyordu.
  static const _boneFloor = [0.55, 0.5, 0.85, 0.85];

  /// Alt sınırın ölçeği: gövde kameraya doğru eğikken kısalır, omuz genişliği kısalmaz.
  static double _bodyScale(PoseFrame f, double torso) {
    if (f.vis(Lm.leftShoulder) < _vis || f.vis(Lm.rightShoulder) < _vis) return torso;
    return math.max(torso, 1.3 * (f.p(Lm.leftShoulder) - f.p(Lm.rightShoulder)).length);
  }

  /// Omuz ve kalça hattının yatay yönü: +1 sol nokta görüntüde sağda
  /// (kameraya dönük kişi, aynasız görüntü), -1 tersi, 0 belirsiz.
  static int orientation(PoseFrame f, double torso) {
    int sign(Lm l, Lm r) {
      if (f.vis(l) < _vis || f.vis(r) < _vis) return 0;
      final dx = f.p(l).x - f.p(r).x;
      if (dx.abs() < 0.15 * torso) return 0; // yana dönük: karar verilemez
      return dx > 0 ? 1 : -1;
    }

    final a = sign(Lm.leftShoulder, Lm.rightShoulder);
    final b = sign(Lm.leftHip, Lm.rightHip);
    return a != 0 && a == b ? a : 0;
  }

  /// Kalibrasyon sırasında her kare çağrılır: uzuv uzunlukları ve önden
  /// çekimde kişinin yönü öğrenilir.
  void observeCalibration(PoseFrame f, {required bool frontView}) {
    for (var i = 0; i < _segments.length; i++) {
      final (a, b) = _segments[i];
      if (f.vis(a) < _vis || f.vis(b) < _vis) continue;
      (_boneSamples[i] ??= []).add((f.p(a) - f.p(b)).length);
    }
    final torso = torsoOf(f);
    if (torso != null) _torsoSamples.add(torso);
    if (frontView) {
      final t = torsoOf(f);
      if (t != null) {
        final o = orientation(f, t);
        if (o != 0) _signSamples.add(o);
      }
    }
  }

  /// Kalibrasyon bitince çağrılır.
  void lockCalibration() {
    boneRef.clear();
    for (final e in _boneSamples.entries) {
      if (e.value.length < 3) continue;
      final s = [...e.value]..sort();
      boneRef[e.key] = s[s.length ~/ 2];
    }
    if (_torsoSamples.length >= 3) {
      final s = [..._torsoSamples]..sort();
      _torsoRef = s[s.length ~/ 2];
    }
    if (_signSamples.length >= 3) {
      final sum = _signSamples.fold<int>(0, (a, b) => a + b);
      _frontSign = sum == 0 ? null : (sum > 0 ? 1 : -1);
    }
  }

  GuardResult apply(PoseFrame raw, {required bool frontView}) {
    var f = raw;
    var swapped = false;
    final torsoNow = torsoOf(f);

    // 1) sağ-sol karışması (önden)
    final ref = _frontSign;
    if (frontView && ref != null && torsoNow != null && orientation(f, torsoNow) == -ref) {
      f = f.swappedSides();
      swapped = true;
    }

    final prevT = _prevT;
    final fresh = _prevXY == null || prevT == null || f.timestampMs <= prevT || f.timestampMs - prevT > gapResetMs;
    var personSuspect = false;
    var held = 0;
    final xy = Float64List.fromList(f.rawXY);
    final v = Float64List.fromList(f.rawV);

    if (!fresh) {
      final dt = (f.timestampMs - prevT) / 1000.0;
      final torso = _torso ?? torsoNow;
      if (torso != null) {
        // 2) bütün vücut: ölçek ve konum
        if (torsoNow != null && _torso != null && (torsoNow / _torso! - 1).abs() > scaleJumpLimit) personSuspect = true;
        final moved = <double>[];
        var dxSum = 0.0, dySum = 0.0, n = 0;
        for (var i = 0; i < PoseFrame.landmarkCount; i++) {
          if (v[i] < _vis || _prevV![i] < _vis) continue;
          final dx = xy[i * 2] - _prevXY![i * 2], dy = xy[i * 2 + 1] - _prevXY![i * 2 + 1];
          moved.add(math.sqrt(dx * dx + dy * dy) / torso);
          dxSum += dx;
          dySum += dy;
          n++;
        }
        if (n >= 8) {
          final shift = math.sqrt(dxSum * dxSum + dySum * dySum) / n / torso;
          if (shift > centroidJumpTorso && dt < 0.15) personSuspect = true;
          final jumping = moved.where((d) => d > minJumpTorso && d / dt > maxSpeedTorsoPerSec).length;
          // çoğunluk birlikte sıçrıyorsa tek tek tutma (kamera/kişi değişti)
          if (jumping > n * 0.6) personSuspect = true;
        }
        // 3) tek nokta sıçraması
        if (!personSuspect) {
          for (var i = 0; i < PoseFrame.landmarkCount; i++) {
            if (v[i] < _vis || _prevV![i] < _vis) {
              _held[i] = 0;
              continue;
            }
            final dx = xy[i * 2] - _prevXY![i * 2], dy = xy[i * 2 + 1] - _prevXY![i * 2 + 1];
            final d = math.sqrt(dx * dx + dy * dy) / torso;
            if (d > minJumpTorso && d / dt > maxSpeedTorsoPerSec && _held[i] < maxHeldFrames) {
              _held[i]++;
              xy[i * 2] = _prevXY![i * 2];
              xy[i * 2 + 1] = _prevXY![i * 2 + 1];
              held++;
            } else {
              _held[i] = 0;
            }
          }
        }
      }
    } else {
      _held.fillRange(0, _held.length, 0);
      // kısa bir kayıptan sonra belirgin farklı gövde ölçeği: başka biri olabilir
      if (prevT != null && _torso != null && torsoNow != null && (torsoNow / _torso! - 1).abs() > scaleJumpLimit) personSuspect = true;
    }

    // 4) anatomik tutarlılık: kalibrasyondakinden belirgin uzun segment
    final inconsistent = <Lm>{};
    if (boneRef.isNotEmpty && !personSuspect) {
      final cur = torsoNow ?? _torso;
      final floor = cur == null ? 0.0 : _bodyScale(f, cur);
      final scale = _torsoRef != null && cur != null ? (cur / _torsoRef!).clamp(0.5, 2.0) : 1.0;
      for (var i = 0; i < _segments.length; i++) {
        final ref = boneRef[i];
        if (ref == null || ref <= 0) continue;
        final r = math.max(ref * scale, floor * _boneFloor[i % 4]);
        final (a, b) = _segments[i];
        if (v[a.index] < _vis || v[b.index] < _vis) continue;
        final dx = xy[a.index * 2] - xy[b.index * 2], dy = xy[a.index * 2 + 1] - xy[b.index * 2 + 1];
        if (math.sqrt(dx * dx + dy * dy) > r * boneStretchLimit) {
          v[b.index] = 0;
          inconsistent.add(b);
        }
      }
    }

    _prevXY = Float64List.fromList(xy);
    _prevV = Float64List.fromList(v);
    _prevT = f.timestampMs;
    if (torsoNow != null) {
      _torso = personSuspect || _torso == null ? torsoNow : _torso! * 0.8 + torsoNow * 0.2;
    }
    final out = held == 0 && inconsistent.isEmpty && !swapped ? raw : f.copyWith(xy: xy, v: v);
    return GuardResult(out, swapped: swapped, heldPoints: held, inconsistent: inconsistent, personSuspect: personSuspect);
  }
}

class GuardResult {
  final PoseFrame frame;
  final bool swapped;
  final int heldPoints;
  final Set<Lm> inconsistent;
  final bool personSuspect;
  const GuardResult(this.frame, {this.swapped = false, this.heldPoints = 0, this.inconsistent = const {}, this.personSuspect = false});
}
