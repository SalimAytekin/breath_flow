import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/application/gains.dart';
import '../../features/body/domain/checkpoint.dart';
import '../../features/body/ui/body_common.dart';
import '../../features/body/ui/checkpoint_screen.dart';
import '../../features/body/ui/gains_widgets.dart';
import '../../features/body/ui/journey_widgets.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/ev_trend_chart.dart';
import '../widgets/evenly_widgets.dart';
import 'progress_meadow.dart';

/// Toplamlar: kutu yok, her tür bir cümle. Satır başındaki işaret çayırdakiyle
/// aynıdır; yaprak antrenmanı, halka nefesi anlatır.
class ProgressTotals extends StatelessWidget {
  final BodyProgress progress;
  const ProgressTotals({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final p = progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p.bodySessions > 0)
          _line(context, MeadowMark.leaf, GlassColors.mintText, [
            (p.bodySessions, 'ev.progress.sessions'.tr()),
            (p.bodyMinutes, 'ev.progress.minutes'.tr()),
          ]),
        if (p.bodySessions > 0 && p.mindSessions > 0) const SizedBox(height: 6),
        if (p.mindSessions > 0)
          _line(context, MeadowMark.ring, GlassColors.amber, [
            (p.mindSessions, 'ev.progress.breathSessions'.tr()),
            (p.mindMinutes, 'ev.progress.breathMinutes'.tr()),
          ]),
      ],
    );
  }

  static TextStyle get _number => EvenlyText.display.copyWith(fontSize: 22, height: 1.35);

  static Widget _line(BuildContext context, MeadowMark mark, Color color, List<(int, String)> parts) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // İşaret ilk satırın ortasında durur.
        SizedBox(height: glassTextHeight(context, [('0', _number)], 100), child: Center(child: MeadowMarkIcon(mark))),
        const SizedBox(width: 12),
        Expanded(
          child: Wrap(
            spacing: 18,
            children: [
              for (final (v, label) in parts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    EvCountUp(v, style: _number.copyWith(color: color)),
                    const SizedBox(width: 6),
                    Flexible(child: Text(label, style: GlassType.body)),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Kontrol testleri: her test başlangıçtan bugüne kat edilen yol. Halka ilk
/// ölçüm, ışık son ölçüm; aradaki çizgi değişimin kendisi. Dokununca bütün
/// ölçümler zaman içinde açılır.
class ProgressTests extends StatefulWidget {
  final List<CheckpointResult> results;
  final int? due;
  const ProgressTests({super.key, required this.results, this.due});

  static List<CheckTest> testsIn(List<CheckpointResult> results) => [
    for (final t in CheckTest.values)
      if (results.any((r) => r.values.containsKey(t))) t,
  ];

  /// Bölümün cümlesi: başlangıca göre kaç testte daha iyi. İki ölçüm yoksa null.
  static String? summary(List<CheckpointResult> results) {
    final d = [for (final t in testsIn(results)) deltaOf(results, t)].whereType<CheckDelta>().toList();
    if (d.isEmpty) return null;
    final better = d.where((x) => x.improved).length;
    return better > 0 ? 'ev.check.doneImproved'.tr(args: ['$better']) : 'ev.check.doneSteady'.tr();
  }

  /// İlk ve son ölçüm arasındaki fark (aynı şınav varyasyonu içinde).
  static CheckDelta? deltaOf(List<CheckpointResult> results, CheckTest t) {
    final s = Checkpoints.series(results, t);
    return s.length < 2 ? null : CheckDelta(t, s.first.$2, s.last.$2);
  }

  @override
  State<ProgressTests> createState() => _ProgressTestsState();
}

class _ProgressTestsState extends State<ProgressTests> {
  CheckTest? _open;

  @override
  Widget build(BuildContext context) {
    final tests = ProgressTests.testsIn(widget.results);
    final due = widget.due;
    final begin =
        due == null
            ? null
            : GlassButton(
              'ev.check.begin'.tr(),
              icon: Icons.flag_rounded,
              kind: GlassButtonKind.amber,
              onPressed: () => openCheckpoint(context, due),
            );
    if (tests.isEmpty) {
      return GlassPanel(
        tone: GlassTone.amber,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('ev.progress.testsEmpty'.tr(), style: GlassType.body),
            if (begin != null) ...[const SizedBox(height: 16), begin],
          ],
        ),
      );
    }
    return GlassPanel(
      tone: GlassTone.amber,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final t in tests)
            _TestPath(
              test: t,
              series: Checkpoints.series(widget.results, t),
              delta: ProgressTests.deltaOf(widget.results, t),
              open: t == _open,
              onTap: () => setState(() => _open = t == _open ? null : t),
            ),
          if (begin != null) Padding(padding: const EdgeInsets.fromLTRB(GlassSpace.inset, 8, GlassSpace.inset, 14), child: begin),
        ],
      ),
    );
  }
}

