import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../domain/body_models.dart';
import 'journey_v2_widgets.dart' show SessionNote;

/// Hareketin adımları ve dikkat edilecekler: ayrıntı sayfasında ve antrenman sırasında aynı.
class ExerciseHowTo extends StatelessWidget {
  final Exercise exercise;
  final String lang;
  const ExerciseHowTo({super.key, required this.exercise, required this.lang});

  @override
  Widget build(BuildContext context) {
    final mistakes = exercise.mistakes.of(lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, step) in exercise.steps.of(lang).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 30, child: Text('${i + 1}', style: GlassType.strong(20).copyWith(color: GlassColors.mintText, height: 1.15))),
                Expanded(child: Text(step, style: GlassType.body.copyWith(fontSize: 16))),
              ],
            ),
          ),
        if (mistakes.isNotEmpty) ...[
          HowToHead('ev.ex.watch'.tr()),
          for (final m in mistakes) SessionNote(m, icon: Icons.close_rounded, color: EvenlyColors.danger),
        ],
      ],
    );
  }
}

class HowToHead extends StatelessWidget {
  final String text;
  const HowToHead(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 24, bottom: 10), child: Semantics(header: true, child: Text(text, style: GlassType.section)));
}

/// Antrenman sırasında, kişi isteyince: "Nasıl yapılır?". Açıkken sayaç durur.
Future<void> showHowTo(BuildContext context, Exercise e, String lang) => showEvSheet<void>(
  context,
  title: e.name.of(lang),
  subtitle: 'ev.ex.how'.tr(),
  builder:
      (c) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.only(top: 6, bottom: 4), child: ExerciseHowTo(exercise: e, lang: lang)),
            ),
          ),
          const SizedBox(height: 12),
          GlassButton('ev.player.howToClose'.tr(), onPressed: () => Navigator.pop(c)),
        ],
      ),
);

/// Oynatıcıdaki küçük yazılı düğme.
class PlayerChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const PlayerChip(this.label, {super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.fromLTRB(11, 7, 14, 7),
          decoration: BoxDecoration(
            color: const Color(0x8C0E1B15),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x33EDF5EF)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: GlassColors.mintText),
              const SizedBox(width: 7),
              Flexible(child: Text(label, style: GlassType.strong(14.5).copyWith(height: 1.2), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      ),
    ),
  );
}
