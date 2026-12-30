import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../evenly/glass/evenly_glass.dart';
import '../../../../evenly/theme/evenly_theme.dart';
import '../../../../evenly/widgets/evenly_widgets.dart';
import '../../domain/journey_v2/focus.dart';
import 'figure_pack.dart';

/// Parmakla dönen figür. Dokunulan bölge aydınlanır, gerisi kararır.
///
/// Figür karesi 860 × 1820 birimdir; ayak tabanı 105, tepe 1760 birim yukarıdadır.
class FocusFigure extends StatefulWidget {
  final FigurePack pack;
  final List<FocusRegion> selected;
  final ValueChanged<FocusRegion> onTap;
  final String Function(FocusRegion) label;
  final String turnHint;

  /// Üstte başlığın, altta kartın kapladığı yer.
  final double top, bottom;

  /// Sağ üst köşede, başın yanında duran düğmenin yüksekliği: sağdaki etiketler altından başlar.
  final double corner;

  /// Hangi açıda açılır; figür değişince öbürünün açısı sürer ve salınmaz.
  final double? startAt;
  final ValueChanged<double>? onTurned;
  const FocusFigure({
    super.key,
    required this.pack,
    required this.selected,
    required this.onTap,
    required this.label,
    required this.turnHint,
    this.top = 0,
    this.bottom = 0,
    this.corner = 0,
    this.startAt,
    this.onTurned,
  });

  @override
  State<FocusFigure> createState() => FocusFigureState();
}

const _figW = 860.0, _figH = 1820.0, _head = 60.0, _shown = 1360.0;

/// Etiketin önden bakınca durduğu yan.
bool _onLeft(FocusRegion r) => const {FocusRegion.shoulders, FocusRegion.abs, FocusRegion.glutes}.contains(r);

class FocusFigureState extends State<FocusFigure> with TickerProviderStateMixin {
  late final ImageStore<int> _frames, _sharp;
  late final ImageStore<(int, String, bool)> _masks;