class _TestPath extends StatelessWidget {
  final CheckTest test;
  final List<(DateTime, int)> series;
  final CheckDelta? delta;
  final bool open;
  final VoidCallback onTap;
  const _TestPath({required this.test, required this.series, required this.delta, required this.open, required this.onTap});

  /// Değerin yoldaki yeri (0..1). Sağa gitmek her zaman daha iyi. Tekrar ve
  /// sürede sıfırdan başlar, böylece uzunluk yanıltmaz; ölçekli testlerde
  /// ölçeğin tamamı kullanılır.
  double _at(int v) {
    final s = checkSpecs[test]!;
    if (s.kind == CheckKind.scale) {
      final k = (v - s.min) / (s.max - s.min);
      return s.higherIsBetter ? k : 1 - k;
    }
    final most = series.map((e) => e.$2).fold(1, math.max);
    return v / (most * 1.12);
  }

  @override
  Widget build(BuildContext context) {
    final d = delta;
    final first = checkValueLabel(test, series.first.$2), last = checkValueLabel(test, series.last.$2);
    // Kontrol testi sonuç ekranındaki sözlerin aynısı.
    final verdict =
        d == null
            ? 'ev.progress.needTwo'.tr()
            : d.improved
            ? (d.percent != null ? 'ev.check.better'.tr(args: ['${d.percent}']) : 'ev.check.up'.tr())
            : (d.change == 0 ? 'ev.check.same' : 'ev.check.lower').tr();
    final good = d?.improved ?? false;
    final lower = !checkSpecs[test]!.higherIsBetter;
    final can = series.length > 1;
    final head = Semantics(
      container: true,
      button: can,
      expanded: can ? open : null,
      label: [checkName(test), if (d != null) '$first → $last' else last, verdict, if (lower) 'ev.progress.lowerBetter'.tr()].join('. '),
      excludeSemantics: true,
      onTap: can ? onTap : null,
      child: GlassTouch(
        borderRadius: BorderRadius.zero,
        strength: 0.10,
        onTap: can ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(GlassSpace.inset, 12, GlassSpace.inset, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(checkName(test), style: GlassType.strong(15))),
                  if (can) ...[
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 220),
                      child: const Icon(Icons.expand_more_rounded, size: 20, color: GlassColors.textSoft),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 26,
                child: GlassReveal(
                  value: 1,
                  from: 0,
                  duration: const Duration(milliseconds: 1100),
                  builder: (_, t) => CustomPaint(painter: _PathPainter([for (final e in series) _at(e.$2)], t)),
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 14,
                runSpacing: 2,
                children: [
                  Text.rich(
                    TextSpan(children: [if (d != null) TextSpan(text: '$first  →  '), TextSpan(text: last, style: GlassType.strong(14))]),
                    style: GlassType.soft,
                  ),
                  Text(verdict, style: good ? GlassType.strong(14).copyWith(color: GlassColors.mintText) : GlassType.soft),
                ],
              ),
              if (lower) Text('ev.progress.lowerBetter'.tr(), style: GlassType.soft.copyWith(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        head,
        AnimatedSize(
          duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child:
              open && can
                  ? Padding(
                    padding: const EdgeInsets.fromLTRB(GlassSpace.inset, 0, GlassSpace.inset, 14),
                    child: EvTrendChart(
                      points: [for (final s in series) (s.$1, s.$2.toDouble())],
                      color: GlassColors.amber,
                      height: 128,
                      format: (v) => checkValueLabel(test, v.round()),
                    ),
                  )
                  : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _PathPainter extends CustomPainter {
  /// Ölçümlerin yoldaki yerleri, eskiden yeniye.
  final List<double> at;
  final double t;
  const _PathPainter(this.at, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    double x(double k) => 6 + (size.width - 12) * k.clamp(0.0, 1.0);
    canvas.drawLine(
      Offset(6, y),
      Offset(size.width - 6, y),
      Paint()
        ..color = const Color(0x3DEBD9C0)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    final from = Offset(x(at.first), y), end = Offset(x(at.last), y);
    final now = Offset.lerp(from, end, t)!;
    if ((end - from).distance > 1 && t > 0) {
      canvas.drawLine(
        from,
        now,
        Paint()
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: end.dx > from.dx ? const [Color(0x66EBB67E), GlassColors.amber] : const [GlassColors.amber, Color(0x66EBB67E)],
          ).createShader(Rect.fromPoints(from, end).inflate(1)),
      );
    }
    final ring =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = GlassColors.amber;
    // Aradaki ölçümler küçük izler; ilk ölçüm halka.
    for (final k in at.skip(1).take(math.max(0, at.length - 2))) {
      canvas.drawCircle(Offset(x(k), y), 1.8, Paint()..color = const Color(0xFF3A2A18));
    }
    if (at.length > 1) {
      canvas.drawCircle(from, 5, Paint()..color = const Color(0xFF2A241B));
      canvas.drawCircle(from, 5, ring);
    }
    final halo = Rect.fromCircle(center: now, radius: 13);
    canvas.drawCircle(
      now,
      13,
      Paint()..shader = RadialGradient(colors: [GlassColors.amber.withValues(alpha: 0.6), GlassColors.amber.withValues(alpha: 0)]).createShader(halo),
    );
    canvas.drawCircle(now, 5.5, Paint()..color = const Color(0xFFFBE7CB));
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.t != t || !_same(old.at, at);

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Rozetler: son yanan ışık ve sıradaki. Altta bütün rozetler küçük ışıklar
/// olarak dizilir; kaçının yandığı tek bakışta görünür.
class ProgressBadges extends StatelessWidget {
  final List<MilestoneState> all;
  const ProgressBadges({super.key, required this.all});

  @override
  Widget build(BuildContext context) {
    final (last, next) = badgeHighlights(all);
    return LayoutBuilder(
      builder: (context, c) {
        final wide = glassRoomy(context, c.maxWidth, 300);
        final slots = [
          if (last != null) BadgeLight(title: 'ev.badge.lastEarned'.tr(), state: last),
          if (next != null) BadgeLight(title: 'ev.badge.next'.tr(), state: next),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (slots.length == 1)
              BadgeLight(title: slots.single.title, state: slots.single.state, beside: wide)
            else if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, s) in slots.indexed) ...[if (i > 0) const SizedBox(width: 14), Expanded(child: s)],
                ],
              )
            else
              for (final (i, s) in slots.indexed) ...[if (i > 0) const SizedBox(height: 16), s],
            const SizedBox(height: 18),
            ExcludeSemantics(child: SizedBox(height: 16, child: CustomPaint(painter: _LightsPainter([for (final m in all) m.ratio])))),
          ],
        );
      },
    );
  }
}

/// Tek rozet: kazanılan yanar; sıradakinin çevresindeki halka ne kadar yol
/// kaldığını gösterir.
class BadgeLight extends StatelessWidget {
  final String title;
  final MilestoneState state;

  /// Tek başınaysa yazı madalyanın yanında durur.
  final bool beside;
  const BadgeLight({super.key, required this.title, required this.state, this.beside = false});

  @override
  Widget build(BuildContext context) {
    final done = state.done;
    final name = 'ev.badge.${state.m.name}'.tr(), sub = 'ev.badge.${state.m.name}Sub'.tr();
    final medal = SizedBox.square(
      dimension: 64,
      child: GlassReveal(
        value: done ? 1 : state.ratio,
        from: 0,
        duration: const Duration(milliseconds: 1000),
        builder:
            (_, v) => CustomPaint(
              painter: _MedalPainter(v, done),
              child: Icon(milestoneIcon(state.m), size: 26, color: done ? GlassColors.onMint : GlassColors.textSoft),
            ),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GlassType.soft.copyWith(fontSize: 12)),
        Text(name, style: GlassType.strong(15)),
        Text(done ? sub : '$sub · ${state.current} / ${state.target}', style: GlassType.soft),
      ],
    );
    return Semantics(
      container: true,
      label: '$title. $name. $sub${done ? '' : '. ${state.current} / ${state.target}'}',
      excludeSemantics: true,
      child:
          beside
              ? Row(children: [medal, const SizedBox(width: 16), Expanded(child: text)])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [medal, const SizedBox(height: 10), text]),
    );
  }
}

class _MedalPainter extends CustomPainter {
  final double v;
  final bool done;
  const _MedalPainter(this.v, this.done);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 3;
    final box = Rect.fromCircle(center: c, radius: r);
    if (done) {
      final halo = Rect.fromCircle(center: c, radius: r + 16);
      canvas.drawCircle(
        c,
        r + 16,
        Paint()
          ..shader = RadialGradient(
            colors: [GlassColors.mint.withValues(alpha: 0.42 * v), GlassColors.mint.withValues(alpha: 0)],
            stops: const [0.45, 1],
          ).createShader(halo),
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFBDEBCB), Color(0xFF79BE95)],
          ).createShader(box),
      );
      GlassPainter.paintEdge(canvas, RRect.fromRectAndRadius(box, Radius.circular(r)), box);
      return;
    }
    canvas.drawCircle(c, r, Paint()..color = const Color(0x14EDF7F0));
    final ring =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, ring..color = GlassColors.trackOff);
    if (v > 0) canvas.drawArc(box, -math.pi / 2, math.pi * 2 * v, false, ring..color = GlassColors.mint);
  }

  @override
  bool shouldRepaint(_MedalPainter old) => old.v != v || old.done != done;
}

