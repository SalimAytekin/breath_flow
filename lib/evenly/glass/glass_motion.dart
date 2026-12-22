import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/evenly_widgets.dart' show evReduceMotion;

abstract final class GlassMotion {
  static const press = Duration(milliseconds: 110);
  static const release = Duration(milliseconds: 260);
  static const nav = Duration(milliseconds: 420);
  static const check = Duration(milliseconds: 620);
  static const progress = Duration(milliseconds: 900);
}

/// Titreşim yalnız anlamlı anlarda: seçim değişince, ana eyleme basınca, bir gün
/// tamamlanınca. Kart ve bağlantılarda titreşim yok.
abstract final class GlassHaptics {
  static void selection() => HapticFeedback.selectionClick();
  static void action() => HapticFeedback.lightImpact();
  static void done() => HapticFeedback.mediumImpact();
}

/// Değer değişince eskisinden yenisine bir kez akar; sonra durur.
///
/// Ekran örtülüyken (seans ekranı üstteyken, başka sekmedeyken) değişen değer
/// bekletilir ve ekran GÖRÜNÜNCE oynar; kullanıcı tamamlanmayı kaçırmaz.
/// Hareket azaltma açıksa son hâl doğrudan gösterilir.
class GlassReveal extends StatefulWidget {
  final double value;

  /// İlk gösterimde bu değerden başlar; null ise animasyonsuz gelir.
  final double? from;
  final Duration duration;
  final Curve curve;

  /// Sonradan gelen bir artış oynamaya başlarken (ilk gösterimde çağrılmaz).
  final VoidCallback? onRise;
  final Widget Function(BuildContext context, double value) builder;
  const GlassReveal({
    super.key,
    required this.value,
    required this.builder,
    this.from,
    this.duration = GlassMotion.progress,
    this.curve = Curves.easeOutCubic,
    this.onRise,
  });

  @override
  State<GlassReveal> createState() => _GlassRevealState();
}

class _GlassRevealState extends State<GlassReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration, value: 1);
  late double _from = widget.from ?? widget.value;
  late double _to = widget.value;
  late bool _pending = widget.from != null && widget.from != widget.value;
  bool _rise = false;

  double get _now => _pending ? _from : _from + (_to - _from) * widget.curve.transform(_c.value);

  void _maybeRun() {
    if (!_pending || !TickerMode.of(context)) return;
    _pending = false;
    if (_rise) widget.onRise?.call();
    _rise = false;
    if (evReduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    TickerMode.of(context); // görünürlük değişince yeniden çağrılsın
    _maybeRun();
  }

  @override
  void didUpdateWidget(GlassReveal old) {
    super.didUpdateWidget(old);
    if (widget.value == _to) return;
    _from = _now;
    _to = widget.value;
    _rise = _to > _from;
    _pending = true;
    _maybeRun();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _c, builder: (context, _) => widget.builder(context, _now));
}

/// [t] 0→1 ilerledikçe çizilen onay işareti.
class GlassCheckPainter extends CustomPainter {
  final double t;
  final Color color;
  final double stroke;
  const GlassCheckPainter(this.t, {required this.color, this.stroke = 2});

  @override
  void paint(Canvas canvas, Size s) {
    if (t <= 0) return;
    final path =
        Path()
          ..moveTo(s.width * 0.24, s.height * 0.53)
          ..lineTo(s.width * 0.43, s.height * 0.71)
          ..lineTo(s.width * 0.77, s.height * 0.33);
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * t.clamp(0, 1)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(GlassCheckPainter old) => old.t != t || old.color != color || old.stroke != stroke;
}