  /// Figürün açısı (derece); sınırsız artar, eksiye düşebilir.
  late final AnimationController _turn = AnimationController.unbounded(vsync: this, value: _nearSharp(widget.startAt ?? 0))..addListener(_moved);
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 380), value: 1)..addListener(_repaint);
  late final AnimationController _zoom = AnimationController(vsync: this)..addListener(_repaint);
  late final AnimationController _tap = AnimationController(vsync: this, duration: const Duration(milliseconds: 520))..addListener(_repaint);

  double _nearSharp(double v) => (v / widget.pack.sharpStep).round() * widget.pack.sharpStep.toDouble();

  bool _drag = false;
  late bool _touched = widget.startAt != null;
  Offset _tapAt = Offset.zero;
  List<FocusRegion> _was = const [];
  double _targetY = 0.35;
  int _shownIndex = -1;

  /// Durunca hesaplanan etiketler: bölge, figür karesindeki yeri, solda mı.
  List<(FocusRegion, Offset, bool)> _spots = const [];
  int _spotsAt = -1;

  @visibleForTesting
  double get angle => _turn.value;

  @override
  void initState() {
    super.initState();
    final p = widget.pack;
    _frames = ImageStore(keep: 20, open: p.decodeFrame, onReady: _repaint);
    _sharp = ImageStore(keep: 2, open: p.decodeSharp, onReady: _repaint);
    _masks = ImageStore(keep: 40, open: (k) => p.mask(k.$1, _parse(k.$2), cloth: k.$3), onReady: _repaint);
    _was = List.of(widget.selected);
    _updateSpots();
    if (widget.startAt == null) WidgetsBinding.instance.addPostFrameCallback((_) => _nudge());
  }

  /// Dönebildiği anlaşılsın diye ilk açılışta bir kez hafifçe salınır.
  Future<void> _nudge() async {
    if (!mounted || evReduceMotion(context)) return;
    await Future<void>.delayed(const Duration(milliseconds: 650));
    for (final to in const [-25.0, 0.0]) {
      if (!mounted || _touched) return;
      await _turn.animateTo(to, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);
    }
  }

  @override
  void didUpdateWidget(FocusFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_key(oldWidget.selected) == _key(widget.selected)) return;
    _was = List.of(oldWidget.selected);
    _glow.forward(from: evReduceMotion(context) ? 1 : 0);
    final added = widget.selected.where((r) => !oldWidget.selected.contains(r)).firstOrNull;
    if (added != null) _closeUp(added);
  }

  /// Seçilen bölgeye yaklaşır, biraz bekler, geri açılır.
  Future<void> _closeUp(FocusRegion r) async {
    if (evReduceMotion(context)) return;
    final s = widget.pack.mapAt(_index).spot(r, left: _onLeft(r));
    if (s == null) return;
    _targetY = s.y;
    await _zoom.animateTo(1, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (mounted && !_drag) await _zoom.animateTo(0, duration: const Duration(milliseconds: 620), curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    for (final c in [_turn, _glow, _zoom, _tap]) {
      c.dispose();
    }
    _frames.close();
    _sharp.close();
    _masks.close();
    super.dispose();
  }

  void _repaint() {
    if (mounted) setState(() {});
  }

  void _moved() {
    widget.onTurned?.call(_turn.value);
    _repaint();
  }

  int get _index => widget.pack.indexOf(_turn.value);
  bool get _still => !_drag && !_turn.isAnimating;

  static String _key(Iterable<FocusRegion> s) => ([for (final r in s) r.index]..sort()).join(',');
  static Set<FocusRegion> _parse(String k) => {for (final i in k.split(',').where((x) => x.isNotEmpty)) FocusRegion.values[int.parse(i)]};

  // ── Dokunma

  void _down(DragStartDetails _) {
    _turn.stop();
    _zoom.animateTo(0, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
    setState(() => _drag = _touched = true);
  }

  void _slide(DragUpdateDetails d) => _turn.value += d.delta.dx * 0.72;

  /// Bırakınca hızına göre biraz daha döner ve net bir açıda durur.
  void _up(DragEndDetails d) {
    final to = _nearSharp(_turn.value + d.velocity.pixelsPerSecond.dx * 0.12);
    setState(() => _drag = false);
    settle(to);
  }

  @visibleForTesting
  Future<void> settle(double to) async {
    final far = (to - _turn.value).abs();
    if (evReduceMotion(context)) {
      _turn.value = to;
    } else {
      await _turn.animateTo(to, duration: Duration(milliseconds: (260 + far * 4).clamp(260, 1100).round()), curve: Curves.easeOutCubic);
    }
    if (!mounted) return;
    _updateSpots();
    _repaint();
  }

  void _tapped(TapUpDetails d, Rect fig) {
    final p = d.localPosition;
    final hit = widget.pack.mapAt(_index).hit((p.dx - fig.left) / fig.width, (p.dy - fig.top) / fig.height);
    if (hit == null) return;
    _touched = true;
    _tapAt = p;
    if (!evReduceMotion(context)) _tap.forward(from: 0);
    _pick(hit);
  }

  void _pick(FocusRegion r) {
    HapticFeedback.selectionClick();
    widget.onTap(r);
  }

  void _updateSpots() {
    final i = _index;
    if (_spotsAt == i) return;
    _spotsAt = i;
    final m = widget.pack.mapAt(i);
    _spots = [
      for (final r in FocusRegion.values)
        if (m.spot(r, left: _onLeft(r)) case final s? when s.share > 0.012)
            // Dönünce öbür yana geçen bölgenin etiketi de geçer.
            (r, Offset(s.x, s.y), (s.x - 0.5).abs() > 0.045 ? s.x < 0.5 : _onLeft(r)),
    ];
  }

  // ── Çizim

  /// Kare de seçimin haritası da hazır olan en yakın açı; istenen açı arkada açılır.
  int? _ready(List<String> keys) {
    final n = widget.pack.count, want = _index;
    bool has(int i) =>
        _frames.peek(i) != null && keys.every((k) => k.isEmpty || (_masks.peek((i, k, false)) != null && (!_clothed(i, k) || _masks.peek((i, k, true)) != null)));
    for (final d in const [0, 1, -1, 2, -2, 3, -3]) {
      final i = (want + d) % n;
      _frames[i];
      if (d.abs() > 1) continue;
      for (final k in keys) {
        if (k.isEmpty) continue;
        _masks[(i, k, false)];
        if (_clothed(i, k)) _masks[(i, k, true)];
      }
    }
    if (has(want)) return want;
    for (var d = 1; d <= n ~/ 2; d++) {
      for (final i in [(want + d) % n, (want - d) % n]) {
        if (has(i)) return d <= 6 || _shownIndex < 0 ? i : (has(_shownIndex) ? _shownIndex : i);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight, free = h - widget.top;
      final unit = math.min(w * 0.93 / 1000, free / _shown);
      final z = _zoom.value, big = unit * (1 + 0.5 * z);
      // Dururken tepe başlığın hemen altında; yaklaşınca seçilen bölge boş alanın ortasında.
      final middle = widget.top + (h - widget.top - widget.bottom) * 0.5;
      final restTop = widget.top + 6 - _head * unit, closeTop = middle - _targetY * _figH * big;
      final fig = Rect.fromLTWH(w / 2 - _figW * big / 2, ui.lerpDouble(restTop, closeTop, z)!, _figW * big, _figH * big);

      final now = _key(widget.selected), was = _glow.value < 1 ? _key(_was) : now;
      final index = _ready({now, was}.toList());
      if (index != null) _shownIndex = index;
      final sharpAt = _still && _index * widget.pack.step % widget.pack.sharpStep == 0 && index == _index ? _index * widget.pack.step ~/ widget.pack.sharpStep : null;
      final image = index == null ? null : ((sharpAt == null ? null : _sharp[sharpAt]) ?? _frames.peek(index));
      final labels = _still && z < 0.02 && _spotsAt == _index;
      final fadeTop = widget.top / h, fadeBottom = (h - widget.bottom) / h;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: _down,
        onHorizontalDragUpdate: _slide,
        onHorizontalDragEnd: _up,
        onTapUp: (d) => _tapped(d, fig),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback:
                    (r) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                      stops: [
                        (fadeTop - 0.02 + 0.02 * z).clamp(0.0, 0.5),
                        (fadeTop + 0.01 + 0.06 * z).clamp(0.01, 0.6),
                        (fadeBottom - 0.16).clamp(0.6, 0.9),
                        fadeBottom.clamp(0.7, 1.0),
                      ],
                    ).createShader(r),
                child: CustomPaint(
                  painter: _FigurePainter(
                    rect: fig,
                    image: image,
                    from: _look(index, was),
                    to: _look(index, now),
                    glow: _glow.value,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: labels ? 1 : 0,
                  duration: Duration(milliseconds: labels ? 220 : 90),
                  child: CustomPaint(painter: _LeadPainter([for (final l in _place(fig, w, h)) (l.dot, l.edge, l.on)])),
                ),
              ),
            ),
            for (final l in _place(fig, w, h))
              Positioned(
                left: l.left ? _side : null,
                right: l.left ? null : _side,
                top: l.y - _labelH / 2,
                child: IgnorePointer(
                  ignoring: !labels,
                  child: AnimatedOpacity(
                    opacity: labels ? 1 : 0,
                    duration: Duration(milliseconds: labels ? 220 : 90),
                    child: _RegionLabel(widget.label(l.region), on: l.on, onTap: () => _pick(l.region)),
                  ),
                ),
              ),
            if (_tap.isAnimating)
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _RipplePainter(_tapAt, Curves.easeOut.transform(_tap.value))))),
            if (!_touched && widget.selected.isEmpty)
              Positioned(left: 0, right: 0, bottom: widget.bottom + 14, child: IgnorePointer(child: Center(child: _TurnHint(widget.turnHint)))),
          ],
        ),
      );
    },
  );

  bool _clothed(int index, String key) => _parse(key).any(widget.pack.mapAt(index).clothed.contains);

  ({ui.Image? skin, ui.Image? cloth, bool any}) _look(int? index, String key) {
    if (index == null || key.isEmpty) return (skin: null, cloth: null, any: false);
    // Koyu kumaş tenden ayrı, daha güçlü aydınlatılır.
    return (skin: _masks.peek((index, key, false)), cloth: _clothed(index, key) ? _masks.peek((index, key, true)) : null, any: true);
  }

  static const _side = 14.0, _labelH = 44.0;

  /// Etiketler kendi yanında üst üste binmeden dizilir.
  List<({FocusRegion region, Offset dot, Offset edge, double y, bool left, bool on})> _place(Rect fig, double w, double h) {
    final out = <({FocusRegion region, Offset dot, Offset edge, double y, bool left, bool on})>[];
    for (final left in const [true, false]) {
      final here = [for (final (r, p, side) in _spots) if (side == left) (r, Offset(fig.left + p.dx * fig.width, fig.top + p.dy * fig.height))]
        ..sort((a, b) => a.$2.dy.compareTo(b.$2.dy));
      final low = widget.top + _labelH / 2 + 8 + (left ? 0 : widget.corner), high = h - widget.bottom - _labelH / 2 - 6;
      var last = low - _labelH - 8;
      for (final (r, dot) in here) {
        if (dot.dy > h - widget.bottom - 8) continue;
        final y = math.max(last + _labelH + 8, (dot.dy - 26).clamp(low, high));
        if (y > high + 1) continue;
        last = y;
        final width = _RegionLabel.widthOf(context, widget.label(r));
        out.add((region: r, dot: dot, edge: Offset(left ? _side + width : w - _side - width, y), y: y, left: left, on: widget.selected.contains(r)));
      }
    }
    return out;
  }
}