class _LightsPainter extends CustomPainter {
  final List<double> ratios;
  const _LightsPainter(this.ratios);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2, step = (size.width - 16) / math.max(1, ratios.length - 1);
    canvas.drawLine(Offset(8, y), Offset(size.width - 8, y), Paint()..color = const Color(0x24EDF7F0));
    for (final (i, r) in ratios.indexed) {
      final c = Offset(8 + step * i, y);
      if (r >= 1) {
        final h = Rect.fromCircle(center: c, radius: 8);
        canvas.drawCircle(
          c,
          8,
          Paint()..shader = RadialGradient(colors: [GlassColors.mint.withValues(alpha: 0.6), GlassColors.mint.withValues(alpha: 0)]).createShader(h),
        );
        canvas.drawCircle(c, 3.4, Paint()..color = const Color(0xFFD3F4DE));
      } else {
        canvas.drawCircle(c, 3, Paint()..color = const Color(0xFF15241C));
        canvas.drawCircle(
          c,
          3,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = const Color(0xFF7F9A8B),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_LightsPainter old) => old.ratios.join() != ratios.join();
}

/// Yolculuktaki yer: hafta hafta bölünmüş yol; dokununca harita açılır.
class ProgressJourney extends StatelessWidget {
  const ProgressJourney({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<BodyProgress>();
    context.watch<BodyProfile>();
    final plan = journeyPlan(context);
    final pos = journeyPosition(context, plan);
    final phase = plan.phaseAt(pos.week).phase;
    final weeks = math.max(1, plan.totalWeeks);
    final week = 'ev.journey.weekN'.tr(args: ['${pos.week + 1}']);
    final here = 'ev.journey.thisWeek'.tr(args: ['${pos.day}', '${plan.week.length}']);
    void open() => Navigator.of(context).push(EvPageRoute(builder: (_) => const JourneyMapScreen()));
    return Semantics(
      button: true,
      label: '$week, ${phaseLabel(phase)}. $here. ${'ev.journey.map'.tr()}',
      excludeSemantics: true,
      onTap: open,
      child: GlassPanel(
        tone: GlassTone.mint,
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$week · ${phaseLabel(phase)}', style: GlassType.cardTitle),
            const SizedBox(height: 2),
            Text('ev.journey.phaseDesc.${phase.name}'.tr(), style: GlassType.soft),
            const SizedBox(height: 16),
            GlassTrack(
              value: (pos.week + (plan.week.isEmpty ? 0 : pos.day / plan.week.length)) / weeks,
              groups: [for (var i = 0; i < weeks; i++) plan.phaseAt(i).phase],
              current: pos.week,
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(here, style: GlassType.soft),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('ev.journey.mapShort'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                    const Icon(Icons.chevron_right_rounded, size: 20, color: GlassColors.mintText),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _kg(double v) => '${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1)} kg';

/// Kilo: grafik, ekleme ve yedekleme rızası.
class ProgressWeight extends StatelessWidget {
  const ProgressWeight({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<BodyProfile>();
    final log = profile.weightLog;
    final consent = profile.metricsConsent;
    final change = log.length >= 2 ? log.last.kg - log.first.kg : null;
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            children: [
              Text(log.isEmpty ? 'ev.progress.weight'.tr() : _kg(log.last.kg), style: GlassType.cardTitle),
              if (change != null)
                Text('ev.progress.weightChange'.tr(args: ['${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}']), style: GlassType.strong(14)),
            ],
          ),
          const SizedBox(height: 8),
          if (log.isEmpty)
            Text('ev.progress.weightEmpty'.tr(), style: GlassType.body)
          else ...[
            EvTrendChart(points: [for (final e in log) (e.at, e.kg)], format: _kg, color: GlassColors.mint, height: 132),
            if (log.length < 2) Text('ev.progress.needTwo'.tr(), style: GlassType.soft),
          ],
          const SizedBox(height: 14),
          GlassButton('ev.progress.addWeight'.tr(), icon: Icons.add_rounded, kind: GlassButtonKind.quiet, onPressed: () => showWeightSheet(context)),
          const SizedBox(height: 10),
          MergeSemantics(
            child: Row(
              children: [
                Expanded(child: Text('ev.progress.weightBackup'.tr(), style: GlassType.body)),
                Switch(value: consent, activeThumbColor: GlassColors.mint, onChanged: (v) => context.read<BodyProfile>().setMetricsConsent(v)),
              ],
            ),
          ),
          Text((consent ? 'ev.progress.weightBackupOn' : 'ev.progress.weightPrivate').tr(), style: GlassType.soft.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
