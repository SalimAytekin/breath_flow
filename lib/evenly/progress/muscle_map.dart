import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../features/body/domain/body_models.dart' show Exercise;
import '../../features/body/domain/journey_v2/volume.dart' show setShare, volumeGroup;
import '../glass/evenly_glass.dart';
import 'anatomy_shapes.dart';

/// Kas haritasındaki bir kasın yolu: noktalardan geçen kapalı yumuşak eğri.
class _Muscle {
  final String key;
  final String? group;
  final Path path;
  final List<Offset> points;
  const _Muscle(this.key, this.group, this.path, this.points);
}

/// Bedenin bir yüzü (ön ya da arka), 340 × 736'lık tuvalde; bir kez kurulur.
class _Side {
  static const size = Size(340, 736);
  static const _top = 15.0;

  final Path body;
  final List<_Muscle> muscles;
  const _Side(this.body, this.muscles);

  static final front = _build(anatomyFrontOutline, anatomyFront);
  static final back = _build(anatomyBackOutline, anatomyBack);

  static List<Offset> _points(List<double> v, double side) => [
    for (var i = 0; i < v.length; i += 2) Offset(size.width / 2 + side * v[i], v[i + 1] - _top),
  ];

  static _Side _build(List<double> outline, List<AnatomyShape> shapes) => _Side(
    Path()..addPolygon(_points(outline, 1), true),
    [
      for (final s in shapes)
        for (final side in const [1.0, -1.0])
          if (_points(s.points, side) case final p) _Muscle(s.muscle, volumeGroup(s.muscle), _spline(p), p),
    ],
  );

  /// Catmull-Rom: eğri her noktadan geçer.
  static Path _spline(List<Offset> p) {
    final n = p.length;
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < n; i++) {
      final a = p[(i - 1 + n) % n], b = p[i], c = p[(i + 1) % n], d = p[(i + 2) % n];
      final u = b + (c - a) / 6, v = c - (d - b) / 6;
      path.cubicTo(u.dx, u.dy, v.dx, v.dy, c.dx, c.dy);
    }
    return path..close();
  }
}

/// Anatomik insan: önden, arkadan ya da ikisi yan yana. Çalışan kas parlar.
///
/// Kas anahtarları egzersiz verisindekilerle aynıdır (`chest`, `lats`, `quads`…).
/// Resim ekran okuyucuya okunmaz; aynı bilgi yanındaki listede yazılıdır.
class MuscleMap extends StatelessWidget {
  /// Kasın parlaklığı: 0 sönük, 1 tam.
  final double Function(String muscle) glow;
  final bool front, back;
  final double height;

  /// Dokunulan kasın grubu (`volumeGroups`); null ise dokunulmaz.
  final ValueChanged<String>? onGroup;
  const MuscleMap({super.key, required this.glow, this.front = true, this.back = true, this.height = 300, this.onGroup});

  /// Bir antrenmanın kasları: ana kaslar tam, yardımcılar yarı parlak.
  static double Function(String) ofExercises(Iterable<Exercise> moves) {
    final v = <String, double>{};
    for (final e in moves) {
      for (final m in e.primaryMuscles) {
        v[m] = 1;
      }
      for (final m in e.secondaryMuscles) {
        v.putIfAbsent(m, () => 0.45);
      }
    }
    return (m) => v[m] ?? 0;
  }

  /// Grup başına set sayısı; en çok çalışan grup tam parlar.
  static double Function(String) ofSets(Map<String, double> sets) {
    final most = sets.values.fold<double>(0, math.max);
    return (m) {
      final s = sets[volumeGroup(m)] ?? 0;
      return most <= 0 || s <= 0 ? 0 : 0.3 + 0.7 * s / most;
    };
  }

  static double Function(String) ofGroup(String group) => (m) => volumeGroup(m) == group ? 1 : 0;

  /// Grubun göründüğü yüzler (ön, arka).
  static (bool, bool) sidesOf(String group) =>
      (_Side.front.muscles.any((m) => m.group == group && m.key != 'upper_back'), _Side.back.muscles.any((m) => m.group == group && m.key != 'side_delts'));

  /// Egzersizlerin ana kas grupları, en çok set alandan başlayarak.
  static List<String> groupsOf(Iterable<(Exercise, int)> moves) {
    final v = <String, double>{};
    for (final (e, sets) in moves) {
      setShare(e).forEach((g, w) => v[g] = (v[g] ?? 0) + w * sets);
    }
    return (v.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => e.key).toList();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (show, side) in [(front, _Side.front), (back, _Side.back)])
            if (show) Flexible(child: AspectRatio(aspectRatio: _Side.size.aspectRatio, child: _Figure(side: side, glow: glow, onGroup: onGroup))),
        ],
      ),
    ),
  );
}

class _Figure extends StatelessWidget {
  final _Side side;
  final double Function(String) glow;
  final ValueChanged<String>? onGroup;
  const _Figure({required this.side, required this.glow, this.onGroup});

  /// Önce tam üstüne dokunulan kas; değilse parmak payı kadar yakındaki.
  String? _hit(Offset at, double scale) {
    final p = at / scale;
    for (final m in side.muscles) {
      if (m.group != null && m.path.contains(p)) return m.group;
    }
    String? best;
    var near = 16 / scale;
    for (final m in side.muscles) {
      if (m.group == null) continue;
      for (final q in m.points) {
        final d = (q - p).distance;
        if (d < near) (near, best) = (d, m.group);
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final tap = onGroup;
      final paint = RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _FigurePainter(side, [for (final m in side.muscles) glow(m.key).clamp(0.0, 1.0)])),
      );
      if (tap == null) return paint;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final g = _hit(d.localPosition, c.maxWidth / _Side.size.width);
          if (g == null) return;
          GlassHaptics.selection();
          tap(g);
        },
        child: paint,
      );
    },
  );
}

class _FigurePainter extends CustomPainter {
  final _Side side;
  final List<double> glow;
  const _FigurePainter(this.side, this.glow);

  static const _bodyTop = Color(0xFF3A5046), _bodyBottom = Color(0xFF26362F);
  static const _idle = Color(0xFF5F7A6C), _idleLow = Color(0xFF4A6256), _quiet = Color(0xFF42584D);
  static const _lit = Color(0xFFB4EFC8), _litLow = Color(0xFF6CC48D);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _Side.size.width);
    canvas.drawPath(
      side.body,
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, _Side.size.height), const [_bodyTop, _bodyBottom]),
    );
    // Parlayan kasların arkasında yumuşak bir ışık.
    for (final (i, m) in side.muscles.indexed) {
      if (glow[i] <= 0) continue;
      canvas.drawPath(
        m.path,
        Paint()
          ..color = GlassColors.mint.withValues(alpha: 0.34 * glow[i])
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }
    for (final (i, m) in side.muscles.indexed) {
      final b = m.path.getBounds(), g = glow[i];
      final idle = m.key == '-' ? _quiet : _idle, low = m.key == '-' ? _quiet : _idleLow;
      canvas.drawPath(
        m.path,
        Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, [Color.lerp(idle, _lit, g)!, Color.lerp(low, _litLow, g)!]),
      );
    }
  }

  @override
  bool shouldRepaint(_FigurePainter old) {
    if (old.side != side) return true;
    for (var i = 0; i < glow.length; i++) {
      if (old.glow[i] != glow[i]) return true;
    }
    return false;
  }
}