/// Karartılmış figür, üstünde seçili bölgenin kenar ışığı ve aydınlık hâli.
class _FigurePainter extends CustomPainter {
  final Rect rect;
  final ui.Image? image;
  final ({ui.Image? skin, ui.Image? cloth, bool any}) from, to;
  final double glow;
  const _FigurePainter({required this.rect, required this.image, required this.from, required this.to, required this.glow});

  static List<double> _dimMatrix() {
    // Rengin bir kısmı griye döner, sonra hepsi kararır.
    const k = 0.45, keep = 0.60, grey = 0.40, l = [0.30, 0.59, 0.11], tint = [0.80, 1.0, 0.92];
    return [
      for (var row = 0; row < 3; row++) ...[for (var c = 0; c < 3; c++) k * ((row == c ? keep : 0) + grey * tint[row] * l[c]), 0.0, 0.0],
      0, 0, 0, 1, 0, //
    ];
  }

  static final _dim = ColorFilter.matrix(_dimMatrix());
  static const _lit = ColorFilter.matrix([1.14, 0, 0, 0, 2, 0, 1.14, 0, 0, 2, 0, 0, 1.14, 0, 2, 0, 0, 0, 1, 0]);
  static const _litCloth = ColorFilter.matrix([1.6, 0, 0, 0, 3, 0, 1.6, 0, 0, 13, 0, 0, 1.6, 0, 9, 0, 0, 0, 1, 0]);

