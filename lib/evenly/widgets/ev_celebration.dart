import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/evenly_theme.dart';
import 'evenly_widgets.dart';

/// Sade kutlama: ortadaki simge zıplayarak gelir, çevresinden renkli parçacıklar
/// açılıp söner. [burst] false ise yalnızca simge gelir (sıradan seans sonu).
/// "Animasyonları azalt" açıksa durağan gösterilir. Ek paket yok.
class EvCelebration extends StatefulWidget {
  final Widget child;
  final bool burst;
  final double size;
  const EvCelebration({super.key, required this.child, this.burst = true, this.size = 200});

  @override
  State<EvCelebration> createState() => _EvCelebrationState();
}

class _EvCelebrationState extends State<EvCelebration> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final Animation<double> _pop = CurvedAnimation(parent: _c, curve: const Interval(0, 0.45, curve: Curves.elasticOut));
  late final List<_Particle> _particles;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7); // her seferinde aynı düzen: test edilebilir, sakin
    const colors = [EvenlyColors.move, EvenlyColors.breath, EvenlyColors.coach, Color(0xFFF2E6D0)];
    _particles = [
      for (var i = 0; i < 26; i++)
        _Particle(
          angle: i / 26 * 2 * math.pi + rnd.nextDouble() * 0.3,
          distance: 0.55 + rnd.nextDouble() * 0.45,
          radius: 2.5 + rnd.nextDouble() * 3,
          color: colors[i % colors.length],
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (evReduceMotion(context)) {
      _c.value = 1;
    } else {
      if (widget.burst) HapticFeedback.mediumImpact();
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size * 0.6,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => CustomPaint(
          painter: widget.burst ? _BurstPainter(_particles, _c.value) : null,
          child: Center(child: Transform.scale(scale: 0.4 + 0.6 * _pop.value, child: child)),
        ),
        child: widget.child,
      ),
    );
  }
}

class _Particle {
  final double angle;
  final double distance;
  final double radius;
  final Color color;
  const _Particle({required this.angle, required this.distance, required this.radius, required this.color});
}

class _BurstPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;
  _BurstPainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.08 || t >= 1) return;
    final p = ((t - 0.08) / 0.92).clamp(0.0, 1.0);
    final travel = Curves.easeOutCubic.transform(p);
    final fade = 1 - Curves.easeIn.transform(p);
    final center = size.center(Offset.zero);
    final reach = size.shortestSide * 0.62;
    for (final q in particles) {
      final d = reach * q.distance * travel;
      final o = center + Offset(math.cos(q.angle) * d * 1.4, math.sin(q.angle) * d + 18 * p * p);
      canvas.drawCircle(o, q.radius * (0.6 + 0.4 * fade), Paint()..color = q.color.withValues(alpha: fade));
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
