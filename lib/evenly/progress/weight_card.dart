import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/domain/strength.dart';
import '../../features/body/ui/body_common.dart' show showWeightSheet;
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'move_progress.dart' show evDay;
import 'progress_growth.dart' show ProgressWeight;

/// Kilonun kısa hali: soluk noktalar tartı, kalın çizgi asıl gidiş, kesik çizgi hedef.
/// Dokununca bütün kayıtlar ve yedek ayarı açılır ([WeightScreen]).
class WeightCard extends StatelessWidget {
  const WeightCard({super.key});

  /// Kartta en çok bu kadar gün çizilir; tamamı [WeightScreen]'de.
  static const days = 120;

  static String signed(double v, String locale) => '${v > 0.04 ? '+' : (v < -0.04 ? '−' : '')}${evNumber(v.abs(), locale)}';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BodyProfile>(), locale = context.locale.toString();
    void open() => Navigator.of(context).push(EvPageRoute(builder: (_) => const WeightScreen()));
    if (p.weightLog.isEmpty) {
      return GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('ev.progress.weightMore'.tr(), style: GlassType.body),
            const SizedBox(height: 14),
            GlassButton('ev.progress.addWeight'.tr(), icon: Icons.add_rounded, kind: GlassButtonKind.quiet, onPressed: () => showWeightSheet(context)),
          ],
        ),
      );
    }
    final from = p.weightLog.last.at.subtract(const Duration(days: days));
    final log = [for (final e in p.weightLog) if (!e.at.isBefore(from)) (e.at, e.kg)];
    final trend = weightTrend(log), rate = weeklyWeightChange(log, trend);
    // Büyük sayı kullanıcının yazdığı son tartıdır; ortalama yalnız çizgide ve değişimde.
    final now = log.last.$2, goal = p.targetWeightKg, left = goal == null ? null : now - goal;
    final goalText = left == null ? null : (left <= 0.05 ? 'ev.progress.weightReached'.tr() : 'ev.progress.weightToGo'.tr(args: [evNumber(left, locale)]));
    // Hedefe yaklaşan değişim renklidir; hedefi olmayanın değişimi yorumsuz yazılır.
    final good = rate != null && left != null && rate < -0.04;
    final chart = log.length > 1 && log.last.$1.difference(log.first.$1).inHours > 0;
    final rateText = rate == null ? null : 'ev.progress.weightRate'.tr(args: [signed(rate, locale)]);
    final value = '${evNumber(now, locale)} kg';
    return Semantics(
      button: true,
      label: ['ev.energy.sheetTitle'.tr(), value, if (rateText != null) rateText, if (goalText != null) goalText].join(', '),
      excludeSemantics: true,
      onTap: open,
      child: GlassPanel(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 16,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(evNumber(now, locale), style: EvenlyText.display.copyWith(fontSize: 40, height: 1)),
                    Padding(padding: const EdgeInsets.only(left: 6, bottom: 3), child: Text('kg', style: GlassType.strong(17))),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (rateText != null) Text(rateText, style: GlassType.strong(15).copyWith(color: good ? GlassColors.mintText : null)),
                    if (goalText != null) Text(goalText, style: GlassType.soft),
                  ],
                ),
              ],
            ),
            if (chart) ...[
              const SizedBox(height: 14),
              SizedBox(
                height: 158,
                child: CustomPaint(
                  painter: _WeightPainter(
                    log: log,
                    trend: trend,
                    goal: goal,
                    goalLabel: goal == null ? '' : 'ev.progress.weightGoal'.tr(args: [evNumber(goal, locale)]),
                    first: evDay(log.first.$1, locale),
                    last: evDay(log.last.$1, locale),
                    label: DefaultTextStyle.of(context).style.merge(GlassType.soft.copyWith(fontSize: 12)),
                    scaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text((log.length < 4 ? 'ev.progress.weightMore' : 'ev.progress.weightNote').tr(), style: GlassType.soft),
          ],
        ),
      ),
    );
  }
}

/// Henüz kilo yazmamış kişiye örnek gidiş: sayı ve tarih yazmaz.
class WeightSketch extends StatelessWidget {
  final bool up;
  const WeightSketch({super.key, this.up = false});

  static const _swing = [0.0, 0.5, -0.4, 0.3, -0.2, 0.6, -0.5, 0.1, 0.4, -0.3, 0.2, -0.4, 0.5, 0.0];

