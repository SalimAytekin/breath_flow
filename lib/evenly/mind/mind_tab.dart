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
import '../glass/evenly_glass.dart';
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_setup_screen.dart';
import 'mind_catalog.dart';
import 'mind_need_card.dart';
import 'sleep/sleep_center_screen.dart';
import '../../features/body/application/body_state.dart';
import 'mind_favorites.dart';
import 'sounds/mixer_sheet.dart' show SavedMixesList;
import 'sounds/now_playing_bar.dart';
import 'sounds/sound_library_screen.dart';
import 'sounds/sound_player_screen.dart';
import 'package:breathe_flow/utils/locale_case.dart';

/// Mind sekmesi: "Şu an nasılsın? / Nefes / Sesler / Uyku" tek sayfada.
/// (docs/mind/MIND_PROPOSAL.md). Bir ses çalarken altta "şu an çalıyor" çubuğu görünür.
class MindTab extends StatelessWidget {
  const MindTab({super.key});

  @override
  Widget build(BuildContext context) {
    final exercises = MindCatalog.exercises();
    final sounds = MindCatalog.sounds();
    return EvTabEntrance(
      tab: EvenlyTabs.mind,
      child: EvBackground(
        glow: EvenlyColors.breath,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(bottom: 32 + glassBottomInset(context)),
                  children: evStaggered([
                    EvTopBar(overline: 'ev.nav.mind'.tr(), title: 'ev.mind.title'.tr()),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 0),
                      child: MindSuggestionCard(),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 0),
                      child: _QuickLinks(),
                    ),
                    // Kayıtlı ses karışımları varsa üstte (yoksa hiçbir şey çizilmez).
                    const Padding(
                      padding: EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
                      child: SavedMixesList(),
                    ),
                    const _RecentBreaths(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 20, EvenlySpace.page, 12),
                      child: Text('ev.mind.howNow'.tr(), style: EvenlyText.heading),
                    ),
                    const MindNeedRow(needs: MindCatalog.moods),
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
                      onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const SoundLibraryScreen())),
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
                    const Padding(padding: EdgeInsets.symmetric(horizontal: EvenlySpace.page), child: _SleepCard()),
                  ]),
                ),
              ),
              MindNowPlayingBar(bottomInset: glassBottomInset(context)),
            ],
          ),
        ),
      ),
    );
  }

  static void _openExercise(BuildContext context, BreathingExercise e) {
    if (e.isPremium && !isPremium(context)) return showEvenlyPremium(context, source: 'breath');
    Navigator.of(context).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: e, initialMinutes: e.defaultDuration.clamp(1, MindCatalog.maxMinutes))));
  }

  static void _openSound(BuildContext context, SoundItem s) {
    if (s.isPremium && !isPremium(context)) return showEvenlyPremium(context, source: 'sounds');
    Navigator.of(context).push(EvPageRoute(builder: (_) => SoundPlayerScreen(sound: s)));
  }
}

