import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/sounds_loader.dart';
import '../../../models/sound_category.dart';
import '../../../models/sound_item.dart';
import '../../access/evenly_access.dart';
import '../../assets/evenly_assets.dart' show SizedAssetImage;
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'mind_audio.dart';
import 'mixer_sheet.dart';
import 'now_playing_bar.dart';
import 'sound_player_screen.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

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
                  child: Text('ev.sound.intro'.tr(), style: GlassType.body),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 24, EvenlySpace.page, 12),
          child: Semantics(header: true, child: Text(category.name, style: GlassType.section)),
        ),
        SizedBox(
          height: 148 + 50 * scale.clamp(1.0, 2.0),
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
  const SoundTile({super.key, required this.sound, this.width = 150});

  @override
  Widget build(BuildContext context) {
    final locked = sound.isPremium && !context.watch<EvenlyAccess>().isPremium;
    final audio = maybeAudio(context, listen: true);
    final inMix = audio?.mixerSounds.any((s) => s.id == sound.id) ?? false;
    final playing = audio?.exclusiveSound?.id == sound.id;
    return SizedBox(
      width: width,
      child: GlassTouch(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          if (!canUseSound(context, sound)) return;
          Navigator.of(context).push(EvPageRoute(builder: (_) => SoundPlayerScreen(sound: sound)));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 144,
              width: width,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: (inMix || playing) ? GlassColors.amber : const Color(0x24EDF5EF), width: (inMix || playing) ? 2 : 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (sound.imagePath.isNotEmpty) SizedAssetImage(sound.imagePath, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                      if (locked || playing)
                        Positioned(
                          left: 12,
                          bottom: 12,
                          child: Icon(
                            playing ? Icons.graphic_eq_rounded : Icons.lock_outline_rounded,
                            color: playing ? GlassColors.amber : EvenlyColors.text,
                            size: 22,
                            shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 8)],
                          ),
                        ),
                      Positioned(
                        right: 4,
                        top: 4,
                        child: IconButton(
                          tooltip: inMix ? 'ev.sound.removeFromMix'.tr() : 'ev.sound.addToMix'.tr(),
                          style: IconButton.styleFrom(
                            backgroundColor: inMix ? GlassColors.amber : const Color(0x990C1713),
                            minimumSize: const Size.square(38),
                          ),
                          onPressed:
                              audio == null
                                  ? null
                                  : () {
                                    if (!canUseSound(context, sound)) return;
                                    audio.toggleMixerSound(sound);
                                  },
                          icon: Icon(
                            inMix ? Icons.check_rounded : Icons.add_rounded,
                            color: inMix ? GlassColors.onAmber : EvenlyColors.text,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            WordText(sound.name, style: GlassType.strong(15).copyWith(height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
