import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_trend_chart.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/checkpoint.dart';
import 'body_common.dart';
import 'checkpoint_screen.dart';

String _kg(double v) => '${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1)} kg';

/// İlerleme sekmesi: kilo (rızayla hesaba yedeklenir) ve kontrol testi grafikleri.
class MeasuresSection extends StatefulWidget {
  /// Kilo kartı hedefe uygunsa gösterilir (ör. duruş hedefinde öne çıkmaz).
  final bool showWeight;
  const MeasuresSection({super.key, this.showWeight = true});

  @override
  State<MeasuresSection> createState() => _MeasuresSectionState();
}

class _MeasuresSectionState extends State<MeasuresSection> {
  CheckTest? _test;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<BodyProfile>();
    final progress = context.watch<BodyProgress>();
    final results = progress.checkpoints;
    final tests = [for (final t in CheckTest.values) if (results.any((r) => r.values.containsKey(t))) t];
    final test = tests.contains(_test) ? _test! : (tests.isEmpty ? null : tests.first);
    final due = dueCheckpointWeek(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showWeight) ...[
          _WeightCard(log: profile.weightLog, consent: profile.metricsConsent),
          const SizedBox(height: 12),
        ],
        EvCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ev.progress.tests'.tr(), style: EvenlyText.subheading),
              const SizedBox(height: 10),
              if (test == null) ...[
                Text('ev.progress.testsEmpty'.tr(), style: EvenlyText.small),
                if (due != null) ...[
                  const SizedBox(height: 12),
                  EvButton('ev.check.begin'.tr(), kind: EvButtonKind.breath, icon: Icons.flag_rounded, onPressed: () => openCheckpoint(context, due)),
                ],
              ] else ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final t in tests) ...[
                        EvChip(checkName(t), selected: t == test, accent: EvenlyColors.breath, onTap: () => setState(() => _test = t)),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _TestChart(test: test, results: results),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _WeightCard extends StatelessWidget {
  final List<WeightEntry> log;
  final bool consent;
  const _WeightCard({required this.log, required this.consent});

  @override
  Widget build(BuildContext context) {
    final pts = [for (final e in log) (e.at, e.kg)];
    final change = log.length >= 2 ? log.last.kg - log.first.kg : null;
    return EvCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('ev.progress.weight'.tr(), style: EvenlyText.subheading)),
              if (change != null)
                EvTag(
                  'ev.progress.weightChange'.tr(args: ['${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}']),
                  color: EvenlyColors.textBody,
                ),
            ],
          ),
          Row(
            children: [
              Expanded(child: Text('ev.progress.weightBackup'.tr(), style: EvenlyText.body)),
              Switch(
                value: consent,
                activeColor: EvenlyColors.coach,
                onChanged: (v) => context.read<BodyProfile>().setMetricsConsent(v),
              ),
            ],
          ),
          Text((consent ? 'ev.progress.weightBackupOn' : 'ev.progress.weightPrivate').tr(), style: EvenlyText.small),
          const SizedBox(height: 12),
          if (pts.isEmpty)
            Text('ev.progress.weightEmpty'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody))
          else ...[
            EvTrendChart(points: pts, format: _kg, color: EvenlyColors.coach),
            if (pts.length < 2) Text('ev.progress.needTwo'.tr(), style: EvenlyText.small),
          ],
          const SizedBox(height: 12),
          EvButton('ev.progress.addWeight'.tr(), icon: Icons.add_rounded, kind: EvButtonKind.secondary, onPressed: () => showWeightSheet(context)),
        ],
      ),
    );
  }
}

class _TestChart extends StatelessWidget {
  final CheckTest test;
  final List<CheckpointResult> results;
  const _TestChart({required this.test, required this.results});

  @override
  Widget build(BuildContext context) {
    final series = Checkpoints.series(results, test);
    final pts = [for (final s in series) (s.$1, s.$2.toDouble())];
    final spec = checkSpecs[test]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EvTrendChart(
          key: ValueKey(test),
          points: pts,
          color: EvenlyColors.breath,
          format: (v) => checkValueLabel(test, v.round()),
        ),
        if (pts.length < 2) Text('ev.progress.needTwo'.tr(), style: EvenlyText.small),
        if (!spec.higherIsBetter) Text('ev.progress.lowerBetter'.tr(), style: EvenlyText.small),
      ],
    );
  }
}
