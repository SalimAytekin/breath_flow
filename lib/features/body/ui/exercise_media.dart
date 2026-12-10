import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../domain/body_models.dart';
import 'body_labels.dart';

/// Hareket görseli. [Exercise.media] ya da `exercises/<id>.webp` varsa o
/// gösterilir, yoksa kategori rengiyle çizilen GEÇİCİ bir yer tutucu.
///
/// [animate] açıksa ve hareketin başka pozları (`exercises/<id>_b.webp`,
/// `_c`, `_d`) varsa pozlar sırayla yumuşakça yer değiştirir; her poz geçişi
/// [cycle]'ın yarısı kadar sürer (iki pozda bir tur = [cycle]). Böylece video
/// olmadan hareketin akışı görünür. "Animasyonları azalt" açıksa yalnızca ilk
/// poz gösterilir.
class ExerciseMedia extends StatefulWidget {
  final Exercise exercise;
  final double height;
  final double radius;
  final bool showLabel;
  final bool animate;
  final Duration cycle;
  const ExerciseMedia({
    super.key,
    required this.exercise,
    this.height = 200,
    this.radius = 20,
    this.showLabel = true,
    this.animate = false,
    this.cycle = const Duration(milliseconds: 3000),
  });

  @override
  State<ExerciseMedia> createState() => _ExerciseMediaState();
}

class _ExerciseMediaState extends State<ExerciseMedia> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  List<String> get _frames => widget.exercise.media != null ? const [] : EvenlyAssets.exerciseFrames(widget.exercise.id);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ExerciseMedia old) {
    super.didUpdateWidget(old);
    if (old.exercise.id != widget.exercise.id || old.animate != widget.animate || old.cycle != widget.cycle) _sync();
  }

  void _sync() {
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final frames = _frames.length;
    final want = widget.animate && !still && frames > 1;
    if (want) {
      final c = _c ??= AnimationController(vsync: this);
      c.duration = widget.cycle * (frames / 2);
      if (!c.isAnimating) c.repeat();
    } else {
      _c?.stop();
      _c?.value = 0;
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  /// Döngüde her poz bir dilim: dilimin ilk %60'ında poz bekler, kalan
  /// %40'ında bir sonrakine yumuşakça geçer (sondan sonra ilk poza döner).
  static (int, int, double) _blend(double t, int n) {
    final x = (t * n) % n;
    final i = x.floor() % n;
    final local = x - x.floor();
    final fade = Curves.easeInOut.transform(((local - 0.6) / 0.4).clamp(0.0, 1.0));
    return (i, (i + 1) % n, fade);
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final c = exercise.category.color;
    final slot = EvenlyAssets.exercise(exercise.id);
    final media = exercise.media ?? (EvenlyAssets.has(slot) ? slot.path : null);
    final frames = _frames;
    final controller = _c;
    Widget img(String path) => Image.asset(path, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => _placeholder(c));
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: media == null
            ? _placeholder(c)
            : (frames.length < 2 || controller == null || !controller.isAnimating)
                ? img(media)
                : AnimatedBuilder(
                    animation: controller,
                    builder: (_, __) {
                      final (from, to, fade) = _blend(controller.value, frames.length);
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          img(frames[from]),
                          if (fade > 0) Opacity(opacity: fade, child: img(frames[to])),
                        ],
                      );
                    },
                  ),
      ),
    );
  }

  Widget _placeholder(Color c) {
    final height = widget.height;
    final exercise = widget.exercise;
    final showLabel = widget.showLabel;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(EvenlyColors.surface, c, 0.22)!, EvenlyColors.surface],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -height * 0.15,
            bottom: -height * 0.2,
            child: Icon(exercise.category.icon, size: height * 0.9, color: c.withValues(alpha: 0.10)),
          ),
          Center(child: Icon(exercise.category.icon, size: height * 0.28, color: c.withValues(alpha: 0.85))),
          if (showLabel && height >= 120)
            Positioned(
              left: 12,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(6)),
                child: Text('ev.media.placeholder'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textMuted, fontSize: 11)),
              ),
            ),
        ],
      ),
    );
  }
}
