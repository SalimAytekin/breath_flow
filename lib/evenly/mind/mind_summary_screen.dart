import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../models/breathing_exercise.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

/// Nefes seansı özeti. Seans Body geçmişine "mind" türüyle yazılır: İlerleme'de
/// görünür, Body'nin haftalık hedefine sayılmaz.
class MindSummaryScreen extends StatefulWidget {
  final BreathingExercise exercise;
  final int seconds;
  final int cycles;
  const MindSummaryScreen({super.key, required this.exercise, required this.seconds, required this.cycles});

  /// Yanlışlıkla başlatıp kapatmalar kaydedilmez; nefeste 1 dk seçenek olduğu için Body'den kısa.
  static const minRecordSeconds = 30;

  @override
  State<MindSummaryScreen> createState() => _MindSummaryScreenState();
}

class _MindSummaryScreenState extends State<MindSummaryScreen> {
  bool get _counts => widget.seconds >= MindSummaryScreen.minRecordSeconds;

  @override
  void initState() {
    super.initState();
    if (_counts) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<BodyProgress>().recordSession(SessionRecord(
              at: DateTime.now(),
              title: widget.exercise.name,
              seconds: widget.seconds,
              exercises: 1,
              kind: SessionRecord.kindMind,
            ));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (widget.seconds / 60).round().clamp(1, 999);
    return EvPage(
      title: '',
      glow: EvenlyColors.breath,
      bottom: EvButton('ev.summary.done'.tr(), kind: EvButtonKind.breath, onPressed: () => Navigator.of(context).pop()),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: const Icon(Icons.spa_rounded, color: EvenlyColors.breath, size: 44),
            ),
          ),
          const SizedBox(height: 18),
          Text(_counts ? 'ev.mind.doneTitle'.tr() : 'ev.summary.shortTitle'.tr(), style: EvenlyText.title, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(widget.exercise.name, style: EvenlyText.caption, textAlign: TextAlign.center),
          const SizedBox(height: 22),
          EvCard(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Row(
              children: [
                _Stat('$minutes', 'ev.plan.minutes'.tr()),
                _Stat('${widget.cycles}', 'ev.mind.cyclesLabel'.tr()),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(_counts ? 'ev.mind.doneSub'.tr() : 'ev.summary.notRecorded'.tr(), style: EvenlyText.small, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value, style: EvenlyText.number),
            const SizedBox(height: 2),
            Text(label, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      );
}