/// Mind'ın üstündeki öneri: saate uygun, erişilebilir bir nefes, süresi ve
/// tek dokunuşla başlatma. Otomatik ses çalmaz.
class MindSuggestionCard extends StatelessWidget {
  final int? hour;
  /// Bugün'deki cam görünüm: fotoğraf açık, tek oynat düğmesi.
  final bool glass;
  const MindSuggestionCard({super.key, this.hour, this.glass = false});

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<EvenlyAccess>().isPremium;
    final need = MindCatalog.suggestionFor(hour ?? DateTime.now().hour, premium: premium);
    final e = need.exercise;
    if (glass) return _GlassMind(need: need, onTap: e == null ? null : () => openMindNeed(context, need));
    // Önceki yağmurlu pencere görseli kompakt bir arka plan olarak kalır; soldan
    // koyulaşan katman metnin okunurluğunu korur.
    final radius = BorderRadius.circular(EvenlySpace.radiusCard);
    return Semantics(
      button: e != null,
      container: true,
      child: Material(
        color: EvenlyColors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: e == null ? null : () => openMindNeed(context, need),
          child: Stack(
            children: [
              const Positioned.fill(
                child: ExcludeSemantics(child: EvArt(EvenlyAssets.mindCard, fallback: EvenlyColors.breath, fallbackIcon: Icons.spa_rounded)),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        EvenlyColors.background.withValues(alpha: 0.94),
                        EvenlyColors.background.withValues(alpha: 0.82),
                        EvenlyColors.background.withValues(alpha: 0.45),
                      ],
                      stops: const [0, 0.6, 1],
                    ),
                    border: Border.all(color: need.tint.withValues(alpha: 0.35)),
                    borderRadius: radius,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: _suggestionRow(context, need, e),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _suggestionRow(BuildContext context, MindMood need, BreathingExercise? e) {
    return Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: need.tint.withValues(alpha: 0.22), shape: BoxShape.circle),
            child: Icon(need.icon, color: need.tint, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.mind.suggestNow'.tr().upperIn(context), style: EvenlyText.overline.copyWith(color: need.tint)),
                const SizedBox(height: 2),
                Text(need.labelKey.tr(), style: EvenlyText.subheading, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  '${e == null ? '' : MindCatalog.shortName(e)} · ${'ev.mind.minutes'.tr(args: ['${MindCatalog.moodMinutes}'])}',
                  style: EvenlyText.small,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'ev.mind.start'.tr(),
            child: Icon(Icons.play_circle_fill_rounded, color: need.tint, size: 40),
          ),
        ],
    );
  }
}

/// Bugün: yağmurlu pencere görseli görünür kalır; metin sol alttaki koyu bölgede.
class _GlassMind extends StatelessWidget {
  final MindMood need;
  final VoidCallback? onTap;
  const _GlassMind({required this.need, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(GlassSpace.radiusCard);
    final e = need.exercise;
    return Semantics(
      button: onTap != null,
      container: true,
      child: EvPressable(
        enabled: onTap != null,
        scale: 0.98,
        child: LayoutBuilder(
          builder: (context, c) {
            final roomy = glassRoomy(context, c.maxWidth, 330);
            return ClipRRect(
              borderRadius: br,
              child: Stack(
                children: [
                  const Positioned.fill(child: ExcludeSemantics(child: EvArt(EvenlyAssets.mindCard, fallback: EvenlyColors.breath, fallbackIcon: Icons.spa_rounded))),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          stops: const [0, 0.5, 0.8],
                          colors: [const Color(0xE6101418), const Color(0x99101418), Color(roomy ? 0x00101418 : 0x99101418)],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(child: GlassPhotoEdge(radius: br)),
                  Positioned.fill(child: GlassTouch(borderRadius: br, onTap: onTap)),
                  IgnorePointer(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 136),
                      alignment: Alignment.bottomLeft,
                      padding: EdgeInsets.fromLTRB(16, 16, roomy ? 120 : 16, 16),
                      child: Row(
                        children: [
                          GlassPlayBadge(size: 44, color: need.tint),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(need.labelKey.tr(), style: EvenlyText.subheading.copyWith(height: 1.25)),
                                Text(
                                  '${e == null ? '' : MindCatalog.shortName(e)} · ${'ev.mind.minutes'.tr(args: ['${MindCatalog.moodMinutes}'])}',
                                  style: EvenlyText.small.copyWith(color: EvenlyColors.textBody),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Favoriler ve ses karıştırıcı doğrudan Mind'dan.
class _QuickLinks extends StatelessWidget {
  const _QuickLinks();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: EvButton(
            'ev.mind.favorites'.tr(),
            icon: Icons.favorite_border_rounded,
            kind: EvButtonKind.ghost,
            onPressed: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const MindFavoritesScreen())),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: EvButton(
            'ev.sound.mixSounds2'.tr(),
            icon: Icons.tune_rounded,
            kind: EvButtonKind.ghost,
            onPressed: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const SoundLibraryScreen())),
          ),
        ),
      ],
    );
  }
}

/// Son yapılan nefesler (geçmişten, farklı olanlar, en çok 3). Yoksa çizilmez.
class _RecentBreaths extends StatelessWidget {
  const _RecentBreaths();

  static List<BreathingExercise> recent(Iterable<SessionRecord> history, List<BreathingExercise> all) {
    final out = <BreathingExercise>[];
    for (final r in history) {
      if (!r.isMind) continue;
      final e = all.where((x) => x.name == r.title).firstOrNull;
      if (e != null && !out.contains(e)) out.add(e);
      if (out.length == 3) break;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    List<SessionRecord> history;
    try {
      history = context.watch<BodyProgress>().history;
    } on ProviderNotFoundException {
      history = const [];
    }
    final items = recent(history, MindCatalog.exercises());
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 16, EvenlySpace.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.mind.recent'.tr(), style: EvenlyText.bodyStrong),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in items)
                EvChip(MindCatalog.shortName(e), icon: Icons.history_rounded, accent: EvenlyColors.breath, onTap: () => MindTab._openExercise(context, e)),
            ],
          ),
        ],
      ),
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
        badge:
            locked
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
              if (sound.imagePath.isNotEmpty) SizedAssetImage(sound.imagePath, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00171513), Color(0xE6171513)]),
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
    final text = d == null ? 'ev.mind.sleepEmpty'.tr() : 'ev.mind.sleepLast'.tr(args: ['${d.inHours}', '${d.inMinutes.remainder(60)}']);
    return EvCard(
      onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const SleepCenterScreen())),
      child: Row(
        children: [
          const Icon(Icons.bedtime_outlined, color: EvenlyColors.breath, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(text, style: EvenlyText.subheading), const SizedBox(height: 2), Text('ev.mind.sleepSub'.tr(), style: EvenlyText.small)],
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
