import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../core/storage/local_owner.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/ui/body_labels.dart' show elapsedLabel;
import '../../models/breathing_exercise.dart';
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart';
import 'mind_scene.dart' show MindScenes;

/// Nefes seansı özeti. Seans Body geçmişine "mind" türüyle yazılır: İlerleme'de
/// görünür, Body'nin haftalık hedefine sayılmaz.
class MindSummaryScreen extends StatefulWidget {
  final BreathingExercise exercise;
  final int seconds;
  final int cycles;
  const MindSummaryScreen({super.key, required this.exercise, required this.seconds, required this.cycles});

  /// Yanlışlıkla başlatıp kapatmalar kaydedilmez; nefeste 1 dk seçenek olduğu için Body'den kısa.
  static const minRecordSeconds = 30;

  /// 29 sn kaydedilmez, 30 sn kaydedilir.
  static bool counts(int seconds) => seconds >= minRecordSeconds;

  @override
  State<MindSummaryScreen> createState() => _MindSummaryScreenState();
}

class _MindSummaryScreenState extends State<MindSummaryScreen> {
  /// Ekran açıldığında telefondaki kişi; hesap değişirse sonuç kimseye yazılmaz.
  final int _epoch = LocalOwner.epoch.value;
  bool get _mine => _epoch == LocalOwner.epoch.value;

  bool get _counts => MindSummaryScreen.counts(widget.seconds);

  @override
  void initState() {
    super.initState();
    if (_counts) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_mine) return;
        context.read<BodyProgress>().recordSession(
          SessionRecord(at: DateTime.now(), title: widget.exercise.name, seconds: widget.seconds, exercises: 1, kind: SessionRecord.kindMind, ref: widget.exercise.type.name),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return EvPage(
      title: '',
      behindBar: true,
      bottom: EvButton('ev.summary.done'.tr(), kind: EvButtonKind.breath, onPressed: () => Navigator.of(context).pop()),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          EvSceneHeader(
            MindScenes.breath(widget.exercise.type),
            height: EvSceneHeader.fit(context, share: 0.5, max: 470),
            textFrom: 0.62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.exercise.name, style: GlassType.strong(15).copyWith(color: GlassColors.amber)),
                Text(_counts ? 'ev.mind.doneTitle'.tr() : 'ev.summary.shortTitle'.tr(), style: GlassType.hero),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 36,
                  runSpacing: 14,
                  children: [
                    _Stat(elapsedLabel(widget.seconds), 'ev.mind.durationLabel'.tr()),
                    _Stat('${widget.cycles}', countText('ev.mind.cyclesLabel', widget.cycles)),
                  ],
                ),
                const SizedBox(height: 22),
                Text(_counts ? 'ev.mind.doneSub'.tr() : 'ev.summary.notRecorded'.tr(), style: GlassType.body),
              ],
            ),
          ),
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
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: GlassType.strong(30)), Text(label, style: GlassType.soft)]);
}
