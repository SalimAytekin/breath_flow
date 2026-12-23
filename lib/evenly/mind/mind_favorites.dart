import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/ui/body_common.dart' show isPremium, showEvenlyPremium;
import '../../models/breathing_exercise.dart';
import '../../models/sound_item.dart';
import '../../providers/user_preferences_provider.dart';
import '../access/evenly_access.dart';
import '../assets/evenly_assets.dart' show SizedAssetImage;
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';
import 'breath_setup_screen.dart';
import 'mind_catalog.dart';
import 'mind_scene.dart' show MindScenes;
import 'sounds/mind_audio.dart';
import 'sounds/now_playing_bar.dart';
import 'sounds/sound_player_screen.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Favoriler [UserPreferencesProvider]'da kalır (değişmedi): egzersizler
/// `BreathingType.name`, sesler `SoundItem.id` ile. Sağlayıcı yoksa (testler) boş.
UserPreferencesProvider? _prefs(BuildContext context, {bool listen = false}) {
  try {
    return listen ? context.watch<UserPreferencesProvider>() : context.read<UserPreferencesProvider>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Favori egzersizler, katalog sırasıyla.
List<BreathingExercise> favoriteExercises(Iterable<String> ids) {
  final set = ids.toSet();
  final seen = <BreathingType>{};
  return [
    for (final e in MindCatalog.exercises())
      if (set.contains(e.type.name) && seen.add(e.type)) e,
  ];
}

/// Favori sesler, katalog sırasıyla.
List<SoundItem> favoriteSounds(Iterable<String> ids) {
  final set = ids.toSet();
  return [
    for (final s in MindCatalog.sounds())
      if (set.contains(s.id)) s,
  ];
}

/// Mind ana ekranındaki favoriler (nefes, ses); değişince ekran yenilenir.
(List<BreathingExercise>, List<SoundItem>) mindFavorites(BuildContext context, {List<String>? exerciseIds, List<String>? soundIds}) {
  final p = _prefs(context, listen: true);
  return (favoriteExercises(exerciseIds ?? p?.favoriteExerciseIds ?? const []), favoriteSounds(soundIds ?? p?.favoriteSoundIds ?? const []));
}

/// Kalp düğmesi: nefes egzersizi ya da ses için. Sağlayıcı yoksa görünmez.
class FavoriteButton extends StatelessWidget {
  final BreathingExercise? exercise;
  final SoundItem? sound;
  const FavoriteButton.exercise(BreathingExercise this.exercise, {super.key}) : sound = null;
  const FavoriteButton.sound(SoundItem this.sound, {super.key}) : exercise = null;

  @override
  Widget build(BuildContext context) {
    final p = _prefs(context, listen: true);
    if (p == null) return const SizedBox.shrink();
    final e = exercise;
    final s = sound;
    final on = e != null ? p.isFavoriteExercise(e.type.name) : p.isFavoriteSound(s!.id);
    return IconButton(
      tooltip: on ? 'ev.fav.remove'.tr() : 'ev.fav.add'.tr(),
      onPressed: () {
        GlassHaptics.selection();
        e != null ? p.toggleFavoriteExercise(e.type.name) : p.toggleFavoriteSound(s!.id);
      },
      icon: GlassFavoriteIcon(on: on, color: EvenlyColors.breath),
    );
  }
}

/// Favoriler (Profil'den açılır). Eski `lib/screens/favorites_screen.dart` yerine.
class MindFavoritesScreen extends StatelessWidget {
  /// Testler için; verilmezse sağlayıcıdan okunur.
  final List<String>? exerciseIds;
  final List<String>? soundIds;
  const MindFavoritesScreen({super.key, this.exerciseIds, this.soundIds});

  @override
  Widget build(BuildContext context) {
    final p = _prefs(context, listen: true);
    final exercises = favoriteExercises(exerciseIds ?? p?.favoriteExerciseIds ?? const []);
    final sounds = favoriteSounds(soundIds ?? p?.favoriteSoundIds ?? const []);
    final premium = context.watch<EvenlyAccess>().isPremium;
    return EvPage(
      title: 'ev.fav.title'.tr(),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
              children: [
                if (exercises.isEmpty && sounds.isEmpty) ...[
                  const SizedBox(height: 40),
                  const Icon(Icons.favorite_border_rounded, color: GlassColors.amber, size: 40),
                  const SizedBox(height: 16),
                  Text('ev.fav.empty'.tr(), style: GlassType.body.copyWith(fontSize: 16), textAlign: TextAlign.center),
                ],
                if (exercises.isNotEmpty) ...[
                  Text('ev.mind.breath'.tr(), style: GlassType.section),
                  const SizedBox(height: 10),
                  for (final e in exercises)
                    _Row(
                      image: MindScenes.breath(e.type),
                      title: MindCatalog.shortName(e),
                      subtitle: MindCatalog.rhythm(e),
                      locked: e.isPremium && !premium,
                      trailing: FavoriteButton.exercise(e),
                      onTap: () {
                        if (e.isPremium && !isPremium(context)) return showEvenlyPremium(context, source: 'mind');
                        Navigator.of(context).push(
                          EvPageRoute(
                            builder: (_) => BreathSetupScreen(exercise: e, initialMinutes: e.defaultDuration.clamp(1, MindCatalog.maxMinutes)),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 16),
                ],
                if (sounds.isNotEmpty) ...[
                  Text('ev.mind.sounds'.tr(), style: GlassType.section),
                  const SizedBox(height: 10),
                  for (final s in sounds)
                    _Row(
                      image: s.imagePath,
                      title: s.name,
                      subtitle: s.description,
                      locked: s.isPremium && !premium,
                      trailing: FavoriteButton.sound(s),
                      onTap: () {
                        if (!canUseSound(context, s)) return;
                        Navigator.of(context).push(EvPageRoute(builder: (_) => SoundPlayerScreen(sound: s)));
                      },
                    ),
                ],
              ],
            ),
          ),
          const SafeArea(top: false, child: MindNowPlayingBar()),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final bool locked;
  final Widget trailing;
  final VoidCallback onTap;
  const _Row({required this.image, required this.title, required this.subtitle, required this.locked, required this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) => GlassTouch(
    borderRadius: BorderRadius.circular(18),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox.square(
              dimension: 64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image.isNotEmpty) SizedAssetImage(image, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                  if (locked) const ColoredBox(color: Color(0x990C1713), child: Icon(Icons.lock_outline_rounded, color: EvenlyColors.text, size: 22)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [WordText(title, style: GlassType.strong(16)), WordText(subtitle, style: GlassType.soft)],
            ),
          ),
          trailing,
        ],
      ),
    ),
  );
}
