import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/sounds_loader.dart';
import '../../../models/sound_category.dart';
import '../../../models/sound_item.dart';
import '../../access/evenly_access.dart';
import '../../assets/evenly_assets.dart' show SizedAssetImage;
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'mind_audio.dart';
import 'mixer_sheet.dart';
import 'now_playing_bar.dart';
import 'sound_player_screen.dart';

/// Tüm sesler: 4 kategori, kapak resimli kartlar. Karta dokun → oynatıcı;
/// "+" → karışıma ekle/çıkar. Eski `lib/screens/sounds_screen.dart` yerine.
class SoundLibraryScreen extends StatelessWidget {
  const SoundLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = SoundsLoader.getAllCategories().where((c) => c.sounds.isNotEmpty).toList();
    final audio = maybeAudio(context, listen: true);
    final mixCount = audio?.mixerSounds.length ?? 0;
    return EvPage(
      title: 'ev.sound.title'.tr(),
      glow: EvenlyColors.breath,
      actions: [
        // Karıştırıcı her zaman görünür (UX V2 §6); boşken nasıl ekleneceğini anlatır.
          IconButton(
            tooltip: 'ev.sound.mix'.tr(),
            onPressed: () => showMixerSheet(context),
            icon: Badge.count(
              count: mixCount,
              isLabelVisible: mixCount > 0,
              backgroundColor: EvenlyColors.breath,
              textColor: EvenlyColors.background,
              child: const Icon(Icons.tune_rounded, color: EvenlyColors.text),
            ),
          ),
      ],
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 0),
                  child: Text('ev.sound.intro'.tr(), style: EvenlyText.body),
                ),
                for (final c in categories) _CategoryRow(category: c),
              ],
            ),
          ),
          const SafeArea(top: false, child: MindNowPlayingBar()),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final SoundCategory category;
  const _CategoryRow({required this.category});

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EvSectionHeader(category.name),
        SizedBox(
          height: 150 + 24 * (scale - 1).clamp(0, 1),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
            itemCount: category.sounds.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SoundTile(sound: category.sounds[i]),
          ),
        ),
      ],
    );
  }
}

/// Kapak resimli ses kartı: dokun → oynatıcı, "+" → karışım.
class SoundTile extends StatelessWidget {
  final SoundItem sound;
  final double width;
  const SoundTile({super.key, required this.sound, this.width = 140});

  @override
  Widget build(BuildContext context) {
    final locked = sound.isPremium && !context.watch<EvenlyAccess>().isPremium;
    final audio = maybeAudio(context, listen: true);
    final inMix = audio?.mixerSounds.any((s) => s.id == sound.id) ?? false;
    final playing = audio?.exclusiveSound?.id == sound.id;
    return SizedBox(
      width: width,
      child: EvCard(
        onTap: () {
          if (!canUseSound(context, sound)) return;
          Navigator.of(context).push(EvPageRoute(builder: (_) => SoundPlayerScreen(sound: sound)));
        },
        radius: EvenlySpace.radiusTile,
        padding: EdgeInsets.zero,
        borderColor: (inMix || playing) ? EvenlyColors.breath : null,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (sound.imagePath.isNotEmpty)
                SizedAssetImage(sound.imagePath, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33171513), Color(0xE6171513)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (locked) const Icon(Icons.lock_outline_rounded, color: EvenlyColors.text, size: 18),
                        if (playing) const Icon(Icons.graphic_eq_rounded, color: EvenlyColors.breath, size: 18),
                        const Spacer(),
                        IconButton(
                          tooltip: inMix ? 'ev.sound.removeFromMix'.tr() : 'ev.sound.addToMix'.tr(),
                          visualDensity: VisualDensity.compact,
                          onPressed:
                              audio == null
                                  ? null
                                  : () {
                                    if (!canUseSound(context, sound)) return;
                                    audio.toggleMixerSound(sound);
                                  },
                          icon: Icon(
                            inMix ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                            color: inMix ? EvenlyColors.breath : EvenlyColors.text,
                          ),
                        ),
                      ],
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
