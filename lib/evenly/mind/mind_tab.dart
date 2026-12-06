import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/ui/body_common.dart' show isPremium, showEvenlyPremium;
import '../../models/breathing_exercise.dart';
import '../../models/sleep_entry.dart';
import '../../models/sound_item.dart';
import '../../providers/sleep_provider.dart';
import '../access/evenly_access.dart';
import '../assets/evenly_assets.dart';
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_setup_screen.dart';
import 'mind_catalog.dart';
import 'sleep/sleep_center_screen.dart';
import 'sounds/now_playing_bar.dart';
import 'sounds/sound_library_screen.dart';
import 'sounds/sound_player_screen.dart';

/// Mind sekmesi: "Şu an nasılsın? / Nefes / Sesler / Uyku" tek sayfada.
/// (docs/mind/MIND_PROPOSAL.md). Bir ses çalarken altta "şu an çalıyor" çubuğu görünür.
class MindTab extends StatelessWidget {
  const MindTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = EvenlyShellScope.maybeOf(context);
    final exercises = MindCatalog.exercises();
    final sounds = MindCatalog.sounds();
    return EvBackground(
      glow: EvenlyColors.breath,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  EvTopBar(overline: 'ev.nav.mind'.tr(), title: 'ev.mind.title'.tr(), onProfile: scope?.openProfile),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 0),
                    child: SizedBox(
                      height: 150,
                      child: EvArt(EvenlyAssets.mindCard, fallback: EvenlyColors.breath, fallbackIcon: Icons.spa_rounded, radius: BorderRadius.circular(EvenlySpace.radiusCard)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 20, EvenlySpace.page, 12),
                    child: Text('ev.mind.howNow'.tr(), style: EvenlyText.heading),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    child: _MoodGrid(onTap: (m) => _openMood(context, m)),
                  ),
                  EvSectionHeader('ev.mind.breath'.tr()),
                  SizedBox(
                    height: _BreathCard.imageHeight + 18 + 62 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                      itemCount: exercises.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _BreathCard(exercise: exercises[i], onTap: () => _openExercise(context, exercises[i])),
                    ),
                  ),
                  EvSectionHeader(
                    'ev.mind.sounds'.tr(),
                    action: 'ev.mind.all'.tr(),
                    onAction: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SoundLibraryScreen())),
                  ),
                  SizedBox(
                    height: 128,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                      itemCount: sounds.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _SoundCard(sound: sounds[i], onTap: () => _openSound(context, sounds[i])),
                    ),
                  ),
                  EvSectionHeader('ev.mind.sleep'.tr()),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    child: _SleepCard(),
                  ),
                ],
              ),
            ),
            const MindNowPlayingBar(),
          ],
        ),
      ),
    );
  }

  static void _openMood(BuildContext context, MindMood m) {
    final e = m.exercise;
    if (e == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BreathSetupScreen(exercise: e, mood: m, initialMinutes: MindCatalog.moodMinutes),
    ));
  }

  static void _openExercise(BuildContext context, BreathingExercise e) {
    if (e.isPremium && !isPremium(context)) return showEvenlyPremium(context);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BreathSetupScreen(exercise: e, initialMinutes: e.defaultDuration.clamp(1, 10)),
    ));
  }

  static void _openSound(BuildContext context, SoundItem s) {
    if (s.isPremium && !isPremium(context)) return showEvenlyPremium(context);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => SoundPlayerScreen(sound: s)));
  }
}

class _MoodGrid extends StatelessWidget {
  final ValueChanged<MindMood> onTap;
  const _MoodGrid({required this.onTap});

  @override
  Widget build(BuildContext context) {
    const moods = MindCatalog.moods;
    final st = EvenlyText.small;
    final subtitleH = MediaQuery.textScalerOf(context).scale(st.fontSize!) * (st.height ?? 1.2) * 2 + 2;
    Widget tile(MindMood m) => Expanded(
          child: EvCard(
            onTap: () => onTap(m),
            color: EvenlyColors.surfaceBreath,
            borderColor: EvenlyColors.breath.withValues(alpha: 0.22),
            radius: EvenlySpace.radiusTile,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(m.icon, color: EvenlyColors.breath, size: 26),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(m.labelKey.tr(), style: EvenlyText.subheading, maxLines: 1),
                ),
                const SizedBox(height: 2),
                // Alt yazıya her zaman iki satırlık yer: kartlar IntrinsicHeight olmadan eşit boyda kalır.
                // (Emülatör testi 2026-12-06: IntrinsicHeight + FittedBox İngilizcede 16 px taşma verdi.)
                SizedBox(
                  height: subtitleH,
                  child: Text(m.subtitleKey.tr(), style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        );
    return Column(
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [tile(moods[0]), const SizedBox(width: 12), tile(moods[1])]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [tile(moods[2]), const SizedBox(width: 12), tile(moods[3])]),
      ],
    );
  }
}

class _BreathCard extends StatelessWidget {
  static const imageHeight = 96.0;
  final BreathingExercise exercise;
  final VoidCallback onTap;
  const _BreathCard({required this.exercise, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final locked = exercise.isPremium && !context.watch<EvenlyAccess>().isPremium;
    return SizedBox(
      width: 156,
      child: EvPhotoCard(
        slot: EvenlyAssets.breath(exercise.imagePath),
        imageHeight: imageHeight,
        onTap: onTap,
        fallback: EvenlyColors.breath,
        fallbackIcon: Icons.air_rounded,
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
        badge: locked
            ? Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(color: EvenlyColors.background.withValues(alpha: 0.7), shape: BoxShape.circle),
                child: const Icon(Icons.lock_outline_rounded, color: EvenlyColors.text, size: 16),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(MindCatalog.shortName(exercise), style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(MindCatalog.rhythm(exercise), style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _SoundCard extends StatelessWidget {
  final SoundItem sound;
  final VoidCallback onTap;
  const _SoundCard({required this.sound, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final locked = sound.isPremium && !context.watch<EvenlyAccess>().isPremium;
    return SizedBox(
      width: 120,
      child: EvCard(
        onTap: onTap,
        radius: EvenlySpace.radiusTile,
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (sound.imagePath.isNotEmpty)
                Image.asset(sound.imagePath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00171513), Color(0xE6171513)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: Icon(locked ? Icons.lock_outline_rounded : Icons.play_arrow_rounded, color: EvenlyColors.text, size: 20),
                    ),
                    const Spacer(),
                    Text(sound.name, style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SleepCard extends StatelessWidget {
  const _SleepCard();

  @override
  Widget build(BuildContext context) {
    final entries = _sleepEntries(context);
    final last = entries.isEmpty ? null : entries.first;
    final d = last?.actualSleep;
    final text = d == null
        ? 'ev.mind.sleepEmpty'.tr()
        : 'ev.mind.sleepLast'.tr(args: ['${d.inHours}', '${d.inMinutes.remainder(60)}']);
    return EvCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SleepCenterScreen())),
      child: Row(
        children: [
          const Icon(Icons.bedtime_outlined, color: EvenlyColors.breath, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: EvenlyText.subheading),
                const SizedBox(height: 2),
                Text('ev.mind.sleepSub'.tr(), style: EvenlyText.small),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, color: EvenlyColors.breath),
        ],
      ),
    );
  }

  static List<SleepEntry> _sleepEntries(BuildContext context) {
    try {
      return context.watch<SleepProvider>().sleepEntries;
    } on ProviderNotFoundException {
      return const [];
    }
  }
}
