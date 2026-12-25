import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/ui/body_common.dart' show isPremium, showEvenlyPremium;
import '../../models/breathing_exercise.dart';
import '../../models/sleep_entry.dart';
import '../../models/sound_item.dart';
import '../../providers/sleep_provider.dart';
import '../access/evenly_access.dart';
import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/glass_header.dart';
import 'breath_setup_screen.dart';
import 'mind_catalog.dart';
import 'mind_scene.dart';
import 'sleep/sleep_center_screen.dart';
import 'sounds/mind_audio.dart';
import 'sounds/mix_actions.dart';
import 'sounds/mixer_sheet.dart' show openSavedMixWithFeedback;
import 'sounds/now_playing_bar.dart';
import 'sounds/saved_mixes.dart';
import 'sounds/sound_player_screen.dart';

void openMindExercise(BuildContext context, BreathingExercise e) {
  if (e.isPremium && !isPremium(context)) return showEvenlyPremium(context, source: 'breath');
  Navigator.of(
    context,
  ).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: e, initialMinutes: e.defaultDuration.clamp(1, MindCatalog.maxMinutes))));
}

void openMindSound(BuildContext context, SoundItem s) {
  if (s.isPremium && !isPremium(context)) return showEvenlyPremium(context, source: 'sounds');
  Navigator.of(context).push(EvPageRoute(builder: (_) => SoundPlayerScreen(sound: s)));
}

Widget _breathArt(BreathingExercise e) => EvArt(EvenlyAssets.breath(e.imagePath), fallback: EvenlyColors.breath, fallbackIcon: Icons.air_rounded);

Widget _soundArt(String path) =>
    path.isEmpty
        ? const ColoredBox(color: Color(0xFF2B2A20), child: Icon(Icons.graphic_eq_rounded, color: GlassColors.amber))
        : SizedAssetImage(
          path,
          alignment: Alignment.topCenter,
          errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF2B2A20), child: Icon(Icons.graphic_eq_rounded, color: GlassColors.amber)),
        );

/// Fotoğraf üstünde küçük kilit; açık içerikte hiçbir şey çizilmez.
Widget? _lock(BuildContext context, bool premiumItem) =>
    premiumItem && !context.watch<EvenlyAccess>().isPremium
        ? const DecoratedBox(
          decoration: BoxDecoration(color: Color(0xC7151B17), shape: BoxShape.circle),
          child: Padding(padding: EdgeInsets.all(6), child: Icon(Icons.lock_rounded, size: 14, color: GlassColors.amber)),
        )
        : null;

/// Altı yazılı fotoğraf şeridi: kart yüzeyi yok.
class _Strip<T> extends StatelessWidget {
  final List<T> items;
  final double width;
  final double photo;
  final double radius;
  final String Function(T) name;
  final String Function(T)? meta;
  final Widget Function(T) art;
  final bool Function(T) premium;
  final void Function(BuildContext, T) onTap;
  const _Strip({
    required this.items,
    required this.width,
    required this.photo,
    this.radius = GlassSpace.radiusTile,
    required this.name,
    this.meta,
    required this.art,
    required this.premium,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = GlassType.strong(14).copyWith(height: 1.3);
    final m = meta;
    // Büyük yazıda uzun kelime bölünmesin, ad kesilmesin diye öğe genişler.
    final width = math.max(this.width, glassWordWidth(context, items.map(name), style));
    final h =
        photo +
        10 +
        glassTextHeight(context, [for (final i in items) (name(i), style)], width, maxLines: 3) +
        (m == null ? 0 : 2 + glassTextHeight(context, [for (final i in items) (m(i), GlassType.soft)], width));
    return SizedBox(
      height: h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final item = items[i];
          final lock = _lock(context, premium(item));
          return GlassPhotoTile(
            width: width,
            photoHeight: photo,
            radius: radius,
            semanticsLabel: [name(item), if (m != null) m(item), if (lock != null) 'ev.tag.premium'.tr()].join('. '),
            onTap: () => onTap(context, item),
            photo: art(item),
            badge: lock,
            badgeAt: Alignment.topRight,
            caption: [
              Text(name(item), style: style, maxLines: 3, overflow: TextOverflow.ellipsis),
              if (m != null) ...[const SizedBox(height: 2), Text(m(item), style: GlassType.soft)],
            ],
          );
        },
      ),
    );
  }
}

/// Nefesler: ad ve ritim.
class MindBreathStrip extends StatelessWidget {
  final List<BreathingExercise> exercises;
  const MindBreathStrip({super.key, required this.exercises});

  @override
  Widget build(BuildContext context) => _Strip<BreathingExercise>(
    items: exercises,
    width: 132,
    photo: 112,
    name: MindCatalog.shortName,
    meta: MindCatalog.rhythm,
    art: _breathArt,
    premium: (e) => e.isPremium,
    onTap: openMindExercise,
  );
}

/// Sesler: sayfanın fotoğrafları; dik ve büyük.
class MindSoundStrip extends StatelessWidget {
  final List<SoundItem> sounds;
  const MindSoundStrip({super.key, required this.sounds});

