import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart';
import '../../models/breathing_exercise.dart';
import '../../models/sound_item.dart';
import 'mind_catalog.dart';

/// Mind'ın sahneleri: uygulamadaki doğa fotoğrafları, ihtiyaca göre.
abstract final class MindScenes {
  static const _root = 'assets/images/sounds';
  static const forest = '$_root/forest.jpg';
  static const river = '$_root/river.jpg';
  static const ocean = '$_root/ocean.jpg';
  static const night = '$_root/night_crickets.jpg';

  /// İhtiyacın sahnesi, önerilen sesin fotoğrafıdır: yağmur sesi yağmurla görünür.
  static String need(MindMood m) => m.sound?.imagePath ?? of(m.id);

  static String of(String needId) => switch (needId) {
    'energy' || 'focus' => river,
    'clear' || 'sleep' => ocean,
    _ => forest,
  };

  /// Nefes tekniğinin sahnesi: canlandıranlar nehir, uykuya yakın olanlar gece,
  /// uzun ve yavaş olanlar deniz, kalanı orman.
  static String breath(BreathingType t, {String? needId}) =>
      needId == 'sleep'
          ? night
          : needId != null
          ? of(needId)
          : switch (t) {
            BreathingType.breathing478 || BreathingType.progressiveRelaxation => night,
            BreathingType.extendedExhale ||
            BreathingType.coherentBreathing ||
            BreathingType.resonanceBreathing ||
            BreathingType.deepBreathing => ocean,
            BreathingType.wimHof || BreathingType.kapalabhati || BreathingType.bellowsBreath || BreathingType.alternateNostril => river,
            _ => forest,
          };
}

/// Tam ekran doğa sahnesi: fotoğraf koyulaşır, alt yarı metin ve düğmeler için
/// sakin kalır. Nefes ve ses oynatıcısının zemini; hareketsizdir.
class MindBackdrop extends StatelessWidget {
  final String path;
  final double dim;
  const MindBackdrop(this.path, {super.key, this.dim = 1});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: MindAtmosphere.base),
        SizedAssetImage(path, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
        AnimatedOpacity(
          opacity: dim,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.22, 0.52, 0.8, 1],
                colors: [Color(0xA60C1713), Color(0x660C1713), Color(0x990C1713), Color(0xE60C1713), Color(0xF50C1713)],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Mind'ın zemini: Bugün ve Body ile aynı koyu yeşil, ama üstte kenardan kenara
/// bir doğa sahnesi ve altta sönük amber ışıklar.
///
/// Fotoğraf düz [base] rengine erir, ışıklar ikisinin birden üstüne çizilir;
/// kaydırırken ek yeri görünmez ve ek katman (saveLayer) gerekmez.
class MindAtmosphere extends StatelessWidget {
  final String scene;
  final ScrollController scroll;
  final Widget child;
  const MindAtmosphere({super.key, required this.scene, required this.scroll, required this.child});

  static const base = Color(0xFF121E18);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final h = math.min(size.width * 1.16, 560.0);
    return ColoredBox(
      color: base,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: h,
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: scroll,
                builder: (_, photo) {
                  final y = scroll.hasClients ? scroll.offset : 0.0;
                  // Yukarı kaydırınca sahne içerikten biraz yavaş gider; aşağı
                  // çekilince (iOS) boşluk açılmaz, fotoğraf büyür.
                  return Transform(
                    alignment: Alignment.topCenter,
                    transform: y >= 0 ? Matrix4.translationValues(0, -math.min(y * 0.8, h), 0) : Matrix4.diagonal3Values(1 - y / h, 1 - y / h, 1),
                    child: photo,
                  );
                },
                child: RepaintBoundary(
                  child: AnimatedSwitcher(
                    duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 700),
                    layoutBuilder: (now, before) => Stack(fit: StackFit.expand, children: [...before, if (now != null) now]),
                    child: _Scene(scene, key: ValueKey(scene)),
                  ),
                ),
              ),
            ),
          ),
          const RepaintBoundary(child: CustomPaint(painter: _EmberPainter(), isComplex: true)),
          child,
        ],
      ),
    );
  }
}

