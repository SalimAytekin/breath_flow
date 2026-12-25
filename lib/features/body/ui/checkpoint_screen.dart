import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_celebration.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../core/storage/local_owner.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/checkpoint.dart';
import 'body_common.dart';

/// Kontrol noktası: başlangıç ve her 4 haftada bir kısa testler.

String checkName(CheckTest t, {PushUpVariant? variant}) =>
    t == CheckTest.pushUp && variant != null ? 'ev.check.pushUpVariant.${variant.name}'.tr() : 'ev.check.name.${t.name}'.tr();

/// Bir test değerinin ekrandaki hali: "13 tekrar", "45 sn", "4/10", "Ayak bileklerime".
String checkValueLabel(CheckTest t, int v) => switch (checkSpecs[t]!.kind) {
  CheckKind.timedReps || CheckKind.maxReps => countText('ev.unit.reps', v),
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

  /// Ekran açıldığında telefondaki kişi; hesap değişirse sonuç kimseye yazılmaz.
  final int _epoch = LocalOwner.epoch.value;
  bool get _mine => _epoch == LocalOwner.epoch.value;

  Future<void> _finish() async {
    if (!_mine) return;
    final r = CheckpointResult(
      at: DateTime.now(),
      week: widget.week,
      values: Map.of(_values),
      pushUpVariant: _values.containsKey(CheckTest.pushUp) ? _variant : null,
    );
    await context.read<BodyProgress>().recordCheckpoint(r);
    AnalyticsService.instance.logEvent('checkpoint_done', {'week': widget.week, 'tests': _values.length});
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
      behindBar: _step < 0,
      child: AnimatedSwitcher(
        duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 280),
        child: KeyedSubtree(key: ValueKey(_step), child: body),
      ),
    );
  }
}

/// Testlerin ekran iskeleti: içerik kayar, düğmeler hep altta ve görünür.
class _StepFrame extends StatelessWidget {
  final List<Widget> children;
  final List<Widget> actions;
  final EdgeInsets padding;
  const _StepFrame({required this.children, required this.actions, this.padding = const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 20)});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(child: ListView(padding: padding, children: children)),
      Padding(
        padding: EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 10 + MediaQuery.paddingOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: actions),
      ),
    ],
  );
}

class _Intro extends StatelessWidget {
  final int count;
  final VoidCallback onStart;
  const _Intro({required this.count, required this.onStart});

  @override
  Widget build(BuildContext context) => _StepFrame(
    padding: const EdgeInsets.only(bottom: 20),
    actions: [
      EvButton('ev.check.begin'.tr(), icon: Icons.arrow_forward_rounded, onPressed: onStart),
      EvTextButton('ev.check.later'.tr(), onPressed: () => Navigator.of(context).maybePop()),
    ],
    children: [
      EvSceneHeader(
        EvenlyAssets.progressCard.path,
        height: EvSceneHeader.fit(context),
        textFrom: 0.64,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ev.check.intro'.tr(args: ['$count']), style: GlassType.cardTitle),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.flag_outlined, color: GlassColors.amber, size: 22),
                const SizedBox(width: 12),
                Expanded(child: Text('ev.check.stopRule'.tr(), style: GlassType.body.copyWith(color: EvenlyColors.text))),
              ],
            ),
            const SizedBox(height: 18),
            Text('ev.check.why'.tr(), style: GlassType.body),
          ],
        ),
      ),
    ],
  );
}