  @override
  Widget build(BuildContext context) {
    final start = DateTime(2026), side = up ? 1 : -1;
    final log = [for (final (i, s) in _swing.indexed) (start.add(Duration(days: 4 * i)), 80 + side * 0.3 * i + s)];
    return CustomPaint(
      painter: _WeightPainter(
        log: log,
        trend: weightTrend(log),
        goal: null,
        goalLabel: '',
        first: '',
        last: '',
        label: GlassType.soft.copyWith(fontSize: 1),
        scaler: TextScaler.noScaling,
      ),
    );
  }
}

class _WeightPainter extends CustomPainter {
  final List<(DateTime, double)> log;
  final List<double> trend;
  final double? goal;
  final String goalLabel, first, last;
  final TextStyle label;
  final TextScaler scaler;
  const _WeightPainter({
    required this.log,
    required this.trend,
    required this.goal,
    required this.goalLabel,
    required this.first,
    required this.last,
    required this.label,
    required this.scaler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    TextPainter lay(String s, {Color? color}) =>
        TextPainter(text: TextSpan(text: s, style: label.copyWith(color: color)), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout(maxWidth: size.width);
    final a = lay(first), b = lay(last), g = goal == null ? null : lay(goalLabel, color: GlassColors.amber);
    final values = [for (final e in log) e.$2, ...trend];
    var hi = values.reduce(math.max), lo = values.reduce(math.min);
    // Hedef uzaksa grafiğe girmez: kendi gidişi ezilip düz çizgiye dönmesin.
    final near = goal != null && lo - goal! < math.max(3, (hi - lo) * 1.6);
    if (near) lo = math.min(lo, goal!);
    final pad = math.max(0.4, (hi - lo) * 0.06);
    hi += pad;
    lo -= pad;
    final area = Rect.fromLTRB(3, 4, size.width - 8, size.height - a.height - 6);
    final t0 = log.first.$1.millisecondsSinceEpoch, span = log.last.$1.millisecondsSinceEpoch - t0;
    double x(DateTime d) => area.left + area.width * (d.millisecondsSinceEpoch - t0) / span;
    double y(double kg) => area.bottom - area.height * (kg - lo) / (hi - lo);

    if (near && g != null) {
      final dash = Paint()
        ..color = GlassColors.amber
        ..strokeWidth = 1.5;
      for (var d = area.left; d < area.right; d += 9) {
        canvas.drawLine(Offset(d, y(goal!)), Offset(math.min(d + 5, area.right), y(goal!)), dash);
      }
      g.paint(canvas, Offset(area.left, y(goal!) - g.height - 2));
    }
    final path = Path();
    for (final (i, e) in log.indexed) {
      canvas.drawCircle(Offset(x(e.$1), y(e.$2)), 2.6, Paint()..color = GlassColors.textSoft.withValues(alpha: 0.42));
      i == 0 ? path.moveTo(x(e.$1), y(trend[i])) : path.lineTo(x(e.$1), y(trend[i]));
    }
    final fill =
        Path.from(path)
          ..lineTo(area.right, area.bottom)
          ..lineTo(area.left, area.bottom)
          ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [GlassColors.mint.withValues(alpha: 0.24), GlassColors.mint.withValues(alpha: 0)],
        ).createShader(area),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = GlassColors.mint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final end = Offset(x(log.last.$1), y(trend.last));
    canvas.drawCircle(
      end,
      11,
      Paint()
        ..color = GlassColors.mint.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(end, 5, Paint()..color = const Color(0xFFE6F7EC));
    a.paint(canvas, Offset(area.left, size.height - a.height));
    if (a.width + b.width + 16 < size.width) b.paint(canvas, Offset(size.width - b.width, size.height - b.height));
  }

  @override
  bool shouldRepaint(_WeightPainter old) => old.log.length != log.length || old.trend.last != trend.last || old.goal != goal || old.goalLabel != goalLabel || old.scaler != scaler;
}

/// Kilo sayfası: tarihli grafik, ekleme ve yedekleme rızası.
class WeightScreen extends StatelessWidget {
  const WeightScreen({super.key});

  @override
  Widget build(BuildContext context) => EvPage(
    title: 'ev.energy.sheetTitle'.tr(),
    child: ListView(padding: const EdgeInsets.fromLTRB(GlassSpace.page, 8, GlassSpace.page, 32), children: const [ProgressWeight()]),
  );
}