class _Scene extends StatelessWidget {
  final String path;
  const _Scene(this.path, {super.key});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      SizedAssetImage(path, alignment: const Alignment(-0.3, -1), errorBuilder: (_, __, ___) => const SizedBox.shrink()),
      // Fotoğrafı yeşile bağlayan ve başlığı okunur kılan çarpma tonu.
      const DecoratedBox(
        decoration: BoxDecoration(
          backgroundBlendMode: BlendMode.multiply,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.26, 0.5, 0.75],
            colors: [Color(0xFF5E6B62), Color(0xFF8E9A90), Color(0xFF9AA398), Color(0xFF5C6B61)],
          ),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.3, 0.44, 0.62, 0.8, 0.96],
            colors: [
              for (final a in const [0.0, 0.44, 0.72, 0.92, 1.0]) MindAtmosphere.base.withValues(alpha: a),
            ],
          ),
        ),
      ),
    ],
  );
}

/// Sönük amber ve yeşil ışıklar: gün batımı sonrası, alçak ve az.
class _EmberPainter extends CustomPainter {
  const _EmberPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    void light(double x, double y, double rx, double ry, double turn, Color c, double alpha) {
      final radius = size.width * rx;
      canvas.save();
      canvas.translate(size.width * x, size.height * y);
      canvas.rotate(turn);
      canvas.scale(1, ry / rx);
      canvas.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              for (final k in const [1.0, 0.78, 0.38, 0.1, 0.0]) c.withValues(alpha: alpha * k),
            ],
            stops: const [0, 0.25, 0.55, 0.8, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
      );
      canvas.restore();
    }

    const ember = Color(0xFF6B4A28);
    light(1.02, 0.56, 0.75, 0.5, 0.4, ember, 0.42);
    light(-0.05, 0.68, 0.6, 0.55, 0.7, GlassColors.glowDeep, 0.5);
    light(0.35, 1.0, 0.8, 0.4, -0.2, ember, 0.34);
  }

  @override
  bool shouldRepaint(_EmberPainter old) => false;
}

/// Sahnenin üstündeki öneri. Işık seansı hemen başlatır; altındaki küçük
/// düğme önce süreyi ve sesi değiştirmek isteyen için. Kart yok; ışık, önerilen
/// nefesin ritminde açılıp kapanır.
class MindHero extends StatelessWidget {
  final MindMood need;
  final String overline;

  /// Başlayınca çalacak ses; null = sessiz.
  final SoundItem? sound;
  final VoidCallback onStart;
  final VoidCallback onSettings;
  const MindHero({super.key, required this.need, required this.overline, required this.sound, required this.onStart, required this.onSettings});

