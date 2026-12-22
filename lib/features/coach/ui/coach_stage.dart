import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart' show evReduceMotion;
import '../application/coach_guide.dart';
import '../engine/movement_analyzer.dart' show CoachState;

/// Kameralı iki ekranın (seans oynatıcısı ve tek hareket) ortak parçaları: durum
/// ışığı, durum etiketi, hareket bilgisi, tek komut ve ilerleme şeridi.

/// Kamera ekranlarının koyu zemini.
const coachDark = Color(0xFF0A1410);

/// Takip durumunun rengi; duraklatılmışken ışık yok.
Color? coachLightOf(CoachState s) => switch (s) {
  CoachState.active => GlassColors.mint,
  CoachState.lost => const Color(0xFFE8705A),
  CoachState.paused => null,
  _ => GlassColors.amber,
};

/// Kameranın çevresindeki durum ışığı. Renk tek başına kalmaz: durum köşede de yazar.
class CoachLight extends StatelessWidget {
  final Color? color;
  final Widget child;
  const CoachLight({super.key, required this.color, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      IgnorePointer(
        child: AnimatedContainer(
          duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 260),
          decoration: BoxDecoration(border: Border.all(color: color ?? Colors.transparent, width: 6)),
        ),
      ),
    ],
  );
}

class CoachStatePill extends StatelessWidget {
  final String text;
  final Color color;
  const CoachStatePill({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xC70A1410), borderRadius: BorderRadius.circular(17)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 9, height: 9, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
            const SizedBox(width: 8),
            Text(text, style: GlassType.strong(14)),
          ],
        ),
      ),
    ),
  );
}

/// Sayacın yanında: hareket, set ve (iki yöne yapılan harekette) tamamlanan taraflar.
class CoachAbout extends StatelessWidget {
  final String? status;
  final String name;
  final String set;
  final Set<String>? sides;
  const CoachAbout({super.key, required this.status, required this.name, required this.set, this.sides});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder:
        (context, box) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (status != null) Text(status!, style: GlassType.strong(16).copyWith(color: GlassColors.amber), textAlign: TextAlign.end),
                Text(name, style: GlassType.strong(19).copyWith(height: 1.2), textAlign: TextAlign.end),
                if (set.isNotEmpty)
                  Text(set, style: EvenlyText.body.copyWith(fontSize: 17, height: 1.3, color: GlassColors.textSoft), textAlign: TextAlign.end),
                if (sides != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Side('ev.live.sideR'.tr(), sides!.contains('right')),
                      const SizedBox(width: 10),
                      _Side('ev.live.sideL'.tr(), sides!.contains('left')),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
  );
}

class _Side extends StatelessWidget {
  final String label;
  final bool done;
  const _Side(this.label, this.done);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(done ? Icons.check_circle_rounded : Icons.radio_button_off_rounded, size: 18, color: done ? GlassColors.mint : GlassColors.textSoft),
      const SizedBox(width: 4),
      Text(label, style: GlassType.strong(16)),
    ],
  );
}

/// Tek komut. Form uyarısında aynı yer boydan boya amber olur: beden kapanmaz, yazı kaymaz.
class CoachCommand extends StatelessWidget {
  final String text;
  final GuideStep? guide;
  final bool warning;
  final int lines;
  const CoachCommand(this.text, {super.key, required this.guide, required this.warning, required this.lines});

  @override
  Widget build(BuildContext context) {
    final color = warning ? GlassColors.onAmber : EvenlyColors.text;
    final narrow = lines > 2; // sayacın yanındaki dar yer
    final arrow = guide?.arrow, countdown = guide?.countdown;
    return AnimatedContainer(
      key: const ValueKey('coach-command'),
      duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 160),
      color: warning ? GlassColors.amber : GlassColors.amber.withValues(alpha: 0),
      padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 14, vertical: narrow ? 2 : 4),
      child: Row(
        children: [
          if (arrow == -1) Icon(Icons.arrow_back_rounded, size: narrow ? 28 : 40, color: color),
          Expanded(child: Center(child: _FitText(text, color: color, lines: lines))),
          if (countdown != null) ...[
            const SizedBox(width: 8),
            Text('$countdown', style: EvenlyText.counter.copyWith(fontSize: 46, color: GlassColors.mint)),
          ],
          if (arrow == 1) Icon(Icons.arrow_forward_rounded, size: narrow ? 28 : 40, color: color),
        ],
      ),
    );
  }
}

/// Sığan en büyük boyda yazar; hiçbir sözcük bölünmez, kesilmez.
class _FitText extends StatelessWidget {
  final String text;
  final Color color;
  final int lines;
  const _FitText(this.text, {required this.color, required this.lines});

  static const _max = 34.0, _min = 12.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      TextStyle style(double s) => EvenlyText.subheading.copyWith(fontSize: s, height: 1.12, color: color);
      final base = DefaultTextStyle.of(context).style;
      bool fits(double s) {
        TextPainter paint(String t, int max) => TextPainter(
          text: TextSpan(text: t, style: base.merge(style(s))),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: max,
        )..layout(maxWidth: box.maxWidth - 1);
        final all = paint(text, lines);
        var ok = !all.didExceedMaxLines && all.height <= box.maxHeight;
        all.dispose();
        for (final w in text.split(' ')) {
          if (!ok) break;
          final p = paint(w, 1);
          ok = !p.didExceedMaxLines;
          p.dispose();
        }
        return ok;
      }

      var s = _max;
      while (s > _min && !fits(s)) {
        s -= 1;
      }
      return Text(text, style: style(s), textAlign: TextAlign.center, maxLines: lines, overflow: TextOverflow.ellipsis);
    },
  );
}

/// Şeridin alt kenarı: hareketin hedefe ne kadar yaklaştığı ya da ölçümün ilerlemesi.
class CoachMeter extends StatelessWidget {
  final double value;
  final Color color;
  const CoachMeter({super.key, required this.value, required this.color});

  static const height = 8.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ColoredBox(
      color: const Color(0xFF22352B),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: math.min(1, math.max(0, value))),
          duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 140),
          builder: (context, v, _) => FractionallySizedBox(widthFactor: v, heightFactor: 1, child: ColoredBox(color: color)),
        ),
      ),
    ),
  );
}
