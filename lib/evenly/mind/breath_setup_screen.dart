import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/ui/body_common.dart' show showEvenlyPremium;
import '../../models/breathing_exercise.dart';
import '../../models/sound_item.dart';
import '../access/evenly_access.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_player_screen.dart';
import 'mind_catalog.dart';
import 'mind_favorites.dart';

/// Adım talimatı, sondaki "(4 sn)" gibi süre eki olmadan (süre ayrıca gösterilir).
String stepHint(String instruction) =>
    instruction.replaceFirst(RegExp(r'\s*\(\s*\d+\s*[^()\d]*\)\s*$'), '').trim();

/// Nefes seansı hazırlığı: ritim, süre ve (ruh hali akışında) arka plan sesi.
/// Tek "Başla" ile oynatıcı açılır.
class BreathSetupScreen extends StatefulWidget {
  final BreathingExercise exercise;
  final MindMood? mood;
  final int initialMinutes;
  const BreathSetupScreen({super.key, required this.exercise, this.mood, this.initialMinutes = 3});

  @override
  State<BreathSetupScreen> createState() => _BreathSetupScreenState();
}

class _BreathSetupScreenState extends State<BreathSetupScreen> {
  late BreathingExercise _exercise = widget.exercise;
  late int _minutes = MindCatalog.durations.contains(widget.initialMinutes) ? widget.initialMinutes : 3;
  late bool _withSound = widget.mood != null;

  SoundItem? get _sound {
    final m = widget.mood;
    if (m == null) return null;
    return MindCatalog.soundById(m.preset.getSoundForExercise(_exercise.type));
  }

  bool get _premium => context.watch<EvenlyAccess>().isPremium;

  void _pickExercise(BreathingExercise e) {
    if (e.isPremium && !context.read<EvenlyAccess>().isPremium) return showEvenlyPremium(context, source: 'breath');
    setState(() => _exercise = e);
  }

  void _start() {
    final sound = _sound;
    final useSound = _withSound && sound != null && (!sound.isPremium || context.read<EvenlyAccess>().isPremium);
    Navigator.of(context).pushReplacement(EvPageRoute(
      builder: (_) => BreathPlayerScreen(exercise: _exercise, minutes: _minutes, sound: useSound ? sound : null),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final e = _exercise;
    final mood = widget.mood;
    final sound = _sound;
    final soundLocked = sound != null && sound.isPremium && !_premium;
    final cycles = MindCatalog.cyclesFor(e, _minutes);
    return EvPage(
      title: mood == null ? '' : mood.labelKey.tr(),
      glow: EvenlyColors.breath,
      actions: [FavoriteButton.exercise(e)],
      bottom: EvButton('ev.mind.start'.tr(), icon: Icons.play_arrow_rounded, kind: EvButtonKind.breath, onPressed: _start),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          if (mood != null) ...[
            Text('ev.mind.suggested'.tr().toUpperCase(), style: EvenlyText.overline.copyWith(color: EvenlyColors.breath)),
            const SizedBox(height: 6),
          ],
          Text(e.name, style: EvenlyText.title),
          const SizedBox(height: 8),
          Text(e.description, style: EvenlyText.body),
          const SizedBox(height: 24),
          Text('ev.mind.howTo'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 6),
          Text('ev.mind.howToTip'.tr(), style: EvenlyText.small),
          const SizedBox(height: 12),
          EvCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              children: [
                for (final st in e.steps)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(MindCatalog.phaseLabel(st.type), style: EvenlyText.bodyStrong)),
                            Text('ev.mind.seconds'.tr(args: ['${st.duration}']), style: EvenlyText.caption),
                          ],
                        ),
                        if (stepHint(st.instruction) case final hint when hint.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(hint, style: EvenlyText.small),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('ev.mind.duration'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in MindCatalog.durations)
                EvChip('ev.mind.minutes'.tr(args: ['$m']),
                    selected: _minutes == m, accent: EvenlyColors.breath, onTap: () => setState(() => _minutes = m)),
            ],
          ),
          const SizedBox(height: 8),
          Text('ev.mind.cycles'.tr(args: ['$cycles']), style: EvenlyText.small),
          if (sound != null) ...[
            const SizedBox(height: 20),
            EvCard(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              child: Row(
                children: [
                  const Icon(Icons.music_note_rounded, color: EvenlyColors.breath),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ev.mind.withSound'.tr(), style: EvenlyText.bodyStrong),
                        Text(sound.name, style: EvenlyText.small),
                      ],
                    ),
                  ),
                  if (soundLocked)
                    IconButton(
                      onPressed: () => showEvenlyPremium(context, source: 'breath'),
                      icon: const Icon(Icons.lock_outline_rounded, color: EvenlyColors.textMuted),
                    )
                  else
                    Switch(
                      value: _withSound,
                      activeColor: EvenlyColors.breath,
                      onChanged: (v) => setState(() => _withSound = v),
                    ),
                ],
              ),
            ),
          ],
          if (mood != null && mood.preset.alternativeExercises.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('ev.mind.alternatives'.tr(), style: EvenlyText.heading),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in mood.preset.allExercises)
                  if (MindCatalog.exerciseOf(t) case final alt?)
                    EvChip(
                      alt.name,
                      selected: alt.name == e.name,
                      accent: EvenlyColors.breath,
                      icon: alt.isPremium && !_premium ? Icons.lock_outline_rounded : null,
                      onTap: () => _pickExercise(alt),
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
