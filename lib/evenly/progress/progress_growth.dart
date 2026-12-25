import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/application/gains.dart';
import '../../features/body/domain/checkpoint.dart';
import '../../features/body/ui/body_common.dart';
import '../../features/body/ui/checkpoint_screen.dart';
import '../../features/body/ui/gains_widgets.dart';
import '../../features/body/ui/journey_widgets.dart';
import '../../providers/auth_provider.dart';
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
        Text('ev.progress.allTime'.tr(), style: GlassType.soft),
        const SizedBox(height: 4),
        if (p.bodySessions > 0)
          _line(context, MeadowMark.leaf, GlassColors.mintText, [
            (p.bodySessions, countText('ev.progress.sessions', p.bodySessions)),
            (p.bodyMinutes, 'ev.progress.minutes'.tr()),
          ]),
        if (p.bodySessions > 0 && p.mindSessions > 0) const SizedBox(height: 6),
        if (p.mindSessions > 0)
          _line(context, MeadowMark.ring, GlassColors.amber, [
            (p.mindSessions, countText('ev.progress.breathSessions', p.mindSessions)),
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

/// Kontrol testleri: her ölçüm bir sütun, son ölçüm parlak. Kesik çizgi
/// başlangıcın yüksekliği; sütunun onu ne kadar geçtiği bakınca görülür.
/// Dokununca bütün ölçümler tarihleriyle açılır.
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
    return better > 0 ? countText('ev.check.doneImproved', better) : 'ev.check.doneSteady'.tr();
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
            _TestRow(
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

class _TestRow extends StatelessWidget {
  final CheckTest test;
  final List<(DateTime, int)> series;
  final CheckDelta? delta;
  final bool open;
  final VoidCallback onTap;
  const _TestRow({required this.test, required this.series, required this.delta, required this.open, required this.onTap});

  /// Sütunların yüksekliği (0..1), sıfırdan başlar: uzunluk yanıltmaz. Ölçekli
  /// testlerde ölçeğin tamamı kullanılır. En çok [_bars] ölçüm: ilki ve en yeniler.
  static const _bars = 7;
  List<double> get _heights {
    final spec = checkSpecs[test]!;
    final v = [for (final e in series) e.$2];
    final most = spec.kind == CheckKind.scale ? spec.max : math.max(1, v.reduce(math.max));
    final shown = v.length <= _bars ? v : [v.first, ...v.skip(v.length - _bars + 1)];
    return [for (final x in shown) x / most];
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(children: [if (d != null) TextSpan(text: '$first  →  '), TextSpan(text: last, style: GlassType.strong(16))]),
                          style: GlassType.soft,
                        ),
                        const SizedBox(height: 2),
                        Text(verdict, style: good ? GlassType.strong(14).copyWith(color: GlassColors.mintText) : GlassType.soft),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 112,
                    height: 50,
                    child: GlassReveal(
                      value: 1,
                      from: 0,
                      duration: const Duration(milliseconds: 1000),
                      builder: (_, t) => CustomPaint(painter: _BarsPainter(_heights, t)),
                    ),
                  ),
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
                      height: 132,
                      semanticsLabel: checkName(test),
                      // Otur-uzan'ın basamakları söz, sayı değil.
                      axis: test == CheckTest.sitReach ? null : (v) => '${v.round()}',
                      format: (v) => checkValueLabel(test, v.round()),
                    ),
                  )
                  : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  /// Sütun yükseklikleri, eskiden yeniye.
  final List<double> at;
  final double t;
  const _BarsPainter(this.at, this.t);

  static const _bar = 10.0, _gap = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    const step = _bar + _gap;
    // Sağa yaslı: son ölçüm her satırda aynı yerde durur.
    final x0 = size.width - (at.length * step - _gap);
    final base = size.height - 1, room = size.height - 6;
    canvas.drawLine(Offset(x0 - 4, base), Offset(size.width, base), Paint()..color = const Color(0x40EBD9C0));
    for (final (i, v) in at.indexed) {
      // Sütunlar soldan sağa sırayla yükselir.
      final from = at.length == 1 ? 0.0 : 0.4 * i / (at.length - 1);
      final k = ((t - from) / 0.6).clamp(0.0, 1.0);
      final h = math.max(3.0, room * v.clamp(0.0, 1.0)) * k;
      if (h <= 0) continue;
      final last = i == at.length - 1;
      final box = Rect.fromLTWH(x0 + i * step, base - h, _bar, h);
      if (last) {
        final halo = box.inflate(7);
        canvas.drawRRect(
          RRect.fromRectAndRadius(halo, const Radius.circular(12)),
          Paint()
            ..color = GlassColors.amber.withValues(alpha: 0.22 * k)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndCorners(box, topLeft: const Radius.circular(4), topRight: const Radius.circular(4)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: last ? const [Color(0xFFFBE0BC), GlassColors.amber] : const [Color(0x99EBB67E), Color(0x52EBB67E)],
          ).createShader(box),
      );
    }
    if (at.length < 2) return;
    final y = base - math.max(3.0, room * at.first.clamp(0.0, 1.0));
    final line =
        Paint()
          ..color = const Color(0xCCF5E6CF)
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round;
    for (var x = x0; x < x0 + (size.width - x0) * t; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 2.4, size.width), y), line);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.t != t || !_same(old.at, at);

  static bool _same(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Rozetler: üstte seçili rozetin adı ve durumu, altında on iki rozetin kendi
/// simgeleri. Kazanılanlar dolu, sıradakiler çevrelerindeki halka kadar yakın.
/// Bir simgeye dokununca adı ve koşulu üstte okunur; açılışta sıradaki seçilidir.
class ProgressBadges extends StatefulWidget {
  final List<MilestoneState> all;
  const ProgressBadges({super.key, required this.all});

  @override
  State<ProgressBadges> createState() => _ProgressBadgesState();
}

class _ProgressBadgesState extends State<ProgressBadges> {
  Milestone? _picked;

  @override
  Widget build(BuildContext context) {
    final all = widget.all;
    final (last, next) = badgeHighlights(all);
    final shown = all.where((s) => s.m == _picked).firstOrNull ?? next ?? last ?? all.first;
    String overline(MilestoneState s) =>
        s.m == next?.m
            ? 'ev.badge.next'.tr()
            : s.m == last?.m
            ? 'ev.badge.lastEarned'.tr()
            : 'ev.badge.count'.tr(args: ['${math.min(s.current, s.target)}', '${s.target}']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BadgeLight(key: ValueKey(shown.m), title: overline(shown), state: shown),
        const SizedBox(height: 14),
        for (final row in [all.take(6), all.skip(6)])
          Row(
            children: [
              for (final s in row)
                Expanded(
                  child: _BadgeDot(
                    state: s,
                    selected: s.m == shown.m,
                    onTap: () {
                      if (s.m != shown.m) GlassHaptics.selection();
                      setState(() => _picked = s.m);
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

String _badgeSays(MilestoneState s) =>
    '${'ev.badge.${s.m.name}'.tr()}. ${'ev.badge.${s.m.name}Sub'.tr()}. ${math.min(s.current, s.target)} / ${s.target}';

class _BadgeDot extends StatelessWidget {
  final MilestoneState state;
  final bool selected;
  final VoidCallback onTap;
  const _BadgeDot({required this.state, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    label: _badgeSays(state),
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 54,
        child: Center(
          child: SizedBox.square(
            dimension: 44,
            child: CustomPaint(
              painter: _MedalPainter(state.ratio, state.done, selected: selected, halo: false),
              child: Icon(milestoneIcon(state.m), size: 19, color: state.done ? GlassColors.onMint : GlassColors.textSoft),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tek rozet: kazanılan yanar; sıradakinin çevresindeki halka ne kadar yol
/// kaldığını gösterir.
class BadgeLight extends StatelessWidget {
  final String title;
  final MilestoneState state;
  const BadgeLight({super.key, required this.title, required this.state});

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
        Text(done || title.contains('/') ? sub : '$sub · ${state.current} / ${state.target}', style: GlassType.soft),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. ${_badgeSays(state)}',
      excludeSemantics: true,
      child: Row(children: [medal, const SizedBox(width: 16), Expanded(child: text)]),
    );
  }
}

/// Rozetin madalyası tek başına; [halo] kazanılanın çevresindeki ışık.
class BadgeMedal extends StatelessWidget {
  final MilestoneState state;
  final double size;
  final bool halo;
  const BadgeMedal(this.state, {super.key, this.size = 64, this.halo = true});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _MedalPainter(state.done ? 1 : state.ratio, state.done, halo: halo),
      child: Icon(milestoneIcon(state.m), size: size * 0.42, color: state.done ? GlassColors.onMint : GlassColors.textSoft),
    ),
  );
}

class _MedalPainter extends CustomPainter {
  final double v;
  final bool done;
  final bool selected;
  final bool halo;
  const _MedalPainter(this.v, this.done, {this.selected = false, this.halo = true});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 3;
    if (selected) {
      canvas.drawCircle(
        c,
        r + 4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = GlassColors.mintText,
      );
    }
    final box = Rect.fromCircle(center: c, radius: r);
    if (done) {
      final glow = Rect.fromCircle(center: c, radius: r + 16);
      if (halo) {
        canvas.drawCircle(
          c,
          r + 16,
          Paint()
            ..shader = RadialGradient(
              colors: [GlassColors.mint.withValues(alpha: 0.42 * v), GlassColors.mint.withValues(alpha: 0)],
              stops: const [0.45, 1],
            ).createShader(glow),
        );
      }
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
          ..strokeWidth = halo ? 3.4 : 2.6
          ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, ring..color = GlassColors.trackOff);
    if (v > 0) canvas.drawArc(box, -math.pi / 2, math.pi * 2 * v, false, ring..color = GlassColors.mint);
  }

  @override
  bool shouldRepaint(_MedalPainter old) => old.v != v || old.done != done || old.selected != selected;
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
    // Yolculuk haftası takvimle değil seansla ilerler; "bu hafta" hedefinden ayrı okunmalı.
    final note = 'ev.journey.weekNote'.tr(args: ['${plan.week.length}']);
    void open() => Navigator.of(context).push(EvPageRoute(builder: (_) => const JourneyMapScreen()));
    return Semantics(
      button: true,
      label: '$week, ${phaseLabel(phase)}. $here. $note. ${'ev.journey.map'.tr()}',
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
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(here, style: GlassType.strong(14)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('ev.journey.mapShort'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                    const Icon(Icons.chevron_right_rounded, size: 20, color: GlassColors.mintText),
                  ],
                ),
              ],
            ),
            Text(note, style: GlassType.soft.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}


/// Kilo: grafik, ekleme ve yedekleme rızası.
class ProgressWeight extends StatelessWidget {
  const ProgressWeight({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<BodyProfile>();
    final log = profile.weightLog;
    final consent = profile.metricsConsent;
    final signedIn = context.watch<AuthProvider?>()?.isSignedIn ?? true;
    final storage = !consent ? 'ev.progress.weightPrivate' : (signedIn ? 'ev.progress.weightBackupOn' : 'ev.progress.weightBackupPending');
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
              Text(log.isEmpty ? 'ev.progress.weight'.tr() : '${evNumber(log.last.kg, context.locale.toString())} kg', style: GlassType.cardTitle),
              if (change != null)
                Text('ev.progress.weightChange'.tr(args: ['${change > 0 ? '+' : ''}${evNumber(change, context.locale.toString())}']), style: GlassType.strong(14)),
            ],
          ),
          const SizedBox(height: 8),
          if (log.isEmpty)
            Text('ev.progress.weightEmpty'.tr(), style: GlassType.body)
          else ...[
            EvTrendChart(
              points: [for (final e in log) (e.at, e.kg)],
              format: (v) => '${evNumber(v, context.locale.toString())} kg',
              axis: (v) => NumberFormat('0.0', context.locale.toString()).format(v),
              color: GlassColors.mint,
              height: 136,
              semanticsLabel: 'ev.progress.weight'.tr(),
            ),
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
          Text(storage.tr(), style: GlassType.soft.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