  @override
  Widget build(BuildContext context) => _Strip<SoundItem>(
    items: sounds,
    width: 148,
    photo: 188,
    radius: GlassSpace.radiusCard,
    name: (s) => s.name,
    art: (s) => _soundArt(s.imagePath),
    premium: (s) => s.isPremium,
    onTap: openMindSound,
  );
}

/// Favori nefes ve sesler tek şeritte.
class MindFavoriteStrip extends StatelessWidget {
  final List<BreathingExercise> exercises;
  final List<SoundItem> sounds;
  const MindFavoriteStrip({super.key, required this.exercises, required this.sounds});

  @override
  Widget build(BuildContext context) => _Strip<Object>(
    items: [...exercises, ...sounds],
    width: 104,
    photo: 104,
    name: (i) => i is BreathingExercise ? MindCatalog.shortName(i) : (i as SoundItem).name,
    art: (i) => i is BreathingExercise ? _breathArt(i) : _soundArt((i as SoundItem).imagePath),
    premium: (i) => i is BreathingExercise ? i.isPremium : (i as SoundItem).isPremium,
    onTap: (context, i) => i is BreathingExercise ? openMindExercise(context, i) : openMindSound(context, i as SoundItem),
  );
}

/// Son yapılan nefesler (geçmişten, farklı olanlar, en çok 3). Favoriler
/// çıkarılmaz; yalnız iki bölümün içeriği tamamen aynıysa bu bölüm çizilmez.
class MindRecents extends StatelessWidget {
  final List<BreathingExercise> favoriteExercises;
  final List<SoundItem> favoriteSounds;
  const MindRecents({super.key, this.favoriteExercises = const [], this.favoriteSounds = const []});

  /// Sıra farkı sayılmaz.
  static bool same(List<BreathingExercise> recent, List<BreathingExercise> exercises, List<SoundItem> sounds) =>
      sounds.isEmpty && setEquals({for (final e in recent) e.type}, {for (final e in exercises) e.type});

