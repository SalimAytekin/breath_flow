import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/breathing_exercise.dart';
import '../theme/evenly_theme.dart';

/// Nefes görselinin çizim stili. Fotoğraf yerine kodla çizilir; hepsi aynı
/// ritmi izler: nefes alırken açılır, tutarken parlar, verirken kapanır.
enum BreathStyle { bloom, wave, stars }

/// Seçilen stil cihazda saklanır (Mind ve Body aynı stili kullanır).
class BreathStylePref {
  BreathStylePref._();
  static const key = 'evenly_breath_style';
  static final notifier = ValueNotifier<BreathStyle>(BreathStyle.bloom);
  static bool _loaded = false;

  static Future<void> load({bool force = false}) async {
    if (_loaded && !force) return;
    _loaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      final v = p.getString(key);
      notifier.value = BreathStyle.values.firstWhere((s) => s.name == v, orElse: () => BreathStyle.bloom);
    } catch (_) {}
  }

  static Future<void> next() async {
    final all = BreathStyle.values;
    notifier.value = all[(notifier.value.index + 1) % all.length];
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(key, notifier.value.name);
    } catch (_) {}
  }
}

/// Aşama rengi: al sıcak şeftali, tut amber, ver adaçayı, boşta bekle soğuk mavi.
Color breathPhaseColor(BreathingStepType? t) => switch (t) {
  BreathingStepType.inhale => EvenlyColors.breathSoft,
  BreathingStepType.hold => EvenlyColors.breath,
  BreathingStepType.exhale => EvenlyColors.move,
  BreathingStepType.holdAfterExhale => EvenlyColors.coach,
  null => EvenlyColors.breath,
};

/// Ritim kalıbından o anki adım: Body seanslarında saniye sayacından aşamayı bulur.
({int index, BreathingStep step, int intoStep, int cycle})? breathStepAt(List<BreathingStep> steps, int elapsed) {
  final cycle = steps.fold<int>(0, (s, x) => s + x.duration);
  if (steps.isEmpty || cycle <= 0) return null;
  var pos = elapsed % cycle;
  for (var i = 0; i < steps.length; i++) {
    if (pos < steps[i].duration) return (index: i, step: steps[i], intoStep: pos, cycle: elapsed ~/ cycle);
    pos -= steps[i].duration;
  }
  return null;
}

/// Nefes görseli. [phaseKey] her yeni adımda değişir; görsel o adımın süresi
/// ([phaseSeconds]) boyunca kendi saatiyle akıcı biçimde ilerler. [phase] null
/// ise hazırlık: hafif nabız atar.
class BreathOrb extends StatefulWidget {
  final double size;
  final BreathingStepType? phase;
  final int phaseSeconds;
  final Object? phaseKey;
  final bool running;
  final String label;
  final String value;
  final BreathStyle? style;

  const BreathOrb({
    super.key,
    required this.size,
    required this.phase,
    required this.phaseSeconds,
    required this.phaseKey,
    required this.running,
    required this.label,
    required this.value,
    this.style,
  });

  @override
  State<BreathOrb> createState() => _BreathOrbState();
}

