import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_celebration.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import '../domain/checkpoint.dart';
import 'body_common.dart';
import 'package:breathe_flow/utils/locale_case.dart';

/// Kontrol noktası: başlangıç ve her 4 haftada bir kısa testler.

String checkName(CheckTest t, {PushUpVariant? variant}) =>
    t == CheckTest.pushUp && variant != null ? 'ev.check.pushUpVariant.${variant.name}'.tr() : 'ev.check.name.${t.name}'.tr();

/// Bir test değerinin ekrandaki hali: "13 tekrar", "45 sn", "4/10", "Ayak bileklerime".
String checkValueLabel(CheckTest t, int v) => switch (checkSpecs[t]!.kind) {
  CheckKind.timedReps || CheckKind.maxReps => 'ev.unit.reps'.tr(args: ['$v']),
  CheckKind.hold => 'ev.unit.sec'.tr(args: ['$v']),
  CheckKind.scale => t == CheckTest.sitReach ? 'ev.check.reach.$v'.tr() : 'ev.check.effortVal'.tr(args: ['$v']),
};

/// Bu yolculukta sırası gelmiş, yapılmamış kontrol noktası haftası (yoksa null).
int? dueCheckpointWeek(BuildContext context) {
  final progress = context.read<BodyProgress>();
  if (!progress.onJourney) return null;
  final plan = journeyPlan(context);
  final week = journeyPosition(context, plan).week;
  if (!plan.isCheckpointWeek(week) || progress.checkpointFor(week) != null) return null;
  return week;
}

void openCheckpoint(BuildContext context, int week) =>
    Navigator.of(context).push(EvPageRoute(builder: (_) => CheckpointScreen(week: week)));

/// Bugün sekmesi: kontrol noktası zamanı geldiyse.
class CheckpointDueCard extends StatelessWidget {
  final int week;
  const CheckpointDueCard({super.key, required this.week});

  @override
  Widget build(BuildContext context) {
    final plan = journeyPlan(context);
    final n = testsFor(plan.primary).length;
    return EvCard(
      color: EvenlyColors.surfaceBreath,
      borderColor: EvenlyColors.breath.withValues(alpha: 0.35),
      onTap: () => openCheckpoint(context, week),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.18), shape: BoxShape.circle),
            child: const Icon(Icons.flag_rounded, color: EvenlyColors.breath),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(week == 0 ? 'ev.check.baselineTitle'.tr() : 'ev.check.dueTitle'.tr(), style: EvenlyText.subheading),
                const SizedBox(height: 2),
                Text('ev.check.dueBody'.tr(args: ['$n']), style: EvenlyText.small),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: EvenlyColors.breath),
        ],
      ),
    );
  }
}

class CheckpointScreen extends StatefulWidget {
  final int week;
  const CheckpointScreen({super.key, required this.week});

  @override
  State<CheckpointScreen> createState() => _CheckpointScreenState();
}

class _CheckpointScreenState extends State<CheckpointScreen> {
  late final List<CheckTest> _tests;
  late final PushUpVariant _variant;
  final Map<CheckTest, int> _values = {};

  /// -1: giriş, 0.._tests.length-1: testler, _tests.length: sonuç.
  int _step = -1;
  CheckpointResult? _saved;
  CheckpointResult? _baseline;

  @override
  void initState() {
    super.initState();
    final profile = context.read<BodyProfile>();
    _tests = testsFor(journeyPlan(context).primary);
    _variant = pushUpVariantFor(profile.experience);
    final progress = context.read<BodyProgress>();
    _baseline = Checkpoints.baseline(progress.journeyCheckpoints.where((r) => r.week != widget.week).toList());
  }

  Future<void> _finish() async {
    final r = CheckpointResult(
      at: DateTime.now(),
      week: widget.week,
      values: Map.of(_values),
      pushUpVariant: _values.containsKey(CheckTest.pushUp) ? _variant : null,
    );
    await context.read<BodyProgress>().recordCheckpoint(r);
    if (!mounted) return;
    setState(() {
      _saved = r;
      _step = _tests.length;
    });
  }