  void _draw(Canvas c, ui.Image i, Paint p) =>
      c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), rect, p..filterQuality = FilterQuality.medium);

  void _state(Canvas c, ({ui.Image? skin, ui.Image? cloth, bool any}) s) {
    final img = image!;
    if (!s.any || s.skin == null) return _draw(c, img, Paint());
    final soft = rect.width * 0.0055;
    _draw(c, img, Paint()..colorFilter = _dim);
    // Kenar ışığı yalnız vücudun üstünde kalır.
    c.saveLayer(
      rect,
      Paint()
        ..blendMode = BlendMode.plus
        ..color = const Color(0x66FFFFFF),
    );
    _draw(
      c,
      s.skin!,
      Paint()
        ..colorFilter = const ColorFilter.mode(Color(0xFF33C780), BlendMode.srcIn)
        ..imageFilter = ui.ImageFilter.blur(sigmaX: soft * 3.6, sigmaY: soft * 3.6, tileMode: TileMode.decal),
    );
    _draw(c, img, Paint()..blendMode = BlendMode.dstIn);
    c.restore();
    void lit(ui.Image mask, ColorFilter f) {
      c.saveLayer(rect, Paint());
      _draw(c, img, Paint()..colorFilter = f);
      _draw(
        c,
        mask,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..imageFilter = ui.ImageFilter.blur(sigmaX: soft, sigmaY: soft, tileMode: TileMode.decal),
      );
      c.restore();
    }

    lit(s.skin!, _lit);
    if (s.cloth case final cloth?) lit(cloth, _litCloth);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (image == null) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final t = Curves.easeOutCubic.transform(glow);
    if (t < 1) _state(canvas, from);
    if (t >= 1) {
      _state(canvas, to);
    } else if (t > 0) {
      canvas.saveLayer(rect, Paint()..color = Color.fromRGBO(0, 0, 0, t));
      _state(canvas, to);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FigurePainter o) => o.rect != rect || o.image != image || o.from != from || o.to != to || o.glow != glow;
}