class _BreathOrbState extends State<BreathOrb> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  final _phaseClock = Stopwatch();
  Duration _last = Duration.zero;
  double _t = 0; // ortam hareketi için saniye
  bool _still = false;
  double _level = 0.12;
  double _from = 0.12;
  Color _color = EvenlyColors.breath;
  Color _fromColor = EvenlyColors.breath;

  @override
  void initState() {
    super.initState();
    BreathStylePref.load();
    _color = _fromColor = breathPhaseColor(widget.phase);
    _ticker = createTicker(_onFrame)..start();
    if (widget.running) _phaseClock.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(BreathOrb old) {
    super.didUpdateWidget(old);
    if (old.phaseKey != widget.phaseKey) {
      _from = _level;
      _fromColor = _color;
      _phaseClock
        ..reset()
        ..stop();
    }
    if (widget.running && !_phaseClock.isRunning) _phaseClock.start();
    if (!widget.running && _phaseClock.isRunning) _phaseClock.stop();
  }

  double get _progress {
    if (widget.phase == null || widget.phaseSeconds <= 0) return 0;
    return (_phaseClock.elapsedMilliseconds / (widget.phaseSeconds * 1000)).clamp(0.0, 1.0);
  }

  void _onFrame(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    // "Hareketi azalt": dönme ve parıltı durur; yalnız ritmi gösteren açılıp kapanma kalır.
    if (!_still) _t += dt.clamp(0, 0.1) * (widget.running ? 1 : 0.25);
    final p = Curves.easeInOutSine.transform(_progress);
    final target = switch (widget.phase) {
      BreathingStepType.inhale => 1.0,
      BreathingStepType.exhale => 0.0,
      BreathingStepType.hold || BreathingStepType.holdAfterExhale => _from,
      null => 0.12 + 0.05 * math.sin(_t * 2.4),
    };
    _level = widget.phase == null ? target : _from + (target - _from) * p;
    _color = Color.lerp(_fromColor, breathPhaseColor(widget.phase), (_progress * 3).clamp(0.0, 1.0))!;
    _frame.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return ValueListenableBuilder<BreathStyle>(
      valueListenable: BreathStylePref.notifier,
      builder:
          (context, pref, _) => Semantics(
            label: '${widget.label} ${widget.value}',
            liveRegion: true,
            child: SizedBox(
              width: s,
              height: s,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      size: Size.square(s),
                      painter: _BreathPainter(
                        repaint: _frame,
                        style: widget.style ?? pref,
                        level: () => _level,
                        progress: () => _progress,
                        hold: () => widget.phase == BreathingStepType.hold || widget.phase == BreathingStepType.holdAfterExhale,
                        time: () => _t,
                        color: () => _color,
                      ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.label, style: EvenlyText.heading.copyWith(shadows: _shadow), textAlign: TextAlign.center),
                        const SizedBox(height: 2),
                        Text(widget.value, style: EvenlyText.counter.copyWith(fontSize: (s * 0.19).clamp(36.0, 68.0), shadows: _shadow)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  static const _shadow = [Shadow(color: Color(0xE60C1713), blurRadius: 6), Shadow(color: Color(0x990C1713), blurRadius: 22)];
}

class _BreathPainter extends CustomPainter {
  final BreathStyle style;
  final double Function() level;
  final double Function() progress;
  final bool Function() hold;
  final double Function() time;
  final Color Function() color;

  _BreathPainter({
    required Listenable repaint,
    required this.style,
    required this.level,
    required this.progress,
    required this.hold,
    required this.time,
    required this.color,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.94;
    final l = level();
    final t = time();
    final col = color();
    // Tutarken hafif parıltı.
    final shimmer = hold() ? 0.5 + 0.5 * math.sin(t * 3.2) : 0.0;

    // Arka ışıma: nefesle büyür.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [col.withValues(alpha: 0.10 + 0.16 * l + 0.05 * shimmer), col.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    switch (style) {
      case BreathStyle.bloom:
        _bloom(canvas, c, r, l, t, col, shimmer);
      case BreathStyle.wave:
        _wave(canvas, c, r, l, t, col, shimmer);
      case BreathStyle.stars:
        _stars(canvas, c, r, l, t, col, shimmer);
    }

    // Aşama halkası: o adımın ne kadarının geçtiğini gösterir.
    final ring = Rect.fromCircle(center: c, radius: r - 2);
    canvas.drawCircle(
      c,
      r - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = EvenlyColors.text.withValues(alpha: 0.08),
    );
    final p = progress();
    if (p > 0) {
      canvas.drawArc(
        ring,
        -math.pi / 2,
        math.pi * 2 * p,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..color = col.withValues(alpha: 0.85),
      );
    }
  }

  /// Çiçek: yapraklar nefes alırken açılır ve döner, verirken tomurcuğa kapanır.
  void _bloom(Canvas canvas, Offset c, double r, double l, double t, Color col, double shimmer) {
    const n = 7;
    final rot = t * 0.06 + l * 0.7;
    final dist = r * (0.04 + 0.34 * l);
    final pr = r * (0.26 + 0.24 * l);
    for (var i = 0; i < n; i++) {
      final a = rot + i * 2 * math.pi / n;
      final pc = c + Offset(math.cos(a), math.sin(a)) * dist;
      canvas.drawCircle(
        pc,
        pr,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: [col.withValues(alpha: 0.20 + 0.06 * shimmer), col.withValues(alpha: 0.05)],
          ).createShader(Rect.fromCircle(center: pc, radius: pr)),
      );
      canvas.drawCircle(
        pc,
        pr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = col.withValues(alpha: 0.18),
      );
    }
    canvas.drawCircle(c, r * (0.10 + 0.06 * l), Paint()..color = Colors.white.withValues(alpha: 0.10 + 0.08 * shimmer));
  }

  /// Dalga: su yüzeyi gibi iç içe halkalar; tutarken dışa doğru dalga yayılır.
  void _wave(Canvas canvas, Offset c, double r, double l, double t, Color col, double shimmer) {
    final core = r * (0.26 + 0.50 * l);
    final path = Path();
    for (var i = 0; i <= 96; i++) {
      final a = i / 96 * 2 * math.pi;
      final wob = 1 + 0.014 * math.sin(a * 4 + t * 1.1) + 0.010 * math.sin(a * 3 - t * 0.8);
      final p = c + Offset(math.cos(a), math.sin(a)) * core * wob;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          colors: [Color.lerp(col, Colors.white, 0.35)!.withValues(alpha: 0.55), col.withValues(alpha: 0.22)],
        ).createShader(Rect.fromCircle(center: c, radius: core)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = col.withValues(alpha: 0.45),
    );
    for (var k = 1; k <= 4; k++) {
      final rr = core + (r - core) * k / 5 + math.sin(t * 1.1 + k) * r * 0.01;
      canvas.drawCircle(
        c,
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = col.withValues(alpha: (0.22 - k * 0.04) * (0.4 + l)),
      );
    }
    if (shimmer > 0 || hold()) {
      final f = (t * 0.45) % 1.0;
      canvas.drawCircle(
        c,
        core + (r - core) * f,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = col.withValues(alpha: 0.30 * (1 - f)),
      );
    }
  }

  /// Yıldızlar: noktalar nefes alırken dışa açılır, verirken merkeze toplanır.
  void _stars(Canvas canvas, Offset c, double r, double l, double t, Color col, double shimmer) {
    const n = 72;
    for (var i = 0; i < n; i++) {
      final h1 = _hash(i * 3 + 1), h2 = _hash(i * 3 + 2), h3 = _hash(i * 3 + 3);
      final speed = (h2 - 0.5) * 0.35;
      final a = h1 * 2 * math.pi + t * speed;
      final dist = r * (0.08 + (0.20 + 0.70 * l) * (0.25 + 0.75 * h3));
      final p = c + Offset(math.cos(a), math.sin(a)) * dist;
      final tw = 0.45 + 0.55 * math.pow(math.sin(t * (1 + h2 * 2) + i), 2).toDouble();
      final sz = 1.2 + 2.4 * h3 * (0.6 + 0.4 * l);
      canvas.drawCircle(p, sz, Paint()..color = Color.lerp(col, Colors.white, 0.35 * h1)!.withValues(alpha: tw * (0.55 + 0.3 * shimmer)));
    }
    canvas.drawCircle(
      c,
      r * (0.14 + 0.12 * l),
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withValues(alpha: 0.35), col.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: c, radius: r * (0.14 + 0.12 * l))),
    );
  }

  static double _hash(int i) {
    final x = math.sin(i * 12.9898) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  bool shouldRepaint(_BreathPainter old) => old.style != style;
}

/// Stil değiştirme düğmesi (oynatıcının üst çubuğu için).
class BreathStyleButton extends StatelessWidget {
  final String tooltip;
  const BreathStyleButton({super.key, required this.tooltip});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<BreathStyle>(
    valueListenable: BreathStylePref.notifier,
    builder:
        (context, s, _) => IconButton(
          tooltip: tooltip,
          onPressed: BreathStylePref.next,
          icon: Icon(switch (s) {
            BreathStyle.bloom => Icons.local_florist_outlined,
            BreathStyle.wave => Icons.water_rounded,
            BreathStyle.stars => Icons.auto_awesome_rounded,
          }, color: EvenlyColors.textBody),
        ),
  );
}
