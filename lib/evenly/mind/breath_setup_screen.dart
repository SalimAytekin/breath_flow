import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../features/body/ui/body_common.dart' show showEvenlyPremium;
import '../../models/breathing_exercise.dart';
import '../../models/sound_item.dart';
import '../access/evenly_access.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_player_screen.dart';
import 'breath_visual.dart' show breathPhaseColor;
import 'mind_catalog.dart';
import 'mind_favorites.dart';
import 'mind_scene.dart' show MindScenes;
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Adım talimatı, sondaki "(4 sn)" gibi süre eki olmadan (süre ayrıca gösterilir).
String stepHint(String instruction) => instruction.replaceFirst(RegExp(r'\s*\(\s*\d+\s*[^()\d]*\)\s*$'), '').trim();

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
    Navigator.of(
      context,
    ).pushReplacement(EvPageRoute(builder: (_) => BreathPlayerScreen(exercise: _exercise, minutes: _minutes, sound: useSound ? sound : null)));
  }

  @override
  Widget build(BuildContext context) {
    final e = _exercise;
    final mood = widget.mood;
    final premium = _premium;
    final cycles = MindCatalog.cyclesFor(e, _minutes);
    // Fotoğraf seçilen sesi gösterir; sessizde ihtiyacın ya da nefesin sahnesi.
    final scene = _sound?.imagePath ?? (mood == null ? MindScenes.breath(e.type) : MindScenes.need(mood));
    return EvPage(
      title: mood == null ? '' : mood.labelKey.tr(),
      behindBar: true,
      actions: [FavoriteButton.exercise(e)],
      bottom: EvButton('ev.mind.start'.tr(), icon: Icons.play_arrow_rounded, kind: EvButtonKind.breath, onPressed: _start),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          EvSceneHeader(
            scene,
            height: EvSceneHeader.fit(context, share: 0.36, max: 330),
            textFrom: 0.52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (mood != null) Text('ev.mind.suggested'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
                Text(e.name, style: GlassType.hero),
                const SizedBox(height: 6),
                Text(e.description, style: GlassType.body.copyWith(fontSize: 16)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 22),
                _Rhythm(steps: e.steps),
                // Bilmeyen kişi hızlı nefes alıp başını döndürmesin: önce nasıl yapılır.
                const SizedBox(height: 28),
                Text('ev.mind.howTo'.tr(), style: GlassType.section),
                const SizedBox(height: 8),
                for (final st in e.steps)
                  if (stepHint(st.instruction) case final hint when hint.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text.rich(
                        TextSpan(
                          children: [TextSpan(text: '${MindCatalog.phaseLabel(st.type)}: ', style: GlassType.strong(15)), TextSpan(text: hint)],
                        ),
                        style: GlassType.body,
                      ),
                    ),
                const SizedBox(height: 4),
                Text('ev.mind.howToTip'.tr(), style: GlassType.body),
                const SizedBox(height: 26),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: WordText('ev.mind.duration'.tr(), style: GlassType.section)),
                    const SizedBox(width: 12),
                    Text(countText('ev.mind.cycles', cycles), style: GlassType.soft),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in MindCatalog.durations)
                      EvChip(
                        'ev.mind.minutes'.tr(args: ['$m']),
                        selected: _minutes == m,
                        accent: EvenlyColors.breath,
                        onTap: () => setState(() => _minutes = m),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                Text('ev.mind.bgSound'.tr(), style: GlassType.section),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    EvChip(
                      'ev.mind.noSound'.tr(),
                      icon: Icons.volume_off_rounded,
                      selected: _soundId == null,
                      accent: EvenlyColors.breath,
                      onTap: () => _pickSound(null),
                    ),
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
                  const SizedBox(height: 26),
                  Text('ev.mind.alternatives'.tr(), style: GlassType.section),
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
          ),
        ],
      ),
    );
  }
}

/// Ritim bir bakışta: her aşama, süresi kadar geniş bir çizgi; üstünde adı ve saniyesi.
class _Rhythm extends StatelessWidget {
  final List<BreathingStep> steps;
  const _Rhythm({required this.steps});

  @override
  Widget build(BuildContext context) => Semantics(
    label: [
      for (final s in steps) '${MindCatalog.phaseLabel(s.type)} ${'ev.mind.seconds'.tr(args: ['${s.duration}'])}',
    ].join(', '),
    excludeSemantics: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, s) in steps.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            // Çok kısa aşamanın yazısı da sığsın diye en az pay verilir.
            flex: s.duration.clamp(3, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 6, decoration: BoxDecoration(color: breathPhaseColor(s.type), borderRadius: BorderRadius.circular(3))),
                const SizedBox(height: 8),
                FittedBox(fit: BoxFit.scaleDown, child: Text(MindCatalog.phaseLabel(s.type), style: GlassType.strong(16))),
                FittedBox(fit: BoxFit.scaleDown, child: Text('ev.mind.seconds'.tr(args: ['${s.duration}']), style: GlassType.soft)),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