class _RegionLabel extends StatelessWidget {
  final String name;
  final bool on;
  final VoidCallback onTap;
  const _RegionLabel(this.name, {required this.on, required this.onTap});

  static double widthOf(BuildContext context, String s) =>
      (TextPainter(text: TextSpan(text: s, style: GlassType.strong(16)), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))
            ..layout())
          .width +
      32;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: on,
    label: name,
    child: ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: FocusFigureState._labelH,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: on ? 13 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: on ? GlassColors.mint : const Color(0xB8182C25),
            border: Border.all(color: on ? const Color(0x66FFFFFF) : const Color(0x38FFFFFF)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: GlassType.strong(16).copyWith(color: on ? GlassColors.onMint : EvenlyColors.text)),
              if (on) ...[const SizedBox(width: 5), const Icon(Icons.check_rounded, size: 19, color: GlassColors.onMint)],
            ],
          ),
        ),
      ),
    ),
  );
}

class _TurnHint extends StatelessWidget {
  final String text;
  const _TurnHint(this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 9, 18, 9),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: const Color(0xD0142620)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.threesixty_rounded, color: EvenlyColors.text, size: 22),
        const SizedBox(width: 8),
        Flexible(child: Text(text, style: GlassType.body)),
      ],
    ),
  );
}

class _LeadPainter extends CustomPainter {
  final List<(Offset, Offset, bool)> lines;
  const _LeadPainter(this.lines);
  @override
  void paint(Canvas c, Size s) {
    for (final (dot, from, on) in lines) {
      final col = on ? GlassColors.mint : const Color(0xB3FFFFFF), d = dot - from;
      final p =
          Paint()
            ..color = col.withValues(alpha: on ? 1 : 0.45)
            ..strokeWidth = on ? 1.6 : 1.1;
      if (d.distance > 8) c.drawLine(from, dot - d / d.distance * 5, p);
      c.drawCircle(dot, on ? 9 : 7, Paint()..color = col.withValues(alpha: 0.22));
      c.drawCircle(dot, on ? 5 : 3.6, Paint()..color = on ? Colors.white : col);
    }
  }

  @override
  bool shouldRepaint(_LeadPainter old) => true;
}

class _RipplePainter extends CustomPainter {
  final Offset at;
  final double v;
  const _RipplePainter(this.at, this.v);
  @override
  void paint(Canvas c, Size s) {
    c.drawCircle(at, 14 + 28 * v, Paint()..color = Colors.white.withValues(alpha: 0.36 * (1 - v)));
    c.drawCircle(at, 13, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - v)));
  }

  @override
  bool shouldRepaint(_RipplePainter o) => o.v != v || o.at != at;
}
