import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../access/evenly_access.dart';
import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/glass_header.dart';
import 'mind_cards.dart';
import 'mind_catalog.dart';
import 'mind_favorites.dart';
import 'mind_need_card.dart';
import 'mind_scene.dart';
import 'sounds/now_playing_bar.dart';
import 'sounds/sound_library_screen.dart';

/// Mind sekmesi: kenardan kenara bir sahnede hemen başlatılabilen nefes, sonra
/// ihtiyaçlar, kullanıcının kendi içeriği (varsa), nefesler, sesler ve uyku.
/// (docs/mind/MIND_PROPOSAL.md, docs/design/EVENLY_GLASS.md)
class MindTab extends StatefulWidget {
  /// Testler için; verilmezse sağlayıcıdan ve saatten okunur.
  final List<String>? favoriteExerciseIds;
  final List<String>? favoriteSoundIds;
  final int? hour;
  const MindTab({super.key, this.favoriteExerciseIds, this.favoriteSoundIds, this.hour});

  @override
  State<MindTab> createState() => _MindTabState();
}

class _MindTabState extends State<MindTab> {
  final _scroll = ScrollController();

  /// Kullanıcının seçtiği ihtiyaç; seçmediyse saate uygun öneri.
  String? _picked;

  void _pick(MindMood m) {
    GlassHaptics.selection();
    setState(() => _picked = m.id);
    // Seçim üstteki öneriyi değiştirir: kaydırılmışsa öneriye dön.
    if (_scroll.hasClients && _scroll.offset > 40) {
      evReduceMotion(context) ? _scroll.jumpTo(0) : _scroll.animateTo(0, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sounds = MindCatalog.sounds();
    final premium = context.watch<EvenlyAccess>().isPremium;
    final suggestion = MindCatalog.suggestionFor(widget.hour ?? DateTime.now().hour, premium: premium);
    final need = _picked == null ? suggestion : MindCatalog.need(_picked!);
    final favs = mindFavorites(context, exerciseIds: widget.favoriteExerciseIds, soundIds: widget.favoriteSoundIds);
    final hasFavs = favs.$1.isNotEmpty || favs.$2.isNotEmpty;
    void open(Widget screen) => Navigator.of(context).push(EvPageRoute(builder: (_) => screen));
    return EvTabEntrance(
      tab: EvenlyTabs.mind,
      child: MindAtmosphere(
        scene: MindScenes.need(need),
        scroll: _scroll,
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              ListView(
                controller: _scroll,
                padding: EdgeInsets.zero,
                children: evStaggered([
                  GlassHeader(overline: 'ev.nav.mind'.tr(), title: 'ev.mind.title'.tr()),
                  MindHero(
                    need: need,
                    overline: (need.id == suggestion.id ? 'ev.mind.suggestNow' : 'ev.mind.suggested').tr(),
                    sound: mindNeedSound(need, premium: premium),
                    onStart: () => startMindNeed(context, need),
                    onSettings: () => openMindNeed(context, need),
                  ),
                  GlassSection('ev.mind.howNow'.tr()),
                  MindNeedRow(needs: MindCatalog.moods, selected: need.id, onPick: _pick),
                  // Kullanıcının kendi içeriği: yalnız doluysa çizilir.
                  MindRecents(favoriteExercises: favs.$1, favoriteSounds: favs.$2),
                  if (hasFavs) ...[
                    GlassSection('ev.mind.favorites'.tr(), action: 'ev.mind.all'.tr(), onAction: () => open(const MindFavoritesScreen())),
                    MindFavoriteStrip(exercises: favs.$1, sounds: favs.$2),
                  ],
                  const MindMixes(),
                  GlassSection('ev.mind.breath'.tr()),
                  MindBreathStrip(exercises: MindCatalog.exercises()),
                  GlassSection('ev.readyMix.title'.tr(), subtitle: 'ev.readyMix.sub'.tr(), action: 'ev.readyMix.own'.tr(), onAction: () => open(const SoundLibraryScreen())),
                  const MindReadyMixes(),
                  GlassSection('ev.mind.sounds'.tr(), action: 'ev.mind.all'.tr(), onAction: () => open(const SoundLibraryScreen())),
                  MindSoundStrip(sounds: sounds),
                  const MindSleepScene(),
                ]),
              ),
              Positioned(left: 0, right: 0, bottom: glassBottomInset(context), child: const MindNowPlayingBar()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bugün'deki öneri kartı: saate uygun, erişilebilir bir nefes ve süresi.
/// Otomatik ses çalmaz.
class MindSuggestionCard extends StatelessWidget {
  final int? hour;
  const MindSuggestionCard({super.key, this.hour});

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<EvenlyAccess>().isPremium;
    final need = MindCatalog.suggestionFor(hour ?? DateTime.now().hour, premium: premium);
    return _GlassMind(need: need, onTap: need.exercise == null ? null : () => openMindNeed(context, need));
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
                  const Positioned.fill(
                    child: ExcludeSemantics(child: EvArt(EvenlyAssets.mindCard, fallback: EvenlyColors.breath, fallbackIcon: Icons.spa_rounded)),
                  ),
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