  static List<BreathingExercise> recent(Iterable<SessionRecord> history, List<BreathingExercise> all) {
    final out = <BreathingExercise>[];
    for (final r in history) {
      if (!r.isMind) continue;
      final e = all.where((x) => r.ref == null ? x.name == r.title : x.type.name == r.ref).firstOrNull;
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
    if (items.isEmpty || same(items, favoriteExercises, favoriteSounds)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassSection('ev.mind.recent'.tr()),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
          child: Row(
            children: [
              for (final (i, e) in items.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Semantics(
                  button: true,
                  child: GlassPanel(
                    radius: 26,
                    shadow: false,
                    padding: const EdgeInsets.fromLTRB(6, 6, 18, 6),
                    onTap: () => openMindExercise(context, e),
                    child: Row(
                      children: [
                        ExcludeSemantics(child: SizedBox.square(dimension: 40, child: GlassThumb(radius: 20, child: _breathArt(e)))),
                        const SizedBox(width: 10),
                        Text(MindCatalog.shortName(e), style: GlassType.strong(14)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Kayıtlı karışımlar tek cam yüzeyde: dokun → çal, çöp kutusu → sil. Kayıt
/// yoksa hiçbir şey çizilmez.
class MindMixes extends StatefulWidget {
  /// Bundan çok karışımda ilk üçü görünür, "Tümü" kalanını açar.
  static const collapsed = 3;
  const MindMixes({super.key});

  @override
  State<MindMixes> createState() => _MindMixesState();
}

class _MindMixesState extends State<MindMixes> {
  final _store = SavedMixStore.instance;
  bool _all = false;

  @override
  void initState() {
    super.initState();
    if (!_store.loaded) _store.load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _store,
    builder: (context, _) {
      final mixes = _store.mixes;
      if (mixes.isEmpty && _store.removed == null) return const SizedBox.shrink();
      final more = !_all && mixes.length > MindMixes.collapsed + 1;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassSection('ev.sound.savedMixes'.tr()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
            child: GlassGroup(
              children: [
                ...withMixUndo(_store, [
                  for (final m in more ? mixes.take(MindMixes.collapsed) : mixes)
                    Row(
                      children: [
                        Expanded(
                          child: GlassRow(
                            leading: _MixThumb(mix: m),
                            title: m.name,
                            subtitle: countText('ev.sound.mixSounds', m.volumes.length),
                            trailing: null,
                            onTap: () => openSavedMixWithFeedback(context, m),
                          ),
                        ),
                        MixMenu(mix: m),
                        const SizedBox(width: 6),
                      ],
                    ),
                ]),
                if (more)
                  Align(
                    child: GlassLink(
                      'ev.body.allExercises'.tr(args: ['${mixes.length}']),
                      icon: Icons.expand_more_rounded,
                      onTap: () => setState(() => _all = true),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// Karışımın kapağı: içindeki seslerin fotoğraflarından dikey dilimler.
class _MixThumb extends StatelessWidget {
  final SavedMix mix;
  const _MixThumb({required this.mix});

  @override
  Widget build(BuildContext context) {
    final sounds =
        [
          for (final id in mix.soundIds)
            if (MindCatalog.soundById(id) case final s?) s,
        ].take(3).toList();
    return Stack(
      fit: StackFit.expand,
      children: [
        GlassThumb(
          child:
              sounds.isEmpty
                  ? _soundArt('')
                  : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final s in sounds) Expanded(child: _soundArt(s.imagePath))]),
        ),
        const Center(
          child: DecoratedBox(
            decoration: BoxDecoration(color: Color(0x99101814), shape: BoxShape.circle),
            child: Padding(padding: EdgeInsets.all(3), child: Icon(Icons.play_arrow_rounded, size: 20, color: EvenlyColors.text)),
          ),
        ),
      ],
    );
  }
}

/// Seslerin altındaki araçlar: karıştırıcı ve (henüz favori yoksa) favoriler.
class MindTools extends StatelessWidget {
  final VoidCallback? onFavorites;
  final VoidCallback onMixer;
  const MindTools({super.key, this.onFavorites, required this.onMixer});

  @override
  Widget build(BuildContext context) {
    final mixer = GlassButton('ev.sound.mixSounds2'.tr(), icon: Icons.tune_rounded, kind: GlassButtonKind.quiet, onPressed: onMixer);
    final fav =
        onFavorites == null
            ? null
            : GlassButton('ev.mind.favorites'.tr(), icon: Icons.favorite_border_rounded, kind: GlassButtonKind.quiet, onPressed: onFavorites);
    return Padding(
      padding: const EdgeInsets.fromLTRB(GlassSpace.page, 18, GlassSpace.page, 0),
      child: LayoutBuilder(
        builder: (context, c) {
          if (fav == null) return mixer;
          return glassRoomy(context, c.maxWidth, 340)
              ? Row(children: [Expanded(child: mixer), const SizedBox(width: 10), Expanded(child: fav)])
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [mixer, const SizedBox(height: 10), fav]);
        },
      ),
    );
  }
}

/// Uyku: sayfanın kapanış sahnesi. Fotoğraf kutuya girmez, zemine erir.
class MindSleepScene extends StatelessWidget {
  const MindSleepScene({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = _entries(context);
    final d = entries.isEmpty ? null : entries.first.actualSleep;
    final text = d == null ? 'ev.mind.sleepEmpty'.tr() : 'ev.mind.sleepLast'.tr(args: ['${d.inHours}', '${d.inMinutes.remainder(60)}']);
    // Sahne menünün altına kadar iner; ses çubuğu görünürse yazı onun üstünde kalır.
    final audio = maybeAudio(context, listen: true);
    final playing = audio != null && NowPlaying.of(audio).isActive;
    final bottom = glassBottomInset(context) + (playing ? NowPlayingBar.extent(context) + 8 : 0);
    void open() => Navigator.of(context).push(EvPageRoute(builder: (_) => const SleepCenterScreen()));
    return Padding(
      padding: const EdgeInsets.only(top: GlassSpace.section - 8),
      child: Semantics(
        button: true,
        label: ['ev.mind.sleep'.tr(), text, 'ev.mind.sleepSub'.tr()].join('. '),
        excludeSemantics: true,
        onTap: open,
        child: GlassTouch(
          borderRadius: BorderRadius.zero,
          strength: 0.07,
          onTap: open,
          child: Stack(
            children: [
              Positioned.fill(
                // Tek katman (saveLayer): yalnız bu bölüm ekrandayken çizilir.
                child: RepaintBoundary(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback:
                        (r) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.3, 0.5, 0.68, 1],
                          colors: [Color(0x00000000), Color(0xE6000000), Color(0xCC000000), Color(0x73000000), Color(0x59000000)],
                        ).createShader(r),
                    child: const SizedAssetImage(MindScenes.night, alignment: Alignment.topCenter),
                  ),
                ),
              ),
              Container(
                constraints: BoxConstraints(minHeight: 290 + bottom),
                alignment: Alignment.bottomLeft,
                padding: EdgeInsets.fromLTRB(GlassSpace.page, 130, GlassSpace.page, 28 + bottom),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ev.mind.sleep'.tr(), style: GlassType.soft.copyWith(color: GlassColors.amber)),
                          const SizedBox(height: 2),
                          Text(text, style: GlassType.cardTitle),
                          const SizedBox(height: 4),
                          Text('ev.mind.sleepSub'.tr(), style: GlassType.soft),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    const _RoundArrow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<SleepEntry> _entries(BuildContext context) {
    try {
      return context.watch<SleepProvider>().sleepEntries;
    } on ProviderNotFoundException {
      return const [];
    }
  }
}

class _RoundArrow extends StatelessWidget {
  const _RoundArrow();
  @override
  Widget build(BuildContext context) => const GlassPanel(
    tone: GlassTone.dark,
    radius: 22,
    shadow: false,
    padding: EdgeInsets.zero,
    child: SizedBox.square(dimension: 44, child: Icon(Icons.arrow_forward_rounded, size: 22, color: GlassColors.amber)),
  );
}
