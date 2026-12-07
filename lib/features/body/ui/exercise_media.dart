import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../domain/body_models.dart';
import 'body_labels.dart';

/// Hareket görseli. [Exercise.media] ya da `exercises/<id>.webp` varsa o
/// gösterilir, yoksa kategori rengiyle çizilen GEÇİCİ bir yer tutucu.
///
/// [animate] açıksa ve hareketin ikinci pozu (`exercises/<id>_b.webp`) varsa
/// iki poz [cycle] süresinde yumuşakça yer değiştirir: başlangıç → bitiş →
/// başlangıç. Böylece video olmadan hareketin yönü görünür. "Animasyonları
/// azalt" açıksa yalnızca ilk poz gösterilir.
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

  String? get _endPath {
    final end = EvenlyAssets.exerciseEnd(widget.exercise.id);
    return EvenlyAssets.has(end) ? end.path : null;
  }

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
    final want = widget.animate && !still && _endPath != null;
    if (want) {
      final c = _c ??= AnimationController(vsync: this);
      c.duration = widget.cycle;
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

  /// 0..1 döngüde bitiş pozunun görünürlüğü: başta ve sonda bekler.
  static double _endOpacity(double t) {
    double ramp(double a, double b, double x) => ((x - a) / (b - a)).clamp(0.0, 1.0);
    final up = Curves.easeInOut.transform(ramp(0.25, 0.45, t));
    final down = Curves.easeInOut.transform(ramp(0.75, 0.95, t));
    return up - down;
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final c = exercise.category.color;
    final slot = EvenlyAssets.exercise(exercise.id);
    final media = exercise.media ?? (EvenlyAssets.has(slot) ? slot.path : null);
    final end = _endPath;
    final controller = _c;
    Widget img(String path) => Image.asset(path, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => _placeholder(c));
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: media == null
            ? _placeholder(c)
            : (end == null || controller == null || !controller.isAnimating)
                ? img(media)
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      img(media),
                      AnimatedBuilder(
                        animation: controller,
                        builder: (_, child) => Opacity(opacity: _endOpacity(controller.value), child: child),
                        child: img(end),
                      ),
                    ],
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