  void _next(int? value) {
    final t = _tests[_step];
    if (value == null) {
      _values.remove(t);
    } else {
      _values[t] = value;
    }
    if (_step == _tests.length - 1) {
      _finish();
    } else {
      setState(() => _step++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.week == 0 ? 'ev.check.baselineTitle'.tr() : 'ev.check.weekTitle'.tr(args: ['${widget.week + 1}']);
    final Widget body;
    if (_step < 0) {
      body = _Intro(count: _tests.length, onStart: () => setState(() => _step = 0));
    } else if (_step < _tests.length) {
      final t = _tests[_step];
      body = _TestStep(
        key: ValueKey(t),
        test: t,
        variant: _variant,
        index: _step,
        count: _tests.length,
        last: _step == _tests.length - 1,
        onDone: _next,
      );
    } else {
      body = _Result(result: _saved!, baseline: _baseline, askWeight: journeyPlan(context).primary == Goal.loseWeight);
    }
    return EvPage(
      title: title,
      glow: EvenlyColors.breath,
      child: AnimatedSwitcher(
        duration: MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 320),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a), child: child),
        ),
        child: KeyedSubtree(key: ValueKey(_step), child: body),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  final int count;
  final VoidCallback onStart;
  const _Intro({required this.count, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 32),
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.16), shape: BoxShape.circle),
            child: const Icon(Icons.flag_rounded, color: EvenlyColors.breath, size: 44),
          ),
        ),
        const SizedBox(height: 18),
        Text('ev.check.intro'.tr(args: ['$count']), style: EvenlyText.body.copyWith(color: EvenlyColors.text), textAlign: TextAlign.center),
        const SizedBox(height: 10),
        Text('ev.check.why'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        EvMeta(Icons.health_and_safety_outlined, 'ev.check.safety'.tr(), color: EvenlyColors.textBody, maxLines: 3),
        const SizedBox(height: 24),
        EvButton('ev.check.begin'.tr(), icon: Icons.arrow_forward_rounded, kind: EvButtonKind.breath, onPressed: onStart),
        const SizedBox(height: 8),
        EvButton('ev.check.later'.tr(), kind: EvButtonKind.ghost, onPressed: () => Navigator.of(context).maybePop()),
      ],
    );
  }
}

/// Tek test: açıklama, (varsa) sayaç/kronometre, değer girişi.
class _TestStep extends StatefulWidget {
  final CheckTest test;
  final PushUpVariant variant;
  final int index;
  final int count;
  final bool last;
  final void Function(int? value) onDone;
  const _TestStep({
    super.key,
    required this.test,
    required this.variant,
    required this.index,
    required this.count,
    required this.last,
    required this.onDone,
  });

  @override
  State<_TestStep> createState() => _TestStepState();
}

class _TestStepState extends State<_TestStep> with SingleTickerProviderStateMixin {
  late final CheckSpec _spec = checkSpecs[widget.test]!;
  late final Ticker _ticker = createTicker(_onTick);
  Duration _elapsedTime = Duration.zero;
  int? _value;

  /// Süreli testte sayaç bitti mi / tutmada kronometre durdu mu?
  bool _measured = false;

  bool get _hasClock => _spec.kind == CheckKind.timedReps || _spec.kind == CheckKind.hold || widget.test == CheckTest.march;
  bool get _countdown => _spec.kind != CheckKind.hold;
  int get _elapsed => _elapsedTime.inSeconds;
  bool get _running => _ticker.isActive;

