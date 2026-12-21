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
import 'package:breathe_flow/utils/locale_case.dart';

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
  /// Seçili arka plan sesi; null = sessiz. İhtiyaçtan açılınca önerilen ses
  /// seçili gelir, teknikten açılınca sessiz başlar (otomatik ses yok).
  late String? _soundId = widget.mood == null ? null : _recommended?.id;
  bool _soundTouched = false;

  /// Bu nefes için önerilen ses (iki yolda da aynı seçenekler sunulur).
  SoundItem? get _recommended {
    final m = widget.mood;
    if (m != null) return MindCatalog.soundById(m.preset.getSoundForExercise(_exercise.type));
    return MindCatalog.recommendedSoundFor(_exercise);
  }

  SoundItem? get _sound => _soundId == null ? null : MindCatalog.soundById(_soundId!);

  /// Seçilebilir sesler: önerilen önce, sonra ücretsizler, sonra Premium.
  List<SoundItem> get _soundChoices {
    final rec = _recommended;
    final all = MindCatalog.sounds();
    return [if (rec != null) rec, ...all.where((s) => s.id != rec?.id)].take(8).toList();
  }

  void _pickSound(SoundItem? s) {
    // Aynı Premium kontrolü iki yolda da: kilitli ses seçilemez.
    if (s != null && s.isPremium && !context.read<EvenlyAccess>().isPremium) {
      showEvenlyPremium(context, source: 'breath');
      return;
    }
    setState(() {
      _soundTouched = true;
      _soundId = s?.id;
    });
  }

  bool get _premium => context.watch<EvenlyAccess>().isPremium;

  void _pickExercise(BreathingExercise e) {
    if (e.isPremium && !context.read<EvenlyAccess>().isPremium) return showEvenlyPremium(context, source: 'breath');
    setState(() {
      _exercise = e;
      // Kullanıcı sesi kendisi seçmediyse yeni tekniğin önerisine geç.
      if (!_soundTouched && widget.mood != null) _soundId = _recommended?.id;
    });
  }

  void _start() {
    final sound = _sound;
    final useSound = sound != null && (!sound.isPremium || context.read<EvenlyAccess>().isPremium);
    Navigator.of(context).pushReplacement(EvPageRoute(
      builder: (_) => BreathPlayerScreen(exercise: _exercise, minutes: _minutes, sound: useSound ? sound : null),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final e = _exercise;
    final mood = widget.mood;
    final premium = _premium;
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
            Text('ev.mind.suggested'.tr().upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.breath)),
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
          const SizedBox(height: 24),
          Text('ev.mind.bgSound'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              EvChip('ev.mind.noSound'.tr(),
                  icon: Icons.volume_off_rounded, selected: _soundId == null, accent: EvenlyColors.breath, onTap: () => _pickSound(null)),
              for (final snd in _soundChoices)
                EvChip(
                  snd.id == _recommended?.id ? '${snd.name} · ${'ev.mind.recommended'.tr()}' : snd.name,
                  selected: _soundId == snd.id,
                  accent: EvenlyColors.breath,
                  icon: snd.isPremium && !premium ? Icons.lock_outline_rounded : null,
                  onTap: () => _pickSound(snd),
                ),
            ],
          ),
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