/// Testin duruşunu gösteren hareket görseli (başlangıç pozu). Metnin anlattığı
/// duruşla birebir aynı görsel yoksa boş: yanlış poz göstermektense yazı kalır.
Exercise? _pictureOf(BuildContext context, CheckTest t, PushUpVariant variant) {
  final id = switch (t) {
    CheckTest.sitToStand => 'sit_to_stand',
    CheckTest.pushUp => switch (variant) {
      PushUpVariant.wall => 'wall_push_up',
      PushUpVariant.knee => 'knee_push_up',
      PushUpVariant.full => 'push_up',
    },
    CheckTest.plank => 'plank',
    CheckTest.march => 'march_in_place',
    CheckTest.singleLegStand || CheckTest.ytw || CheckTest.sitReach => null,
  };
  if (id == null) return null;
  try {
    return context.watch<BodyContent>().exercise(id);
  } on ProviderNotFoundException {
    return null;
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
    final started = _elapsedTime > Duration.zero;
    final asks = _measured || _spec.kind == CheckKind.maxReps;
    final picture = _pictureOf(context, t, widget.variant);
    return _StepFrame(
      actions: [
        if (_hasClock && running)
          EvButton(_countdown ? 'ev.check.stopEarly'.tr() : 'ev.check.stop'.tr(), icon: Icons.stop_rounded, onPressed: _stop)
        else if (_hasClock && !started)
          EvButton('ev.check.startTimer'.tr(), icon: Icons.timer_outlined, onPressed: _start)
        else
          EvButton(
            widget.last ? 'ev.check.finish'.tr() : 'ev.check.saveNext'.tr(),
            onPressed: _value == null && _spec.kind == CheckKind.scale ? null : () => widget.onDone(_value ?? 0),
          ),
        EvTextButton('ev.check.skip'.tr(), onPressed: running ? null : () => widget.onDone(null)),
      ],
      children: [
        Text('ev.check.stepOf'.tr(args: ['${widget.index + 1}', '${widget.count}']), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
        const SizedBox(height: 8),
        GlassTrack(value: (widget.index + (asks && !running && started ? 1 : 0.5)) / widget.count),
        const SizedBox(height: 18),
        Text(checkName(t, variant: widget.variant), style: GlassType.hero),
        const SizedBox(height: 8),
        // Süre işlerken yalnız sayaç kalır: okunacak başka bir şey yok.
        if (!running)
          Text(
            t == CheckTest.pushUp ? 'ev.check.how.pushUp.${widget.variant.name}'.tr() : 'ev.check.how.${t.name}'.tr(),
            style: GlassType.body.copyWith(fontSize: 16),
          ),
        if (picture != null && !started) ...[
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: AspectRatio(aspectRatio: 4 / 3, child: LayoutBuilder(builder: (_, c) => ExerciseThumb(picture, width: c.maxWidth))),
            ),
          ),
        ],
        const SizedBox(height: 26),
        if (_hasClock && started) ...[
          _Clock(
            seconds: _countdown ? (_spec.seconds - _elapsed).clamp(0, _spec.seconds) : _elapsed,
            fraction: _countdown ? (_elapsed / _spec.seconds).clamp(0.0, 1.0) : (_elapsed / _spec.max).clamp(0.0, 1.0),
            running: running,
          ),
          if (!running) Center(child: EvTextButton('ev.check.restart'.tr(), onPressed: _start)),
          const SizedBox(height: 18),
        ],
        if (asks && !running) ...[
          Text(
            switch (_spec.kind) {
              CheckKind.timedReps || CheckKind.maxReps => 'ev.check.enterReps'.tr(),
              CheckKind.hold => 'ev.check.enterHold'.tr(),
              CheckKind.scale => t == CheckTest.sitReach ? 'ev.check.enterReach'.tr() : 'ev.check.enterEffort'.tr(),
            },
            style: GlassType.section,
          ),
          const SizedBox(height: 14),
          if (_spec.kind == CheckKind.scale)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var v = _spec.min; v <= _spec.max; v++)
                  EvChip(t == CheckTest.sitReach ? 'ev.check.reach.$v'.tr() : '$v', selected: _value == v, onTap: () => setState(() => _value = v)),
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
        ],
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
        width: 208,
        height: 208,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: fraction),
                duration: const Duration(milliseconds: 220),
                builder: (_, v, __) => CircularProgressIndicator(
                  value: v,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  color: GlassColors.mint,
                  backgroundColor: GlassColors.trackOff,
                ),
              ),
            ),
            Semantics(
              liveRegion: running,
              child: Text('$seconds', style: GlassType.strong(64)),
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
        IconButton.filledTonal(iconSize: 28, style: IconButton.styleFrom(minimumSize: const Size.square(56), backgroundColor: const Color(0x1FEDF7F0), foregroundColor: EvenlyColors.text), onPressed: value > 0 ? () => set(value - big) : null, icon: const Icon(Icons.remove_rounded), tooltip: '-$big'),
        const SizedBox(width: 12),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120),
            child: Text(label, style: GlassType.strong(30), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filledTonal(iconSize: 28, style: IconButton.styleFrom(minimumSize: const Size.square(56), backgroundColor: const Color(0x1FEDF7F0), foregroundColor: EvenlyColors.text), onPressed: value < max ? () => set(value + big) : null, icon: const Icon(Icons.add_rounded), tooltip: '+$big'),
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
    return _StepFrame(
      actions: [EvButton('ev.summary.done'.tr(), onPressed: () => Navigator.of(context).maybePop())],
      children: [
        if (improved.isNotEmpty)
          const EvCelebration(
            child: Align(alignment: AlignmentDirectional.centerStart, child: Icon(Icons.trending_up_rounded, color: GlassColors.mint, size: 48)),
          )
        else
          const Align(alignment: AlignmentDirectional.centerStart, child: Icon(Icons.check_circle_rounded, color: GlassColors.mint, size: 44)),
        const SizedBox(height: 12),
        Text('ev.check.doneTitle'.tr(), style: GlassType.hero),
        const SizedBox(height: 6),
        Text(
          baseline == null
              ? 'ev.check.doneBaseline'.tr()
              : improved.isNotEmpty
              ? countText('ev.check.doneImproved', improved.length)
              : 'ev.check.doneSteady'.tr(),
          style: GlassType.body.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 28),
        if (result.values.isEmpty)
          Text('ev.check.noneRecorded'.tr(), style: GlassType.body)
        else ...[
          Text('ev.check.resultsTitle'.tr(), style: GlassType.section),
          if (deltas.isNotEmpty) Text('ev.check.compareNote'.tr(), style: GlassType.soft),
          const SizedBox(height: 8),
          for (final e in result.values.entries)
            CheckResultRow(test: e.key, value: e.value, variant: result.pushUpVariant, delta: deltas.where((d) => d.test == e.key).firstOrNull),
        ],
        if (askWeight) ...[
          const SizedBox(height: 24),
          Text((metricsInAccount(context) ? 'ev.check.weightPromptBackup' : 'ev.check.weightPrompt').tr(), style: GlassType.body),
          const SizedBox(height: 12),
          EvButton('ev.progress.addWeight'.tr(), icon: Icons.monitor_weight_outlined, kind: EvButtonKind.secondary, onPressed: () => showWeightSheet(context)),
        ],
      ],
    );
  }
}

/// Bir test sonucunun satırı: ad, başlangıç → şimdi ve sözle fark. Gerileme de yazılır.
class CheckResultRow extends StatelessWidget {
  final CheckTest test;
  final int value;
  final PushUpVariant? variant;
  final CheckDelta? delta;
  const CheckResultRow({super.key, required this.test, required this.value, this.variant, this.delta});

  @override
  Widget build(BuildContext context) {
    final d = delta;
    final now = checkValueLabel(test, value);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(checkName(test, variant: variant), style: GlassType.body),
          const SizedBox(height: 2),
          Wrap(
            spacing: 14,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(d == null ? now : 'ev.check.fromTo'.tr(args: [checkValueLabel(test, d.from), now]), style: GlassType.strong(17)),
              if (d != null)
                Text(
                  d.improved
                      ? (d.percent != null ? 'ev.check.better'.tr(args: ['${d.percent}']) : 'ev.check.up'.tr())
                      : d.change == 0
                      ? 'ev.check.same'.tr()
                      : 'ev.check.lower'.tr(),
                  style: GlassType.strong(14).copyWith(color: d.improved ? GlassColors.mintText : GlassColors.textSoft),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