  @override
  void initState() {
    super.initState();
    if (!_hasClock) _measured = true;
    if (_spec.kind == CheckKind.maxReps || _spec.kind == CheckKind.timedReps) _value = null;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  /// Ekran karesine bağlı sayaç: cihazda doğru, testte sahte zamanla ilerler.
  void _onTick(Duration elapsed) {
    final before = _elapsed;
    _elapsedTime = elapsed;
    if (_elapsed >= (_countdown ? _spec.seconds : _spec.max)) {
      _stop();
    } else if (_elapsed != before) {
      setState(() {});
    }
  }

  void _start() {
    HapticFeedback.mediumImpact();
    _ticker.stop();
    _elapsedTime = Duration.zero;
    _ticker.start();
    setState(() => _measured = false);
  }

  void _stop() {
    _ticker.stop();
    HapticFeedback.heavyImpact();
    setState(() {
      _measured = true;
      if (_spec.kind == CheckKind.hold) _value = _elapsed.clamp(_spec.min, _spec.max);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.test;
    final running = _running;
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
      children: [
        Text('ev.check.stepOf'.tr(args: ['${widget.index + 1}', '${widget.count}']).upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.breath)),
        const SizedBox(height: 6),
        Text(checkName(t, variant: widget.variant), style: EvenlyText.title),
        const SizedBox(height: 8),
        Text(t == CheckTest.pushUp ? 'ev.check.how.pushUp.${widget.variant.name}'.tr() : 'ev.check.how.${t.name}'.tr(), style: EvenlyText.body),
        const SizedBox(height: 20),
        if (_hasClock) ...[
          _Clock(
            seconds: _countdown ? (_spec.seconds - _elapsed).clamp(0, _spec.seconds) : _elapsed,
            fraction: _countdown ? (_elapsed / _spec.seconds).clamp(0.0, 1.0) : (_elapsed / _spec.max).clamp(0.0, 1.0),
            running: running,
          ),
          const SizedBox(height: 14),
          if (running)
            EvButton(_countdown ? 'ev.check.stopEarly'.tr() : 'ev.check.stop'.tr(), icon: Icons.stop_rounded, kind: EvButtonKind.secondary, onPressed: _stop)
          else
            EvButton(
              _elapsedTime > Duration.zero ? 'ev.check.restart'.tr() : 'ev.check.startTimer'.tr(),
              icon: Icons.timer_outlined,
              kind: _elapsedTime > Duration.zero ? EvButtonKind.secondary : EvButtonKind.breath,
              onPressed: _start,
            ),
          const SizedBox(height: 20),
        ],
        if (_measured || _spec.kind == CheckKind.maxReps) ...[
          Text(
            switch (_spec.kind) {
              CheckKind.timedReps || CheckKind.maxReps => 'ev.check.enterReps'.tr(),
              CheckKind.hold => 'ev.check.enterHold'.tr(),
              CheckKind.scale => t == CheckTest.sitReach ? 'ev.check.enterReach'.tr() : 'ev.check.enterEffort'.tr(),
            },
            style: EvenlyText.subheading,
          ),
          const SizedBox(height: 12),
          if (_spec.kind == CheckKind.scale)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var v = _spec.min; v <= _spec.max; v++)
                  EvChip(
                    t == CheckTest.sitReach ? 'ev.check.reach.$v'.tr() : '$v',
                    selected: _value == v,
                    accent: EvenlyColors.breath,
                    onTap: () => setState(() => _value = v),
                  ),
              ],
            )
          else
            _Stepper(
              value: _value ?? 0,
              max: _spec.max,
              big: _spec.kind == CheckKind.hold ? 5 : 1,
              label: checkValueLabel(t, _value ?? 0),
              onChanged: (v) => setState(() => _value = v),
            ),
          const SizedBox(height: 24),
          EvButton(
            widget.last ? 'ev.check.finish'.tr() : 'ev.check.saveNext'.tr(),
            kind: EvButtonKind.breath,
            onPressed: _value == null && _spec.kind == CheckKind.scale ? null : () => widget.onDone(_value ?? 0),
          ),
        ],
        const SizedBox(height: 8),
        EvButton('ev.check.skip'.tr(), kind: EvButtonKind.ghost, onPressed: running ? null : () => widget.onDone(null)),
      ],
    );
  }
}

