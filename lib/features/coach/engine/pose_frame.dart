import 'dart:math' as math;
import 'dart:typed_data';

/// ML Kit / BlazePose 33 nokta düzeni. Android ML Kit, iOS ML Kit ve
/// MediaPipe aynı sırayı kullanır; bu yüzden motor platformdan bağımsızdır.
/// Sol/sağ ANATOMİKTİR (kişinin kendi solu), kamera aynalamasından etkilenmez.
enum Lm {
  nose, leftEyeInner, leftEye, leftEyeOuter, rightEyeInner, rightEye, rightEyeOuter,
  leftEar, rightEar, mouthLeft, mouthRight,
  leftShoulder, rightShoulder, leftElbow, rightElbow, leftWrist, rightWrist,
  leftPinky, rightPinky, leftIndex, rightIndex, leftThumb, rightThumb,
  leftHip, rightHip, leftKnee, rightKnee, leftAnkle, rightAnkle,
  leftHeel, rightHeel, leftFootIndex, rightFootIndex,
}

enum BodySide { left, right }

/// Tek kişi tarafı için eşleşen nokta.
Lm sideLm(BodySide s, Lm leftVersion) {
  if (s == BodySide.left) return leftVersion;
  return Lm.values[leftVersion.index + 1];
}

class Vec2 {
  final double x;
  final double y;
  const Vec2(this.x, this.y);
  Vec2 operator -(Vec2 o) => Vec2(x - o.x, y - o.y);
  Vec2 operator +(Vec2 o) => Vec2(x + o.x, y + o.y);
  Vec2 operator *(double k) => Vec2(x * k, y * k);
  double get length => math.sqrt(x * x + y * y);
  double dot(Vec2 o) => x * o.x + y * o.y;
  double cross(Vec2 o) => x * o.y - y * o.x;
  static Vec2 mid(Vec2 a, Vec2 b) => Vec2((a.x + b.x) / 2, (a.y + b.y) / 2);
  @override
  String toString() => '(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}

/// Bir kamera karesinden gelen poz.
///
/// Koordinatlar dik (rotasyonu düzeltilmiş), AYNALANMAMIŞ görüntüde
/// yüksekliğe göre normalize edilmiştir: `y` 0..1 (aşağı doğru artar),
/// `x` 0..aspect (aspect = genişlik/yükseklik). Böylece x ve y aynı ölçektedir
/// ve açılar bozulmaz. Görünürlük (`v`) ML Kit "inFrameLikelihood" değeridir;
/// bu bir doğruluk ölçüsü DEĞİLDİR, yalnızca noktanın kadrajda olma ihtimalidir.
class PoseFrame {
  static const int landmarkCount = 33;
  static const int headerLength = 6;
  static const int protocolVersion = 1;

  final int timestampMs;
  final double aspect;
  final bool frontCamera;
  final Float64List _xy; // 33 * 2
  final Float64List _v; // 33

  PoseFrame._(this.timestampMs, this.aspect, this.frontCamera, this._xy, this._v);

  /// Test ve sentetik veri için.
  factory PoseFrame.fromPoints(int tMs, Map<Lm, Vec2> pts, {double aspect = 0.75, double visibility = 0.99, Map<Lm, double>? vis, bool front = true}) {
    final xy = Float64List(landmarkCount * 2);
    final v = Float64List(landmarkCount);
    for (final l in Lm.values) {
      final p = pts[l];
      if (p != null) {
        xy[l.index * 2] = p.x;
        xy[l.index * 2 + 1] = p.y;
        v[l.index] = vis?[l] ?? visibility;
      }
    }
    return PoseFrame._(tMs, aspect, front, xy, v);
  }

  /// Native sözleşmesi (v1), tek bir Float64List:
  /// `[version, timestampMs, imageWidth, imageHeight, flags, poseFound,
  ///   x0, y0, z0, v0, … x32, y32, z32, v32]`
  /// x,y piksel cinsinden ve dik görüntüye göredir; flags bit0 = ön kamera.
  /// poseFound 0 ise noktalar yoktur ve `null` döner.
  static PoseFrame? decode(Float64List data) {
    if (data.length < headerLength) throw const FormatException('pose frame: header too short');
    if (data[0].toInt() != protocolVersion) throw FormatException('pose frame: unsupported version ${data[0]}');
    final t = data[1].toInt();
    final w = data[2];
    final h = data[3];
    if (w <= 0 || h <= 0) throw const FormatException('pose frame: invalid image size');
    final front = (data[4].toInt() & 1) == 1;
    if (data[5] == 0) return null;
    if (data.length < headerLength + landmarkCount * 4) throw const FormatException('pose frame: landmark data too short');
    final xy = Float64List(landmarkCount * 2);
    final v = Float64List(landmarkCount);
    for (var i = 0; i < landmarkCount; i++) {
      final o = headerLength + i * 4;
      xy[i * 2] = data[o] / h;
      xy[i * 2 + 1] = data[o + 1] / h;
      final vis = data[o + 3];
      v[i] = vis.isNaN ? 0 : vis.clamp(0.0, 1.0);
    }
    return PoseFrame._(t, w / h, front, xy, v);
  }

  /// [decode]'un tersi; testlerde ve kayıtlı veri dosyalarında kullanılır.
  Float64List encode({double imageHeight = 1280}) {
    final out = Float64List(headerLength + landmarkCount * 4);
    out[0] = protocolVersion.toDouble();
    out[1] = timestampMs.toDouble();
    out[2] = aspect * imageHeight;
    out[3] = imageHeight;
    out[4] = frontCamera ? 1 : 0;
    out[5] = 1;
    for (var i = 0; i < landmarkCount; i++) {
      final o = headerLength + i * 4;
      out[o] = _xy[i * 2] * imageHeight;
      out[o + 1] = _xy[i * 2 + 1] * imageHeight;
      out[o + 3] = _v[i];
    }
    return out;
  }

  Vec2 p(Lm l) => Vec2(_xy[l.index * 2], _xy[l.index * 2 + 1]);
  double vis(Lm l) => _v[l.index];

  /// Kadrajın içinde mi (kenarlardan [margin] kadar içeride)?
  bool inFrame(Lm l, {double margin = 0.02}) {
    final q = p(l);
    return q.x >= margin * aspect && q.x <= aspect * (1 - margin) && q.y >= margin && q.y <= 1 - margin;
  }

  PoseFrame copyWith({int? timestampMs, Float64List? xy, Float64List? v}) =>
      PoseFrame._(timestampMs ?? this.timestampMs, aspect, frontCamera, xy ?? Float64List.fromList(_xy), v ?? Float64List.fromList(_v));

  Float64List get rawXY => _xy;
  Float64List get rawV => _v;
}