  @override
  Widget build(BuildContext context) {
    final e = need.exercise;
    final minutes = 'ev.mind.minutes'.tr(args: ['${MindCatalog.moodMinutes}']);
    final soundName = sound?.name ?? 'ev.mind.noSound'.tr();
    void start() {
      GlassHaptics.action();
      onStart();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(GlassSpace.page, 26, GlassSpace.page, 0),
      child: Column(
        children: [
          Semantics(
            container: true,
            button: true,
            label: ['ev.mind.start'.tr(), need.labelKey.tr(), if (e != null) MindCatalog.shortName(e), minutes, soundName].join('. '),
            excludeSemantics: true,
            onTap: e == null ? null : start,
            child: EvPressable(
              scale: 0.96,
              enabled: e != null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: e == null ? null : start,
                child: BreathOrb(steps: [for (final s in e?.steps ?? const <BreathingStep>[]) (s.type.name, s.duration)]),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // İhtiyaç değişince ekran okuyucu yeni öneriyi kendiliğinden okur.
          Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              children: [
                Text(overline, textAlign: TextAlign.center, style: GlassType.soft.copyWith(color: GlassColors.amber)),
                const SizedBox(height: 2),
                Text(need.labelKey.tr(), textAlign: TextAlign.center, style: GlassType.hero),
                const SizedBox(height: 4),
                Text(need.subtitleKey.tr(), textAlign: TextAlign.center, style: GlassType.body),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (e != null)
            Semantics(
              container: true,
              button: true,
              label: '${'ev.mind.duration'.tr()}: $minutes. ${'ev.mind.bgSound'.tr()}: $soundName',
              excludeSemantics: true,
              onTap: onSettings,
              child: GlassPanel(
                tone: GlassTone.dark,
                radius: GlassSpace.touch / 2,
                shadow: false,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                onTap: onSettings,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: GlassSpace.touch - 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.tune_rounded, size: 18, color: GlassColors.amber),
                      const SizedBox(width: 9),
                      Flexible(child: GlassMeta(strong: minutes, rest: soundName)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Başlat düğmesi: amber bir ışık ve çevresinde nefesle genişleyen iki halka.
/// Bir dakika kadar nefes alır, sonra durulur (boşta sürekli çizim yapmaz).
class BreathOrb extends StatefulWidget {
  /// (adım türü adı, saniye)
  final List<(String, int)> steps;
  const BreathOrb({super.key, required this.steps});

  static const size = 148.0, core = 38.0;

  @override
  State<BreathOrb> createState() => _BreathOrbState();
}

class _BreathOrbState extends State<BreathOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _started = false;

  List<(String, int)> get _steps => widget.steps.isEmpty ? const [('inhale', 4), ('exhale', 6)] : widget.steps;
  int get _seconds => _steps.fold(0, (a, s) => a + s.$2);

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: Duration(seconds: _seconds));
  }

  @override
  void didUpdateWidget(BreathOrb old) {
    super.didUpdateWidget(old);
    if (_seconds != _c.duration!.inSeconds) _c.duration = Duration(seconds: _seconds);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (evReduceMotion(context)) {
      _c.stop();
    } else if (!_started) {
      _started = true;
      _c.repeat(count: (60 / _seconds).ceil());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Nefesin doluluğu (0 boş, 1 dolu): al yükselir, tut kalır, ver iner.
  double _fill(double t) {
    var at = t * _seconds;
    var level = 0.0;
    for (final (type, d) in _steps) {
      final to = switch (type) {
        'inhale' => 1.0,
        'exhale' => 0.0,
        _ => level,
      };
      if (at < d) return level + (to - level) * Curves.easeInOutSine.transform(at / d);
      at -= d;
      level = to;
    }
    return level;
  }

  @override
  Widget build(BuildContext context) {
    final still = evReduceMotion(context);
    return SizedBox.square(
      dimension: BreathOrb.size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _OrbPainter(_c, still ? (_) => 0.5 : _fill),
          child: const Icon(Icons.play_arrow_rounded, size: 44, color: GlassColors.onAmber),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  final Animation<double> a;
  final double Function(double) fill;
  _OrbPainter(this.a, this.fill) : super(repaint: a);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final f = fill(a.value);
    const r = BreathOrb.core;
    for (final (grow, alpha) in [(14 + 20 * f, 0.13), (7 + 9 * f, 0.20)]) {
      final rect = Rect.fromCircle(center: c, radius: r + grow);
      canvas.drawCircle(c, r + grow, Paint()..color = GlassColors.amber.withValues(alpha: alpha));
      GlassPainter.paintEdge(canvas, RRect.fromRectAndRadius(rect, Radius.circular(r + grow)), rect, amber: true, k: 0.9);
    }
    final core = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [GlassColors.amberTop, GlassColors.amberBottom],
        ).createShader(core),
    );
    GlassPainter.paintEdge(canvas, RRect.fromRectAndRadius(core, const Radius.circular(r)), core, amber: true);
  }

  @override
  bool shouldRepaint(_OrbPainter old) => true;
}