/// Sayaç halkası.
class _Clock extends StatelessWidget {
  final int seconds;
  final double fraction;
  final bool running;
  const _Clock({required this.seconds, required this.fraction, required this.running});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 168,
        height: 168,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: fraction),
                duration: const Duration(milliseconds: 220),
                builder: (_, v, __) => CircularProgressIndicator(
                  value: v,
                  strokeWidth: 8,
                  color: EvenlyColors.breath,
                  backgroundColor: EvenlyColors.surfaceHigh,
                ),
              ),
            ),
            Semantics(
              liveRegion: running,
              child: Text('$seconds', style: EvenlyText.number.copyWith(fontSize: 48)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int value;
  final int max;
  final int big;
  final String label;
  final ValueChanged<int> onChanged;
  const _Stepper({required this.value, required this.max, required this.big, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    void set(int v) {
      HapticFeedback.selectionClick();
      onChanged(v.clamp(0, max));
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(onPressed: value > 0 ? () => set(value - big) : null, icon: const Icon(Icons.remove_rounded), tooltip: '-$big'),
        const SizedBox(width: 12),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120),
            child: Text(label, style: EvenlyText.number.copyWith(fontSize: 28), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filledTonal(onPressed: value < max ? () => set(value + big) : null, icon: const Icon(Icons.add_rounded), tooltip: '+$big'),
      ],
    );
  }
}

/// Sonuç: değerler ve başlangıca göre fark.
class _Result extends StatelessWidget {
  final CheckpointResult result;
  final CheckpointResult? baseline;
  final bool askWeight;
  const _Result({required this.result, required this.baseline, required this.askWeight});

  @override
  Widget build(BuildContext context) {
    final deltas = baseline == null ? const <CheckDelta>[] : Checkpoints.compare(baseline!, result);
    final improved = deltas.where((d) => d.improved).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 32),
      children: [
        Center(
          child: EvCelebration(
            burst: improved.isNotEmpty,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: EvenlyColors.move.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: Icon(improved.isNotEmpty ? Icons.trending_up_rounded : Icons.check_rounded, color: EvenlyColors.move, size: 48),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('ev.check.doneTitle'.tr(), style: EvenlyText.title, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(
          baseline == null
              ? 'ev.check.doneBaseline'.tr()
              : improved.isNotEmpty
              ? 'ev.check.doneImproved'.tr(args: ['${improved.length}'])
              : 'ev.check.doneSteady'.tr(),
          style: EvenlyText.body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        if (result.values.isEmpty)
          Text('ev.check.noneRecorded'.tr(), style: EvenlyText.small, textAlign: TextAlign.center)
        else
          EvCard(
            child: Column(
              children: [
                for (final e in result.values.entries)
                  CheckResultRow(test: e.key, value: e.value, variant: result.pushUpVariant, delta: deltas.where((d) => d.test == e.key).firstOrNull),
              ],
            ),
          ),
        if (askWeight) ...[
          const SizedBox(height: 16),
          EvCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.check.weightPrompt'.tr(), style: EvenlyText.small),
                const SizedBox(height: 10),
                EvButton('ev.progress.addWeight'.tr(), icon: Icons.monitor_weight_outlined, kind: EvButtonKind.secondary, onPressed: () => showWeightSheet(context)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        EvButton('ev.summary.done'.tr(), onPressed: () => Navigator.of(context).maybePop()),
      ],
    );
  }
}

/// Bir test sonucunun satırı; başlangıca göre fark varsa yanında.
class CheckResultRow extends StatelessWidget {
  final CheckTest test;
  final int value;
  final PushUpVariant? variant;
  final CheckDelta? delta;
  const CheckResultRow({super.key, required this.test, required this.value, this.variant, this.delta});

  @override
  Widget build(BuildContext context) {
    final d = delta;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(checkName(test, variant: variant), style: EvenlyText.body.copyWith(color: EvenlyColors.text))),
          Text(checkValueLabel(test, value), style: EvenlyText.bodyStrong),
          if (d != null) ...[
            const SizedBox(width: 8),
            EvTag(
              d.improved
                  ? (d.percent != null ? 'ev.check.better'.tr(args: ['${d.percent}']) : 'ev.check.up'.tr())
                  : d.change == 0
                  ? 'ev.check.same'.tr()
                  : 'ev.check.lower'.tr(),
              color: d.improved ? EvenlyColors.move : EvenlyColors.textMuted,
              icon: d.improved ? Icons.trending_up_rounded : null,
            ),
          ],
        ],
      ),
    );
  }
}
